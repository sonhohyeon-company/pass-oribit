-- PASS ORBIT · 1/3 콘텐츠(시험·과목·문항) 스키마
--
-- 콘텐츠는 운영자(파이프라인·관리자)만 쓰고 앱은 읽기만 한다.
-- 접근 권한과 RLS 정책은 20261203000300_security.sql 에서 한꺼번에 건다.

-- 클라이언트 API(PostgREST)에 노출하지 않는 내부 스키마.
create schema if not exists app_private;

-- ───────────────────────── 공통 함수 ─────────────────────────

create or replace function app_private.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ───────────────────────── 시험 ─────────────────────────

create table public.exam_types (
  id          uuid primary key,
  code        text not null unique,
  name        text not null,
  sort_order  integer not null default 0
);
comment on table public.exam_types is '시험·직렬 (예: 국가직 9급 일반행정)';

-- 시험제도는 연도마다 바뀌므로 코드가 아니라 데이터로 관리한다.
create table public.exam_versions (
  id                    uuid primary key,
  exam_type_id          uuid not null references public.exam_types (id) on delete cascade,
  code                  text not null unique,
  valid_from_year       integer not null check (valid_from_year between 1990 and 2100),
  valid_to_year         integer check (valid_to_year between 1990 and 2100),
  total_minutes         integer not null check (total_minutes > 0),
  choices_per_question  integer not null check (choices_per_question between 2 and 6),
  -- [{subject_code, subject_name, question_count, kind}]
  structure             jsonb not null check (jsonb_typeof(structure) = 'array'),
  source_url            text,
  source_note           text,
  -- 공식 공고문과 직접 대조를 마친 값인지.
  verified              boolean not null default false,
  check (valid_to_year is null or valid_to_year >= valid_from_year)
);
comment on table public.exam_versions is '연도 구간별 시험 구성(과목·문항 수·시간)';
create index exam_versions_exam_type_idx on public.exam_versions (exam_type_id, valid_from_year);

create table public.exam_sessions (
  id                 uuid primary key,
  exam_type_id       uuid not null references public.exam_types (id) on delete cascade,
  year               integer not null check (year between 1990 and 2100),
  name               text not null,
  written_exam_date  date,
  date_status        text not null check (date_status in ('confirmed', 'tentative', 'unknown')),
  source_url         text,
  unique (exam_type_id, year),
  check (date_status <> 'confirmed' or written_exam_date is not null)
);
comment on table public.exam_sessions is '연도별 시험 일정';

-- ───────────────────────── 과목·단원·개념 ─────────────────────────

create table public.subjects (
  id          uuid primary key,
  code        text not null unique,
  name        text not null,
  sort_order  integer not null default 0,
  is_active   boolean not null default true
);

create table public.chapters (
  id          uuid primary key,
  subject_id  uuid not null references public.subjects (id) on delete cascade,
  code        text not null,
  name        text not null,
  sort_order  integer not null default 0,
  unique (subject_id, code)
);
create index chapters_subject_idx on public.chapters (subject_id, sort_order);

create table public.concepts (
  id           uuid primary key default gen_random_uuid(),
  subject_id   uuid not null references public.subjects (id) on delete cascade,
  chapter_id   uuid references public.chapters (id) on delete set null,
  code         text not null,
  name         text not null,
  description  text,
  unique (subject_id, code)
);
comment on table public.concepts is '개념(취약 개념 분석용, Phase 2)';
create index concepts_chapter_idx on public.concepts (chapter_id);

-- ───────────────────────── 문항 ─────────────────────────

create table public.question_sources (
  id            uuid primary key,
  code          text not null unique,
  source_type   text not null check (source_type in ('official_exam', 'mock_composed', 'sample')),
  title         text not null,
  organization  text not null,
  year          integer not null check (year between 1990 and 2100),
  license       text not null,
  source_url    text,
  -- 실제 기출이 아닌 테스트용 데이터.
  is_sample     boolean not null default false,
  check (is_sample = (source_type = 'sample'))
);
comment on table public.question_sources is '문항 출처(시험·연도·이용 조건)';

create table public.questions (
  id                 uuid primary key,
  source_id          uuid not null references public.question_sources (id) on delete restrict,
  subject_id         uuid not null references public.subjects (id) on delete restrict,
  chapter_id         uuid references public.chapters (id) on delete set null,
  year               integer not null check (year between 1990 and 2100),
  number             integer not null check (number > 0),
  stem               text not null check (length(btrim(stem)) > 0),
  answer_idx         smallint not null,
  choice_count       smallint not null check (choice_count between 2 and 6),
  -- approved 만 앱에 공개된다.
  status             text not null default 'draft'
                       check (status in ('draft', 'needs_review', 'approved', 'rejected', 'retired')),
  is_sample          boolean not null default false,
  -- 출제 당시 법령 기준일.
  law_basis_date     date,
  law_review_status  text not null default 'not_applicable'
                       check (law_review_status in
                         ('not_applicable', 'unreviewed', 'current', 'affected', 'superseded')),
  content_hash       text not null,
  version            integer not null default 1 check (version > 0),
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now(),
  unique (source_id, subject_id, number),
  check (answer_idx between 1 and choice_count)
);
comment on column public.questions.law_review_status is
  '법령 개정 검수 상태. affected=개정 영향 가능(검수 필요), superseded=현행 법령과 달라짐';
create index questions_subject_chapter_idx on public.questions (subject_id, chapter_id);
create index questions_source_idx on public.questions (source_id);
create index questions_status_idx on public.questions (status);
-- 같은 내용의 문항이 중복 등록됐는지 찾는 용도.
create index questions_content_hash_idx on public.questions (content_hash);

create trigger questions_touch_updated_at
  before update on public.questions
  for each row execute function app_private.touch_updated_at();

create table public.question_choices (
  id           uuid primary key,
  question_id  uuid not null references public.questions (id) on delete cascade,
  idx          smallint not null check (idx between 1 and 6),
  body         text not null check (length(btrim(body)) > 0),
  unique (question_id, idx)
);

-- 선지를 OX 지문으로 쪼갠 것(Phase 2). 검수를 마친 지문만 공개한다.
create table public.choice_statements (
  id             uuid primary key default gen_random_uuid(),
  choice_id      uuid not null references public.question_choices (id) on delete cascade,
  body           text not null check (length(btrim(body)) > 0),
  is_true        boolean not null,
  rationale      text,
  review_status  text not null default 'unreviewed' check (review_status in ('unreviewed', 'reviewed')),
  version        integer not null default 1 check (version > 0),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index choice_statements_choice_idx on public.choice_statements (choice_id);

create trigger choice_statements_touch_updated_at
  before update on public.choice_statements
  for each row execute function app_private.touch_updated_at();

create table public.explanations (
  id             uuid primary key,
  question_id    uuid not null references public.questions (id) on delete cascade,
  body           text not null check (length(btrim(body)) > 0),
  -- 타사 해설 복제 금지: 출처는 공식 자료·자체 집필·AI 초안·샘플만 허용한다.
  origin         text not null check (origin in ('official', 'editor', 'ai_draft', 'sample')),
  review_status  text not null default 'unreviewed' check (review_status in ('unreviewed', 'reviewed')),
  is_published   boolean not null default false,
  version        integer not null default 1 check (version > 0),
  reviewed_by    uuid references auth.users (id) on delete set null,
  reviewed_at    timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  -- 검수 전 해설(AI 초안 포함)은 공개할 수 없다.
  constraint explanations_publish_requires_review
    check (not is_published or review_status = 'reviewed')
);
create index explanations_question_idx on public.explanations (question_id);
-- 문항마다 공개 해설은 하나만.
create unique index explanations_one_published_idx
  on public.explanations (question_id) where is_published;

create trigger explanations_touch_updated_at
  before update on public.explanations
  for each row execute function app_private.touch_updated_at();

create table public.question_concepts (
  question_id  uuid not null references public.questions (id) on delete cascade,
  concept_id   uuid not null references public.concepts (id) on delete cascade,
  primary key (question_id, concept_id)
);
create index question_concepts_concept_idx on public.question_concepts (concept_id);

-- 문항 내용이 바뀔 때마다 이전 내용을 보관한다(정답 정정·법령 개정 반영 이력).
create table public.question_versions (
  id             uuid primary key default gen_random_uuid(),
  question_id    uuid not null references public.questions (id) on delete cascade,
  version        integer not null,
  snapshot       jsonb not null,
  change_reason  text,
  changed_by     uuid references auth.users (id) on delete set null,
  created_at     timestamptz not null default now(),
  unique (question_id, version)
);

create or replace function app_private.snapshot_question_version()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.content_hash is distinct from old.content_hash then
    insert into public.question_versions (question_id, version, snapshot, changed_by)
    values (
      old.id,
      old.version,
      to_jsonb(old) || jsonb_build_object(
        'choices',
        coalesce(
          (select jsonb_agg(jsonb_build_object('idx', c.idx, 'body', c.body) order by c.idx)
             from public.question_choices c
            where c.question_id = old.id),
          '[]'::jsonb
        )
      ),
      auth.uid()
    )
    on conflict (question_id, version) do nothing;
  end if;
  return new;
end;
$$;

-- 선지보다 문항 행이 먼저 갱신되므로(시드·관리자 저장 순서) 이전 선지가 그대로 남는다.
create trigger questions_snapshot_version
  before update on public.questions
  for each row execute function app_private.snapshot_question_version();

-- ───────────────────────── 법령 ─────────────────────────

create table public.law_references (
  id              uuid primary key default gen_random_uuid(),
  law_name        text not null,
  article         text not null default '',
  -- 국가법령정보센터의 법령 식별값(연동 시 사용).
  external_id     text,
  effective_date  date,
  source_url      text,
  note            text,
  created_at      timestamptz not null default now(),
  unique (law_name, article)
);
comment on table public.law_references is '문항이 근거로 삼는 법령·조문';

create table public.question_law_references (
  question_id       uuid not null references public.questions (id) on delete cascade,
  law_reference_id  uuid not null references public.law_references (id) on delete cascade,
  primary key (question_id, law_reference_id)
);
create index question_law_references_law_idx on public.question_law_references (law_reference_id);

-- 법령 개정 이력. 개정이 등록돼도 정답은 자동으로 바뀌지 않는다.
create table public.law_revisions (
  id                uuid primary key default gen_random_uuid(),
  law_reference_id  uuid not null references public.law_references (id) on delete cascade,
  promulgated_on    date,
  effective_date    date not null,
  summary           text not null,
  source_url        text,
  created_at        timestamptz not null default now()
);
create index law_revisions_law_idx on public.law_revisions (law_reference_id, effective_date);

-- 개정이 등록되면 관련 문항에 "검수 필요" 표시만 한다. 정답·해설은 건드리지 않고,
-- 실제 수정은 관리자가 검수한 뒤 별도로 한다(question_versions 에 이력이 남는다).
create or replace function app_private.flag_questions_on_law_revision()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.questions q
     set law_review_status = 'affected'
    from public.question_law_references r
   where r.law_reference_id = new.law_reference_id
     and r.question_id = q.id
     and q.law_review_status in ('unreviewed', 'current')
     and (q.law_basis_date is null or q.law_basis_date < new.effective_date);
  return new;
end;
$$;

create trigger law_revisions_flag_questions
  after insert on public.law_revisions
  for each row execute function app_private.flag_questions_on_law_revision();

-- ───────────────────────── 모의고사 (Phase 2) ─────────────────────────

create table public.mock_exams (
  id               uuid primary key default gen_random_uuid(),
  exam_type_id     uuid not null references public.exam_types (id) on delete restrict,
  exam_version_id  uuid references public.exam_versions (id) on delete set null,
  title            text not null,
  total_minutes    integer not null check (total_minutes > 0),
  is_published     boolean not null default false,
  created_at       timestamptz not null default now()
);

create table public.mock_exam_questions (
  mock_exam_id  uuid not null references public.mock_exams (id) on delete cascade,
  question_id   uuid not null references public.questions (id) on delete restrict,
  position      integer not null check (position > 0),
  primary key (mock_exam_id, question_id),
  unique (mock_exam_id, position)
);
