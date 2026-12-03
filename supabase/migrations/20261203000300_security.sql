-- PASS ORBIT · 3/3 접근 권한과 행 수준 보안(RLS)
--
-- 원칙
--   1. 표 권한은 모두 거둔 뒤 필요한 것만 다시 준다(기본 권한에 기대지 않는다).
--   2. 모든 표에 RLS 를 켠다. 정책이 없는 동작은 거부된다.
--   3. 학습 기록은 본인(user_id = auth.uid())만 읽고 쓴다. 지우는 권한은 주지 않는다.
--   4. 콘텐츠는 공개 조건을 만족한 행만 읽을 수 있고, 쓰기는 관리자만 한다.
--   5. 구독은 본인 읽기만 허용한다. 쓰기는 서비스 롤(결제 웹훅)만 한다.

-- ───────────────────────── 권한 초기화 ─────────────────────────

revoke all on schema app_private from public, anon, authenticated;
revoke all on all tables in schema app_private from public, anon, authenticated;
revoke all on all functions in schema app_private from public, anon, authenticated;

revoke all on all tables in schema public from public, anon, authenticated;
revoke all on all functions in schema public from public, anon, authenticated;

-- Supabase 는 public 스키마에 새로 만드는 표·함수를 API 롤에 기본으로 열어 둔다. 그 기본값을 끈다.
-- (함수의 PUBLIC 실행 권한은 PostgreSQL 전역 기본값이라 여기서 꺼지지 않는다.
--  새 함수를 추가하는 마이그레이션에서는 revoke 를 직접 적어야 한다.)
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke all on functions from anon, authenticated;

grant usage on schema public to anon, authenticated, service_role;
grant all on all tables in schema public to service_role;
grant execute on all functions in schema public to service_role;

grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.has_premium() to authenticated;

-- ───────────────────────── RLS 켜기 ─────────────────────────

do $$
declare
  t record;
begin
  for t in
    select c.relname
      from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
     where n.nspname = 'public' and c.relkind = 'r'
  loop
    execute format('alter table public.%I enable row level security', t.relname);
  end loop;
end;
$$;

alter table app_private.admins enable row level security;

-- ───────────────────────── 콘텐츠: 읽기 ─────────────────────────

grant select on
  public.exam_types, public.exam_versions, public.exam_sessions,
  public.subjects, public.chapters, public.concepts,
  public.question_sources, public.questions, public.question_choices,
  public.choice_statements, public.explanations, public.question_concepts,
  public.law_references, public.question_law_references, public.law_revisions,
  public.mock_exams, public.mock_exam_questions
to anon, authenticated;

-- 시험·과목 같은 기준 정보는 누구나 읽는다.
create policy exam_types_read on public.exam_types for select to anon, authenticated using (true);
create policy exam_versions_read on public.exam_versions for select to anon, authenticated using (true);
create policy exam_sessions_read on public.exam_sessions for select to anon, authenticated using (true);
create policy subjects_read on public.subjects for select to anon, authenticated using (true);
create policy chapters_read on public.chapters for select to anon, authenticated using (true);
create policy concepts_read on public.concepts for select to anon, authenticated using (true);
create policy question_sources_read on public.question_sources for select to anon, authenticated using (true);
create policy law_references_read on public.law_references for select to anon, authenticated using (true);
create policy law_revisions_read on public.law_revisions for select to anon, authenticated using (true);

-- 문항은 검수를 통과한(approved) 것만 공개한다.
create policy questions_read on public.questions
  for select to anon, authenticated
  using (status = 'approved');

-- 아래 정책들은 questions 를 다시 조회하므로 questions 의 정책(approved 만)이 함께 적용된다.
create policy question_choices_read on public.question_choices
  for select to anon, authenticated
  using (exists (select 1 from public.questions q where q.id = question_id));

create policy question_concepts_read on public.question_concepts
  for select to anon, authenticated
  using (exists (select 1 from public.questions q where q.id = question_id));

create policy question_law_references_read on public.question_law_references
  for select to anon, authenticated
  using (exists (select 1 from public.questions q where q.id = question_id));

-- 해설은 검수를 마치고 공개 처리된 것만. (AI 초안·샘플 해설은 여기서 걸러진다.)
create policy explanations_read on public.explanations
  for select to anon, authenticated
  using (
    is_published
    and exists (select 1 from public.questions q where q.id = question_id)
  );

create policy choice_statements_read on public.choice_statements
  for select to anon, authenticated
  using (
    review_status = 'reviewed'
    and exists (select 1 from public.question_choices c where c.id = choice_id)
  );

create policy mock_exams_read on public.mock_exams
  for select to anon, authenticated
  using (is_published);

create policy mock_exam_questions_read on public.mock_exam_questions
  for select to anon, authenticated
  using (exists (select 1 from public.mock_exams m where m.id = mock_exam_id));

-- ───────────────────────── 콘텐츠: 관리자 쓰기 ─────────────────────────

grant select, insert, update, delete on
  public.exam_types, public.exam_versions, public.exam_sessions,
  public.subjects, public.chapters, public.concepts,
  public.question_sources, public.questions, public.question_choices,
  public.choice_statements, public.explanations, public.question_concepts,
  public.law_references, public.question_law_references, public.law_revisions,
  public.mock_exams, public.mock_exam_questions, public.content_report_reviews
to authenticated;
grant select on public.question_versions to authenticated;

do $$
declare
  t text;
begin
  foreach t in array array[
    'exam_types', 'exam_versions', 'exam_sessions', 'subjects', 'chapters', 'concepts',
    'question_sources', 'questions', 'question_choices', 'choice_statements', 'explanations',
    'question_concepts', 'law_references', 'question_law_references', 'law_revisions',
    'mock_exams', 'mock_exam_questions', 'content_report_reviews'
  ]
  loop
    execute format(
      'create policy %I on public.%I for all to authenticated '
      'using ((select public.is_admin())) with check ((select public.is_admin()))',
      t || '_admin_all', t
    );
  end loop;
end;
$$;

-- 문항 변경 이력은 관리자만 본다(트리거가 쓰므로 쓰기 권한은 주지 않는다).
create policy question_versions_admin_read on public.question_versions
  for select to authenticated
  using ((select public.is_admin()));

-- ───────────────────────── 사용자: 프로필 ─────────────────────────

grant select on public.profiles to authenticated;
-- 바꿀 수 있는 것은 표시 이름뿐이다.
grant update (display_name) on public.profiles to authenticated;

create policy profiles_select_own on public.profiles
  for select to authenticated
  using (id = (select auth.uid()));

create policy profiles_update_own on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- ───────────────────────── 사용자: 학습 기록 ─────────────────────────
--
-- 앱은 업서트(insert … on conflict do update)로 올리므로 insert 와 update 가 모두 필요하다.
-- 추가 전용 표의 update 는 트리거(keep_first_write)가 무시하고,
-- 나머지는 트리거(keep_latest_write)가 더 최신일 때만 반영한다.
-- delete 권한은 없다: 기록 삭제는 계정 삭제(auth.users → cascade)로만 일어난다.

grant select, insert, update on
  public.user_goals, public.study_sessions, public.question_attempts,
  public.review_items, public.review_logs, public.bookmarks,
  public.content_reports, public.mock_exam_results
to authenticated;

do $$
declare
  t text;
begin
  foreach t in array array[
    'user_goals', 'study_sessions', 'question_attempts', 'review_items', 'review_logs',
    'bookmarks', 'content_reports', 'mock_exam_results'
  ]
  loop
    execute format(
      'create policy %I on public.%I for select to authenticated '
      'using (user_id = (select auth.uid()))',
      t || '_select_own', t
    );
    execute format(
      'create policy %I on public.%I for insert to authenticated '
      'with check (user_id = (select auth.uid()))',
      t || '_insert_own', t
    );
    execute format(
      'create policy %I on public.%I for update to authenticated '
      'using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()))',
      t || '_update_own', t
    );
  end loop;
end;
$$;

-- 관리자는 검수를 위해 모든 신고를 읽는다.
create policy content_reports_admin_read on public.content_reports
  for select to authenticated
  using ((select public.is_admin()));

-- 신고한 사람은 자기 신고의 처리 결과를 볼 수 있다.
create policy content_report_reviews_select_own on public.content_report_reviews
  for select to authenticated
  using (
    exists (
      select 1 from public.content_reports r
       where r.id = report_id and r.user_id = (select auth.uid())
    )
  );

-- ───────────────────────── 구독 ─────────────────────────

-- 읽기만. insert/update/delete 권한도 정책도 없으므로 앱에서는 바꿀 수 없다.
grant select on public.subscriptions to authenticated;

create policy subscriptions_select_own on public.subscriptions
  for select to authenticated
  using (user_id = (select auth.uid()));
