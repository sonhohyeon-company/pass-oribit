-- PASS ORBIT · 2/3 사용자 데이터(학습 기록) 스키마
--
-- 앱은 기기 DB(SQLite)에 먼저 쓰고 이 표들과 동기화한다. 그래서 컬럼 이름과 형식을
-- 기기 DB와 똑같이 맞춘다: 시각은 epoch milliseconds(bigint), 날짜는 epoch day(integer).
-- 서버가 붙이는 값은 user_id 와 synced_at 두 가지뿐이다.

-- ───────────────────────── 동기화 공통 함수 ─────────────────────────

-- 행이 서버에 반영된 시각. 기기는 이 값을 커서로 삼아 그 이후 변경만 내려받는다.
create or replace function app_private.touch_synced_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.synced_at := clock_timestamp();
  return new;
end;
$$;

-- 추가 전용 표: 이미 있는 행을 다시 올려도(재전송) 내용을 바꾸지 않는다.
create or replace function app_private.keep_first_write()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  return null;
end;
$$;

-- 나중에 바뀐 쪽을 남긴다. 인자로 받은 컬럼(epoch ms)이 기존 값보다 커야만 갱신한다.
-- 오래된 기기가 뒤늦게 올린 값이 최신 값을 덮어쓰지 못하게 한다.
create or replace function app_private.keep_latest_write()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  version_column text := tg_argv[0];
  new_version bigint := (to_jsonb(new) ->> version_column)::bigint;
  old_version bigint := (to_jsonb(old) ->> version_column)::bigint;
begin
  if new_version <= old_version then
    return null;
  end if;
  return new;
end;
$$;

-- ───────────────────────── 사용자 ─────────────────────────

-- 설계서의 users. 인증 정보는 Supabase 의 auth.users 가 갖고, 여기에는 앱 프로필만 둔다.
create table public.profiles (
  id            uuid primary key references auth.users (id) on delete cascade,
  display_name  text check (display_name is null or length(display_name) between 1 and 40),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);

create trigger profiles_touch_updated_at
  before update on public.profiles
  for each row execute function app_private.touch_updated_at();

-- 가입하면 프로필 행을 자동으로 만든다.
create or replace function app_private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id) on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function app_private.handle_new_user();

-- 관리자 목록. 클라이언트가 읽거나 쓸 수 없는 내부 스키마에 둔다.
create table app_private.admins (
  user_id     uuid primary key references auth.users (id) on delete cascade,
  created_at  timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from app_private.admins a where a.user_id = (select auth.uid()));
$$;

-- ───────────────────────── 학습 목표 ─────────────────────────

create table public.user_goals (
  user_id           uuid primary key references auth.users (id) on delete cascade,
  exam_type_id      uuid not null references public.exam_types (id) on delete restrict,
  exam_day          integer check (exam_day between 0 and 80000),
  -- 선택 과목 id 의 JSON 배열(기기 DB와 같은 형식).
  subject_ids_json  text not null check (jsonb_typeof(subject_ids_json::jsonb) = 'array'),
  daily_minutes     integer not null check (daily_minutes between 10 and 600),
  target_score      integer not null check (target_score between 40 and 100),
  level             text not null check (level in ('beginner', 'basic', 'intermediate', 'advanced')),
  onboarded_at      bigint,
  updated_at        bigint not null,
  synced_at         timestamptz not null default clock_timestamp()
);

create trigger user_goals_10_keep_latest
  before update on public.user_goals
  for each row execute function app_private.keep_latest_write('updated_at');
create trigger user_goals_20_touch_synced_at
  before insert or update on public.user_goals
  for each row execute function app_private.touch_synced_at();

-- ───────────────────────── 학습 세션·풀이 ─────────────────────────

create table public.study_sessions (
  id                uuid primary key,
  user_id           uuid not null default auth.uid() references auth.users (id) on delete cascade,
  mode              text not null check (mode in
                      ('today', 'subject', 'chapter', 'year', 'random', 'wrong', 'bookmark', 'review')),
  title             text not null check (length(title) <= 200),
  started_at        bigint not null,
  ended_at          bigint,
  question_count    integer not null check (question_count >= 0),
  answered_count    integer not null default 0 check (answered_count >= 0),
  correct_count     integer not null default 0 check (correct_count >= 0),
  total_elapsed_ms  bigint not null default 0 check (total_elapsed_ms >= 0),
  updated_at        bigint not null,
  synced_at         timestamptz not null default clock_timestamp(),
  check (correct_count <= answered_count)
);
create index study_sessions_user_synced_idx on public.study_sessions (user_id, synced_at);

create trigger study_sessions_10_keep_latest
  before update on public.study_sessions
  for each row execute function app_private.keep_latest_write('updated_at');
create trigger study_sessions_20_touch_synced_at
  before insert or update on public.study_sessions
  for each row execute function app_private.touch_synced_at();

create table public.question_attempts (
  id                 uuid primary key,
  user_id            uuid not null default auth.uid() references auth.users (id) on delete cascade,
  session_id         uuid references public.study_sessions (id) on delete set null,
  question_id        uuid not null references public.questions (id) on delete restrict,
  -- 고른 선지 번호. "모르겠어요"로 넘긴 경우 null.
  selected_idx       smallint check (selected_idx between 1 and 6),
  is_correct         boolean not null,
  -- 1 정확히 앎 · 2 헷갈림 · 3 찍음 · 4 전혀 모름
  confidence         smallint not null check (confidence between 1 and 4),
  elapsed_ms         integer not null check (elapsed_ms between 0 and 1800000),
  -- FSRS 등급 1~4
  rating             smallint not null check (rating between 1 and 4),
  attempted_at       bigint not null,
  study_day          integer not null,
  was_first_attempt  boolean not null,
  was_due            boolean not null,
  synced_at          timestamptz not null default clock_timestamp(),
  -- 선지를 고르지 않았으면 정답일 수 없다.
  check (selected_idx is not null or not is_correct)
);
create index question_attempts_user_synced_idx on public.question_attempts (user_id, synced_at);
create index question_attempts_user_question_idx
  on public.question_attempts (user_id, question_id, attempted_at);
create index question_attempts_user_day_idx on public.question_attempts (user_id, study_day);
create index question_attempts_session_idx on public.question_attempts (session_id);
create index question_attempts_question_idx on public.question_attempts (question_id);

create trigger question_attempts_10_keep_first
  before update on public.question_attempts
  for each row execute function app_private.keep_first_write();
create trigger question_attempts_20_touch_synced_at
  before insert on public.question_attempts
  for each row execute function app_private.touch_synced_at();

-- ───────────────────────── 복습 ─────────────────────────

-- 학습 항목별 복습 상태. item_type 은 지금은 question 만 쓰고,
-- 선지별 OX 학습(Phase 2)에서 statement 를 추가한다.
create table public.review_items (
  user_id              uuid not null default auth.uid() references auth.users (id) on delete cascade,
  item_type            text not null check (item_type in ('question', 'statement')),
  item_id              uuid not null,
  stability            double precision not null check (stability > 0),
  difficulty           double precision not null check (difficulty between 1 and 10),
  due_day              integer not null,
  last_review_day      integer not null,
  last_reviewed_at     bigint not null,
  reps                 integer not null check (reps >= 0),
  lapses               integer not null check (lapses >= 0),
  wrong_count          integer not null check (wrong_count >= 0),
  consecutive_correct  integer not null check (consecutive_correct >= 0),
  last_rating          smallint not null check (last_rating between 1 and 4),
  last_confidence      smallint not null check (last_confidence between 1 and 4),
  last_correct         boolean not null,
  updated_at           bigint not null,
  synced_at            timestamptz not null default clock_timestamp(),
  primary key (user_id, item_type, item_id),
  check (due_day >= last_review_day)
);
create index review_items_user_due_idx on public.review_items (user_id, due_day);
create index review_items_user_synced_idx on public.review_items (user_id, synced_at);

create trigger review_items_10_keep_latest
  before update on public.review_items
  for each row execute function app_private.keep_latest_write('last_reviewed_at');
create trigger review_items_20_touch_synced_at
  before insert or update on public.review_items
  for each row execute function app_private.touch_synced_at();

-- 복습 로그(추가 전용). 일정 계산을 재현하고, 나중에 FSRS 파라미터를 개인화할 때 쓴다.
create table public.review_logs (
  id                     uuid primary key,
  user_id                uuid not null default auth.uid() references auth.users (id) on delete cascade,
  item_type              text not null check (item_type in ('question', 'statement')),
  item_id                uuid not null,
  attempt_id             uuid not null references public.question_attempts (id) on delete cascade,
  rating                 smallint not null check (rating between 1 and 4),
  elapsed_days           integer not null check (elapsed_days >= 0),
  scheduled_days         integer not null check (scheduled_days >= 1),
  stability_before       double precision,
  difficulty_before      double precision,
  stability_after        double precision not null,
  difficulty_after       double precision not null,
  retrievability_before  double precision check (retrievability_before between 0 and 1),
  desired_retention      double precision not null check (desired_retention between 0.5 and 0.99),
  reviewed_at            bigint not null,
  study_day              integer not null,
  synced_at              timestamptz not null default clock_timestamp()
);
create index review_logs_user_synced_idx on public.review_logs (user_id, synced_at);
create index review_logs_user_item_idx on public.review_logs (user_id, item_type, item_id);
create index review_logs_attempt_idx on public.review_logs (attempt_id);

create trigger review_logs_10_keep_first
  before update on public.review_logs
  for each row execute function app_private.keep_first_write();
create trigger review_logs_20_touch_synced_at
  before insert on public.review_logs
  for each row execute function app_private.touch_synced_at();

-- ───────────────────────── 북마크·신고 ─────────────────────────

create table public.bookmarks (
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  question_id  uuid not null references public.questions (id) on delete cascade,
  created_at   bigint not null,
  -- 해제한 북마크. 다른 기기에 해제 사실을 전하려고 행을 지우지 않고 표시만 한다.
  is_deleted   boolean not null default false,
  updated_at   bigint not null,
  synced_at    timestamptz not null default clock_timestamp(),
  primary key (user_id, question_id)
);
create index bookmarks_user_synced_idx on public.bookmarks (user_id, synced_at);
create index bookmarks_question_idx on public.bookmarks (question_id);

create trigger bookmarks_10_keep_latest
  before update on public.bookmarks
  for each row execute function app_private.keep_latest_write('updated_at');
create trigger bookmarks_20_touch_synced_at
  before insert or update on public.bookmarks
  for each row execute function app_private.touch_synced_at();

create table public.content_reports (
  id           uuid primary key,
  user_id      uuid not null default auth.uid() references auth.users (id) on delete cascade,
  question_id  uuid not null references public.questions (id) on delete cascade,
  report_type  text not null check (report_type in
                 ('wrong_answer', 'typo', 'explanation', 'law_changed', 'other')),
  message      text not null default '' check (length(message) <= 1000),
  created_at   bigint not null,
  synced_at    timestamptz not null default clock_timestamp()
);
create index content_reports_question_idx on public.content_reports (question_id);
create index content_reports_user_idx on public.content_reports (user_id);

create trigger content_reports_10_keep_first
  before update on public.content_reports
  for each row execute function app_private.keep_first_write();
create trigger content_reports_20_touch_synced_at
  before insert on public.content_reports
  for each row execute function app_private.touch_synced_at();

-- 신고 처리 상태는 관리자만 다루므로 사용자가 쓰는 표와 분리한다.
create table public.content_report_reviews (
  report_id    uuid primary key references public.content_reports (id) on delete cascade,
  status       text not null default 'open' check (status in ('open', 'accepted', 'rejected', 'duplicate')),
  note         text,
  reviewed_by  uuid references auth.users (id) on delete set null,
  reviewed_at  timestamptz not null default now()
);

-- ───────────────────────── 모의고사 결과 (Phase 2) ─────────────────────────

create table public.mock_exam_results (
  id              uuid primary key,
  user_id         uuid not null default auth.uid() references auth.users (id) on delete cascade,
  mock_exam_id    uuid not null references public.mock_exams (id) on delete cascade,
  started_at      bigint not null,
  submitted_at    bigint,
  elapsed_ms      bigint not null default 0 check (elapsed_ms >= 0),
  total_score     numeric(5, 2) check (total_score between 0 and 100),
  -- [{subject_id, correct, total, score}]
  subject_scores  jsonb not null default '[]'::jsonb,
  -- [{question_id, selected_idx, is_correct, elapsed_ms}]
  answers         jsonb not null default '[]'::jsonb,
  updated_at      bigint not null,
  synced_at       timestamptz not null default clock_timestamp()
);
create index mock_exam_results_user_idx on public.mock_exam_results (user_id, synced_at);
create index mock_exam_results_exam_idx on public.mock_exam_results (mock_exam_id);

create trigger mock_exam_results_10_keep_latest
  before update on public.mock_exam_results
  for each row execute function app_private.keep_latest_write('updated_at');
create trigger mock_exam_results_20_touch_synced_at
  before insert or update on public.mock_exam_results
  for each row execute function app_private.touch_synced_at();

-- ───────────────────────── 구독 ─────────────────────────

-- 구독 상태는 결제 서버(스토어 → RevenueCat 웹훅 → 서비스 롤)만 쓴다.
-- 앱은 읽기만 하므로 기기에서 값을 바꿔 프리미엄을 얻을 수 없다.
create table public.subscriptions (
  id                    uuid primary key default gen_random_uuid(),
  user_id               uuid not null unique references auth.users (id) on delete cascade,
  plan                  text not null check (plan in ('monthly', 'semiannual', 'annual')),
  status                text not null check (status in
                          ('active', 'in_grace_period', 'paused', 'canceled', 'expired')),
  store                 text not null check (store in ('play_store', 'app_store', 'promotional')),
  product_id            text not null,
  current_period_end    timestamptz not null,
  -- 같은 웹훅을 두 번 받아도 한 번만 반영하기 위한 값.
  last_event_id         text,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create trigger subscriptions_touch_updated_at
  before update on public.subscriptions
  for each row execute function app_private.touch_updated_at();

-- 지금 로그인한 사용자가 프리미엄인지. 기기 시계가 아니라 서버 시계로 판정한다.
create or replace function public.has_premium()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.subscriptions s
     where s.user_id = (select auth.uid())
       and s.status in ('active', 'in_grace_period')
       and s.current_period_end > now()
  );
$$;
