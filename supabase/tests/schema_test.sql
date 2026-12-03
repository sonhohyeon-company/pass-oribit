-- 스키마·RLS·동기화 트리거 검증. run_local.sh 가 마이그레이션과 시드를 적용한 뒤 실행한다.
-- 전체를 한 트랜잭션에서 돌리고 마지막에 되돌리므로 DB 에 흔적이 남지 않는다.

\set ON_ERROR_STOP on
\set user_a '''0000000a-0000-4000-8000-000000000001'''
\set user_b '''0000000b-0000-4000-8000-000000000002'''

begin;

-- ───────────────────────── 0. 준비 ─────────────────────────

insert into auth.users (id, email) values
  (:user_a, 'a@example.test'),
  (:user_b, 'b@example.test');

select id as q1 from public.questions order by subject_id, number limit 1 \gset
select id as q2 from public.questions order by subject_id, number offset 1 limit 1 \gset
select id as exam_type from public.exam_types order by sort_order limit 1 \gset
select id as subject from public.subjects where is_active order by sort_order limit 1 \gset

-- ───────────────────────── 1. 시드와 기본 구조 ─────────────────────────

select test.query_is('select count(*) from public.questions', '818', '시드: 문항 818개');
select test.query_is('select count(*) from public.question_choices', '3272', '시드: 선지 3272개');
select test.query_is('select count(*) from public.explanations', '0', '시드: 해설 없음 (공식 해설이 없는 실제 기출)');
select test.query_is(
  'select count(*) from public.questions where is_sample', '0',
  '시드: 샘플 문항 없음 (2023~2026 국가직·지방직 9급·7급 실제 기출)');
select test.query_is(
  'select count(*) from public.explanations where is_published', '0',
  '시드: 검수 전 샘플 해설은 비공개');
select test.query_is(
  'select count(*) from public.question_versions', '0',
  '시드를 두 번 넣어도 내용이 같으면 변경 이력이 생기지 않음');
select test.query_is(
  'select count(*) from public.exam_versions where verified', '0',
  '시드: 시험제도 값은 공고 대조 전(verified = false)');
select test.query_is(
  $$select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where n.nspname = 'public' and c.relkind = 'r' and not c.relrowsecurity$$, '0',
  'public 의 모든 표에 RLS 가 켜져 있음');
select test.query_is(
  $$select count(*) from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where n.nspname = 'public' and c.relkind = 'r'
       and not exists (select 1 from pg_policy p where p.polrelid = c.oid)$$, '0',
  'public 의 모든 표에 정책이 하나 이상 있음');
select test.query_is(
  format('select count(*) from public.profiles where id in (%L, %L)', :user_a, :user_b), '2',
  '가입하면 프로필이 자동으로 생김');

-- ───────────────────────── 2. 비로그인 방문자 ─────────────────────────

select test.anonymous();

select test.query_is('select count(*) from public.exam_types', '4', '방문자: 시험 종류를 읽을 수 있음');
select test.query_is('select count(*) from public.questions', '818', '방문자: 승인된 문항을 읽을 수 있음');
select test.query_is('select count(*) from public.question_choices', '3272', '방문자: 승인된 문항의 선지를 읽을 수 있음');
select test.query_is('select count(*) from public.explanations', '0', '방문자: 비공개 해설은 보이지 않음');
select test.throws('select 1 from public.user_goals', '42501', '방문자: 학습 목표 표에 접근할 수 없음');
select test.throws('select 1 from public.question_attempts', '42501', '방문자: 풀이 기록 표에 접근할 수 없음');
select test.throws('select 1 from public.review_items', '42501', '방문자: 복습 상태 표에 접근할 수 없음');
select test.throws('select 1 from public.subscriptions', '42501', '방문자: 구독 표에 접근할 수 없음');
select test.throws('select 1 from public.profiles', '42501', '방문자: 프로필 표에 접근할 수 없음');
select test.throws('select 1 from public.question_versions', '42501', '방문자: 문항 변경 이력에 접근할 수 없음');
select test.throws('select 1 from app_private.admins', '42501', '방문자: 내부 스키마에 접근할 수 없음');
select test.throws(
  $$update public.questions set answer_idx = 1$$, '42501',
  '방문자: 문항을 고칠 수 없음');
select test.throws(
  format($$insert into public.question_attempts
    (id, user_id, question_id, selected_idx, is_correct, confidence, elapsed_ms, rating,
     attempted_at, study_day, was_first_attempt, was_due)
    values (gen_random_uuid(), %L, %L, 1, true, 1, 1000, 3, 1, 1, true, false)$$, :user_a, :'q1'),
  '42501', '방문자: 풀이 기록을 쓸 수 없음');

-- 승인되지 않은 문항과 그 선지는 보이지 않는다.
select test.owner();
update public.questions set status = 'needs_review' where id = :'q1';
select test.anonymous();
select test.query_is('select count(*) from public.questions', '817', '방문자: 검수 중인 문항은 보이지 않음');
select test.query_is('select count(*) from public.question_choices', '3268', '방문자: 검수 중인 문항의 선지도 보이지 않음');
select test.owner();
update public.questions set status = 'approved' where id = :'q1';

-- ───────────────────────── 3. 해설 공개 규칙 ─────────────────────────

-- 시드에는 해설이 없으므로 검수 전 해설을 하나 만들어 두고 규칙을 확인한다.
insert into public.explanations (id, question_id, body, origin)
values (gen_random_uuid(), :'q2', '검수 전 해설', 'editor');

select test.throws(
  $$update public.explanations set is_published = true where review_status = 'unreviewed'$$,
  '23514', '검수 전 해설은 공개로 바꿀 수 없음');
select test.throws(
  format($$insert into public.explanations (id, question_id, body, origin, review_status, is_published)
           values (gen_random_uuid(), %L, 'AI 초안', 'ai_draft', 'unreviewed', true)$$, :'q1'),
  '23514', 'AI 초안 해설을 검수 없이 공개 상태로 넣을 수 없음');
select test.throws(
  format($$insert into public.explanations (id, question_id, body, origin)
           values (gen_random_uuid(), %L, '출처 불명', 'third_party')$$, :'q1'),
  '23514', '허용되지 않은 출처의 해설은 등록할 수 없음');

-- 검수를 마치고 공개한 해설은 보인다.
update public.explanations
   set review_status = 'reviewed', is_published = true
 where question_id = :'q2';
select test.anonymous();
select test.query_is('select count(*) from public.explanations', '1', '방문자: 검수·공개된 해설만 보임');
select test.owner();

-- ───────────────────────── 4. 사용자 A 의 학습 기록 ─────────────────────────

select test.login(:user_a);

-- 앱이 보내는 것과 같은 업서트 문장으로 넣는다.
insert into public.user_goals
  (user_id, exam_type_id, exam_day, subject_ids_json, daily_minutes, target_score, level, onboarded_at, updated_at)
values
  (:user_a, :'exam_type', 20900, format('["%s"]', :'subject'), 60, 85, 'basic', 1000, 1000)
on conflict (user_id) do update set
  exam_type_id = excluded.exam_type_id, exam_day = excluded.exam_day,
  subject_ids_json = excluded.subject_ids_json, daily_minutes = excluded.daily_minutes,
  target_score = excluded.target_score, level = excluded.level,
  onboarded_at = excluded.onboarded_at, updated_at = excluded.updated_at;

insert into public.study_sessions
  (id, user_id, mode, title, started_at, ended_at, question_count, answered_count, correct_count, total_elapsed_ms, updated_at)
values
  ('a0000000-0000-4000-8000-000000000001', :user_a, 'today', '오늘의 학습', 1000, null, 10, 1, 1, 30000, 2000);

insert into public.question_attempts
  (id, user_id, session_id, question_id, selected_idx, is_correct, confidence, elapsed_ms, rating,
   attempted_at, study_day, was_first_attempt, was_due)
values
  ('a1000000-0000-4000-8000-000000000001', :user_a, 'a0000000-0000-4000-8000-000000000001',
   :'q1', 2, true, 3, 30000, 2, 1500, 20800, true, false);

insert into public.review_items
  (user_id, item_type, item_id, stability, difficulty, due_day, last_review_day, last_reviewed_at,
   reps, lapses, wrong_count, consecutive_correct, last_rating, last_confidence, last_correct, updated_at)
values
  (:user_a, 'question', :'q1', 1.2, 6.4, 20801, 20800, 1500, 1, 0, 0, 1, 2, 3, true, 1500);

insert into public.review_logs
  (id, user_id, item_type, item_id, attempt_id, rating, elapsed_days, scheduled_days,
   stability_before, difficulty_before, stability_after, difficulty_after,
   retrievability_before, desired_retention, reviewed_at, study_day)
values
  ('a2000000-0000-4000-8000-000000000001', :user_a, 'question', :'q1',
   'a1000000-0000-4000-8000-000000000001', 2, 0, 1, null, null, 1.2, 6.4, null, 0.9, 1500, 20800);

insert into public.bookmarks (user_id, question_id, created_at, is_deleted, updated_at)
values (:user_a, :'q1', 1600, false, 1600);

insert into public.content_reports (id, user_id, question_id, report_type, message, created_at)
values ('a3000000-0000-4000-8000-000000000001', :user_a, :'q1', 'typo', '오탈자가 있어요', 1700);

select test.query_is('select count(*) from public.user_goals', '1', 'A: 내 학습 목표를 읽을 수 있음');
select test.query_is('select count(*) from public.study_sessions', '1', 'A: 내 학습 세션을 읽을 수 있음');
select test.query_is('select count(*) from public.question_attempts', '1', 'A: 내 풀이 기록을 읽을 수 있음');
select test.query_is('select count(*) from public.review_items', '1', 'A: 내 복습 상태를 읽을 수 있음');
select test.query_is('select count(*) from public.review_logs', '1', 'A: 내 복습 로그를 읽을 수 있음');
select test.query_is('select count(*) from public.bookmarks', '1', 'A: 내 북마크를 읽을 수 있음');
select test.query_is('select count(*) from public.content_reports', '1', 'A: 내 신고를 읽을 수 있음');
select test.query_is('select count(*) from public.profiles', '1', 'A: 프로필은 내 것만 보임');

-- ───────────────────────── 5. 입력값 검증 ─────────────────────────

select test.throws(
  format($$insert into public.question_attempts
    (id, user_id, question_id, selected_idx, is_correct, confidence, elapsed_ms, rating,
     attempted_at, study_day, was_first_attempt, was_due)
    values (gen_random_uuid(), %L, %L, 1, true, 5, 1000, 3, 1, 1, true, false)$$, :user_a, :'q1'),
  '23514', '확신도는 1~4 만 허용');
select test.throws(
  format($$insert into public.question_attempts
    (id, user_id, question_id, selected_idx, is_correct, confidence, elapsed_ms, rating,
     attempted_at, study_day, was_first_attempt, was_due)
    values (gen_random_uuid(), %L, %L, null, true, 4, 1000, 1, 1, 1, true, false)$$, :user_a, :'q1'),
  '23514', '선지를 고르지 않은 풀이는 정답일 수 없음');
select test.throws(
  format($$insert into public.question_attempts
    (id, user_id, question_id, selected_idx, is_correct, confidence, elapsed_ms, rating,
     attempted_at, study_day, was_first_attempt, was_due)
    values (gen_random_uuid(), %L, %L, 1, true, 1, -5, 3, 1, 1, true, false)$$, :user_a, :'q1'),
  '23514', '풀이 시간은 음수일 수 없음');
select test.throws(
  format($$insert into public.question_attempts
    (id, user_id, question_id, selected_idx, is_correct, confidence, elapsed_ms, rating,
     attempted_at, study_day, was_first_attempt, was_due)
    values (gen_random_uuid(), %L, gen_random_uuid(), 1, true, 1, 1000, 3, 1, 1, true, false)$$, :user_a),
  '23503', '없는 문항에 대한 풀이는 기록할 수 없음');
select test.throws(
  format($$insert into public.content_reports (id, user_id, question_id, report_type, message, created_at)
           values (gen_random_uuid(), %L, %L, 'other', repeat('가', 1001), 1)$$, :user_a, :'q1'),
  '23514', '신고 내용은 1000자를 넘을 수 없음');
select test.throws(
  format($$insert into public.content_reports (id, user_id, question_id, report_type, message, created_at)
           values (gen_random_uuid(), %L, %L, 'spam', '', 1)$$, :user_a, :'q1'),
  '23514', '정해진 신고 유형만 허용');
select test.throws(
  $$update public.user_goals set daily_minutes = 5, updated_at = 5000$$,
  '23514', '하루 학습 시간은 범위를 벗어날 수 없음');
select test.throws(
  $$update public.user_goals set level = 'master', updated_at = 5000$$,
  '23514', '정해진 학습 단계만 허용');
select test.throws(
  $$update public.user_goals set subject_ids_json = '{"a":1}', updated_at = 5000$$,
  '23514', '선택 과목은 JSON 배열이어야 함');
select test.throws(
  format($$insert into public.study_sessions
    (id, user_id, mode, title, started_at, question_count, updated_at)
    values (gen_random_uuid(), %L, 'cheat', '제목', 1, 1, 1)$$, :user_a),
  '23514', '정해진 풀이 모드만 허용');

-- ───────────────────────── 6. 동기화 규칙 ─────────────────────────

-- 추가 전용: 같은 풀이를 다시 올려도(내용이 달라도) 처음 기록이 유지된다.
select synced_at as attempt_synced from public.question_attempts \gset
insert into public.question_attempts
  (id, user_id, session_id, question_id, selected_idx, is_correct, confidence, elapsed_ms, rating,
   attempted_at, study_day, was_first_attempt, was_due)
values
  ('a1000000-0000-4000-8000-000000000001', :user_a, null, :'q1', 1, false, 1, 1, 1, 9999, 20800, false, false)
on conflict (id) do update set
  is_correct = excluded.is_correct, confidence = excluded.confidence,
  selected_idx = excluded.selected_idx, attempted_at = excluded.attempted_at;
select test.query_is(
  $$select is_correct::text || '/' || confidence || '/' || selected_idx || '/' || attempted_at
      from public.question_attempts$$,
  'true/3/2/1500', '풀이 기록은 다시 올려도 바뀌지 않음(추가 전용)');
select test.query_is(
  format('select (synced_at = %L)::text from public.question_attempts', :'attempt_synced'),
  'true', '바뀌지 않은 풀이 기록은 synced_at 도 그대로');
select test.affects(
  $$update public.question_attempts set is_correct = false$$, 0,
  '풀이 기록을 직접 고치려 해도 반영되지 않음');
select test.affects(
  $$update public.review_logs set rating = 4$$, 0,
  '복습 로그를 직접 고치려 해도 반영되지 않음');
select test.affects(
  $$update public.content_reports set message = '수정'$$, 0,
  '신고를 직접 고치려 해도 반영되지 않음');

-- 나중에 바뀐 쪽이 남는다: 오래된 값은 무시하고 새 값만 반영한다.
select synced_at as session_synced from public.study_sessions \gset
insert into public.study_sessions
  (id, user_id, mode, title, started_at, ended_at, question_count, answered_count, correct_count, total_elapsed_ms, updated_at)
values
  ('a0000000-0000-4000-8000-000000000001', :user_a, 'today', '옛 값', 1000, null, 10, 0, 0, 0, 1999)
on conflict (id) do update set
  title = excluded.title, answered_count = excluded.answered_count,
  correct_count = excluded.correct_count, updated_at = excluded.updated_at;
select test.query_is(
  $$select title || '/' || answered_count || '/' || updated_at from public.study_sessions$$,
  '오늘의 학습/1/2000', '세션: 더 오래된 값은 덮어쓰지 못함');
select test.query_is(
  format('select (synced_at = %L)::text from public.study_sessions', :'session_synced'),
  'true', '세션: 무시된 갱신은 synced_at 을 바꾸지 않음');

insert into public.study_sessions
  (id, user_id, mode, title, started_at, ended_at, question_count, answered_count, correct_count, total_elapsed_ms, updated_at)
values
  ('a0000000-0000-4000-8000-000000000001', :user_a, 'today', '오늘의 학습', 1000, 3000, 10, 10, 7, 600000, 3000)
on conflict (id) do update set
  ended_at = excluded.ended_at, answered_count = excluded.answered_count,
  correct_count = excluded.correct_count, total_elapsed_ms = excluded.total_elapsed_ms,
  updated_at = excluded.updated_at;
select test.query_is(
  $$select answered_count || '/' || correct_count || '/' || updated_at from public.study_sessions$$,
  '10/7/3000', '세션: 더 최신 값은 반영됨');
select test.query_is(
  format('select (synced_at > %L)::text from public.study_sessions', :'session_synced'),
  'true', '세션: 반영된 갱신은 synced_at 이 커짐(다른 기기가 내려받을 수 있음)');

-- 복습 상태는 마지막 복습 시각으로 비교한다.
insert into public.review_items
  (user_id, item_type, item_id, stability, difficulty, due_day, last_review_day, last_reviewed_at,
   reps, lapses, wrong_count, consecutive_correct, last_rating, last_confidence, last_correct, updated_at)
values
  (:user_a, 'question', :'q1', 0.4, 8.0, 20800, 20799, 1400, 9, 9, 9, 0, 1, 4, false, 9999)
on conflict (user_id, item_type, item_id) do update set
  stability = excluded.stability, due_day = excluded.due_day, reps = excluded.reps,
  last_reviewed_at = excluded.last_reviewed_at, updated_at = excluded.updated_at;
select test.query_is(
  $$select stability || '/' || reps || '/' || last_reviewed_at from public.review_items$$,
  '1.2/1/1500', '복습 상태: 더 이전 복습의 값은 덮어쓰지 못함');

insert into public.review_items
  (user_id, item_type, item_id, stability, difficulty, due_day, last_review_day, last_reviewed_at,
   reps, lapses, wrong_count, consecutive_correct, last_rating, last_confidence, last_correct, updated_at)
values
  (:user_a, 'question', :'q1', 3.5, 6.1, 20804, 20801, 2500, 2, 0, 0, 2, 3, 1, true, 2500)
on conflict (user_id, item_type, item_id) do update set
  stability = excluded.stability, due_day = excluded.due_day, reps = excluded.reps,
  last_review_day = excluded.last_review_day,
  last_reviewed_at = excluded.last_reviewed_at, updated_at = excluded.updated_at;
select test.query_is(
  $$select stability || '/' || reps || '/' || due_day from public.review_items$$,
  '3.5/2/20804', '복습 상태: 더 최근 복습의 값은 반영됨');

-- 북마크 해제는 삭제 표시로 전달된다.
insert into public.bookmarks (user_id, question_id, created_at, is_deleted, updated_at)
values (:user_a, :'q1', 1600, true, 1800)
on conflict (user_id, question_id) do update set
  is_deleted = excluded.is_deleted, updated_at = excluded.updated_at;
select test.query_is(
  'select is_deleted::text from public.bookmarks', 'true', '북마크: 해제(삭제 표시)가 반영됨');

-- 기록을 지우는 권한은 없다.
select test.throws('delete from public.question_attempts', '42501', 'A: 풀이 기록을 지울 수 없음');
select test.throws('delete from public.review_items', '42501', 'A: 복습 상태를 지울 수 없음');
select test.throws('delete from public.user_goals', '42501', 'A: 학습 목표를 지울 수 없음');

-- ───────────────────────── 7. 다른 사용자(B)는 A 의 기록에 접근할 수 없다 ─────────────────────────

select test.login(:user_b);

select test.query_is('select count(*) from public.user_goals', '0', 'B: A 의 학습 목표가 보이지 않음');
select test.query_is('select count(*) from public.study_sessions', '0', 'B: A 의 학습 세션이 보이지 않음');
select test.query_is('select count(*) from public.question_attempts', '0', 'B: A 의 풀이 기록이 보이지 않음');
select test.query_is('select count(*) from public.review_items', '0', 'B: A 의 복습 상태가 보이지 않음');
select test.query_is('select count(*) from public.review_logs', '0', 'B: A 의 복습 로그가 보이지 않음');
select test.query_is('select count(*) from public.bookmarks', '0', 'B: A 의 북마크가 보이지 않음');
select test.query_is('select count(*) from public.content_reports', '0', 'B: A 의 신고가 보이지 않음');
select test.query_is(
  format('select count(*) from public.profiles where id = %L', :user_a), '0',
  'B: A 의 프로필이 보이지 않음');

select test.affects(
  $$update public.study_sessions set title = '탈취', updated_at = 999999$$, 0,
  'B: A 의 세션을 고칠 수 없음');
select test.affects(
  $$update public.review_items set due_day = 99999, last_reviewed_at = 999999$$, 0,
  'B: A 의 복습 상태를 고칠 수 없음');
select test.affects(
  $$update public.user_goals set daily_minutes = 600, updated_at = 999999$$, 0,
  'B: A 의 학습 목표를 고칠 수 없음');

select test.throws(
  format($$insert into public.question_attempts
    (id, user_id, question_id, selected_idx, is_correct, confidence, elapsed_ms, rating,
     attempted_at, study_day, was_first_attempt, was_due)
    values (gen_random_uuid(), %L, %L, 1, true, 1, 1000, 3, 1, 1, true, false)$$, :user_a, :'q1'),
  '42501', 'B: A 의 이름으로 풀이 기록을 넣을 수 없음');
select test.throws(
  format($$insert into public.bookmarks (user_id, question_id, created_at, updated_at)
           values (%L, %L, 1, 999999)
           on conflict (user_id, question_id) do update set
             is_deleted = false, updated_at = excluded.updated_at$$, :user_a, :'q1'),
  '42501', 'B: A 의 북마크를 업서트로 덮어쓸 수 없음');
select test.throws(
  format($$insert into public.study_sessions
    (id, user_id, mode, title, started_at, question_count, updated_at)
    values ('a0000000-0000-4000-8000-000000000001', %L, 'today', '탈취', 1, 1, 999999)
    on conflict (id) do update set
      user_id = excluded.user_id, title = excluded.title, updated_at = excluded.updated_at$$, :user_b),
  '42501', 'B: A 의 세션 id 로 업서트해 세션을 가로챌 수 없음');
select test.throws(
  format($$insert into public.review_logs
    (id, user_id, item_type, item_id, attempt_id, rating, elapsed_days, scheduled_days,
     stability_after, difficulty_after, desired_retention, reviewed_at, study_day)
    values ('a2000000-0000-4000-8000-000000000001', %L, 'question', %L,
            'a1000000-0000-4000-8000-000000000001', 1, 0, 1, 1, 5, 0.9, 1, 1)
    on conflict (id) do update set rating = excluded.rating$$, :user_b, :'q1'),
  '42501', 'B: A 의 복습 로그 id 로 업서트할 수 없음');

-- B 가 자기 기록을 쓰는 것은 된다.
insert into public.bookmarks (user_id, question_id, created_at, updated_at)
values (:user_b, :'q2', 1, 1);
select test.query_is('select count(*) from public.bookmarks', '1', 'B: 자기 북마크는 쓸 수 있고 자기 것만 보임');

select test.login(:user_a);
select test.query_is(
  $$select title from public.study_sessions$$, '오늘의 학습', 'A: B 의 시도 뒤에도 세션이 그대로임');
select test.query_is('select count(*) from public.bookmarks', '1', 'A: B 의 북마크는 보이지 않음');

-- ───────────────────────── 8. 프로필 ─────────────────────────

select test.affects(
  $$update public.profiles set display_name = '합격생'$$, 1,
  'A: 내 표시 이름만 바뀜(다른 사람 행은 영향 없음)');
select test.throws(
  format($$update public.profiles set id = %L$$, :user_b), '42501',
  'A: 프로필의 id 는 바꿀 수 없음');
select test.throws(
  format($$insert into public.profiles (id) values (%L)$$, :user_b), '42501',
  'A: 프로필을 직접 만들 수 없음');

-- ───────────────────────── 9. 구독은 서버만 쓴다 ─────────────────────────

select test.query_is('select public.has_premium()::text', 'false', 'A: 구독이 없으면 프리미엄이 아님');
select test.throws(
  format($$insert into public.subscriptions (user_id, plan, status, store, product_id, current_period_end)
           values (%L, 'annual', 'active', 'play_store', 'premium_annual', now() + interval '1 year')$$, :user_a),
  '42501', 'A: 앱에서 구독 행을 만들 수 없음');

select test.service();
insert into public.subscriptions (user_id, plan, status, store, product_id, current_period_end)
values (:user_a, 'monthly', 'active', 'play_store', 'premium_monthly', now() + interval '30 days');

select test.login(:user_a);
select test.query_is('select count(*) from public.subscriptions', '1', 'A: 내 구독을 읽을 수 있음');
select test.query_is('select public.has_premium()::text', 'true', 'A: 서버가 기록한 유효 구독이 있으면 프리미엄');
select test.throws(
  $$update public.subscriptions set current_period_end = now() + interval '10 years'$$, '42501',
  'A: 구독 기간을 직접 늘릴 수 없음');
select test.throws('delete from public.subscriptions', '42501', 'A: 구독 행을 지울 수 없음');

select test.login(:user_b);
select test.query_is('select count(*) from public.subscriptions', '0', 'B: A 의 구독이 보이지 않음');
select test.query_is('select public.has_premium()::text', 'false', 'B: A 의 구독으로 프리미엄이 되지 않음');

select test.service();
update public.subscriptions set current_period_end = now() - interval '1 day';
select test.login(:user_a);
select test.query_is('select public.has_premium()::text', 'false', 'A: 기간이 끝난 구독은 프리미엄이 아님');

-- ───────────────────────── 10. 콘텐츠 쓰기는 관리자만 ─────────────────────────

select test.affects(
  format($$update public.questions set answer_idx = 4 where id = %L$$, :'q1'), 0,
  '일반 사용자: 문항 정답을 고칠 수 없음');
select test.throws(
  format($$insert into public.question_choices (id, question_id, idx, body)
           values (gen_random_uuid(), %L, 5, '추가 선지')$$, :'q1'),
  '42501', '일반 사용자: 선지를 추가할 수 없음');
select test.affects(
  $$update public.explanations set body = '바꿔치기'$$, 0,
  '일반 사용자: 해설을 고칠 수 없음');
select test.query_is('select count(*) from public.question_versions', '0', '일반 사용자: 문항 변경 이력이 보이지 않음');
select test.query_is('select public.is_admin()::text', 'false', '일반 사용자: is_admin() 은 false');
select test.throws(
  format($$insert into app_private.admins (user_id) values (%L)$$, :user_a), '42501',
  '일반 사용자: 스스로 관리자가 될 수 없음');

select test.owner();
insert into app_private.admins (user_id) values (:user_a);
select answer_idx as q1_answer, version as q1_version from public.questions where id = :'q1' \gset

select test.login(:user_a);
select test.query_is('select public.is_admin()::text', 'true', '관리자: is_admin() 은 true');
select test.query_is('select count(*) from public.content_reports', '1', '관리자: 신고 목록을 읽을 수 있음');
select test.affects(
  format($$update public.questions
              set stem = stem || ' (정정)', content_hash = 'changed-hash', version = version + 1
            where id = %L$$, :'q1'), 1,
  '관리자: 문항을 고칠 수 있음');
select test.query_is(
  format($$select version || '/' || jsonb_array_length(snapshot -> 'choices') || '/' || (changed_by = %L)::text
             from public.question_versions where question_id = %L$$, :user_a, :'q1'),
  :'q1_version' || '/4/true', '문항 내용이 바뀌면 이전 내용(선지 포함)이 이력으로 남음');
select test.affects(
  format($$insert into public.content_report_reviews (report_id, status, reviewed_by)
           values ('a3000000-0000-4000-8000-000000000001', 'accepted', %L)$$, :user_a), 1,
  '관리자: 신고 처리 결과를 기록할 수 있음');

select test.login(:user_b);
select test.query_is('select count(*) from public.content_report_reviews', '0', 'B: 남의 신고 처리 결과는 보이지 않음');
select test.query_is('select count(*) from public.question_versions', '0', 'B: 관리자가 아니면 변경 이력이 보이지 않음');

-- ───────────────────────── 11. 법령 개정: 표시만 하고 정답은 바꾸지 않는다 ─────────────────────────

select test.owner();
update public.questions
   set law_review_status = 'current', law_basis_date = date '2026-01-01'
 where id in (:'q1', :'q2');
select answer_idx as q2_answer from public.questions where id = :'q2' \gset

insert into public.law_references (id, law_name, article)
values ('b0000000-0000-4000-8000-000000000001', '행정기본법', '제14조');
insert into public.question_law_references (question_id, law_reference_id)
values (:'q2', 'b0000000-0000-4000-8000-000000000001');

insert into public.law_revisions (law_reference_id, effective_date, summary)
values ('b0000000-0000-4000-8000-000000000001', date '2025-06-01', '출제 기준일 이전의 개정');
select test.query_is(
  format('select law_review_status from public.questions where id = %L', :'q2'), 'current',
  '출제 기준일 이전의 개정은 문항에 영향을 주지 않음');

insert into public.law_revisions (law_reference_id, effective_date, summary)
values ('b0000000-0000-4000-8000-000000000001', date '2027-01-01', '출제 기준일 이후의 개정');
select test.query_is(
  format('select law_review_status from public.questions where id = %L', :'q2'), 'affected',
  '관련 법령이 개정되면 문항에 검수 필요 표시가 붙음');
select test.query_is(
  format('select answer_idx::text from public.questions where id = %L', :'q2'), :'q2_answer',
  '법령이 개정돼도 정답은 자동으로 바뀌지 않음');
select test.query_is(
  format('select law_review_status from public.questions where id = %L', :'q1'), 'current',
  '개정된 법령과 연결되지 않은 문항은 그대로임');

-- ───────────────────────── 12. 계정을 지우면 학습 기록도 함께 지워진다 ─────────────────────────

delete from auth.users where id = :user_a;
select test.query_is(
  format($$select (select count(*) from public.user_goals where user_id = %1$L)
              + (select count(*) from public.study_sessions where user_id = %1$L)
              + (select count(*) from public.question_attempts where user_id = %1$L)
              + (select count(*) from public.review_items where user_id = %1$L)
              + (select count(*) from public.review_logs where user_id = %1$L)
              + (select count(*) from public.bookmarks where user_id = %1$L)
              + (select count(*) from public.content_reports where user_id = %1$L)
              + (select count(*) from public.subscriptions where user_id = %1$L)
              + (select count(*) from public.profiles where id = %1$L)$$, :user_a), '0',
  '계정 삭제 시 그 사용자의 모든 기록이 지워짐');
select test.query_is(
  format('select count(*) from public.bookmarks where user_id = %L', :user_b), '1',
  '계정 삭제는 다른 사용자의 기록에 영향을 주지 않음');
select test.query_is('select count(*) from public.questions', '40', '계정 삭제는 콘텐츠에 영향을 주지 않음');

rollback;
