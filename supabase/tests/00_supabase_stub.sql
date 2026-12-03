-- Supabase 가 기본으로 제공하는 것 중 마이그레이션이 기대는 부분만 흉내 낸다.
-- 순수 PostgreSQL 에서 스키마와 RLS 를 검증하기 위한 테스트 전용 파일이며,
-- 실제 Supabase 프로젝트에는 적용하지 않는다.

do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'anon') then
    create role anon nologin;
  end if;
  if not exists (select 1 from pg_roles where rolname = 'authenticated') then
    create role authenticated nologin;
  end if;
  if not exists (select 1 from pg_roles where rolname = 'service_role') then
    create role service_role nologin bypassrls;
  end if;
end;
$$;

create schema auth;

create table auth.users (
  id          uuid primary key default gen_random_uuid(),
  email       text unique,
  created_at  timestamptz not null default now()
);

-- PostgREST 가 요청마다 넣어 주는 JWT 클레임에서 사용자 id 를 읽는다(Supabase 와 같은 방식).
create function auth.uid()
returns uuid
language sql
stable
as $$
  select coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub'
  )::uuid
$$;

grant usage on schema auth to anon, authenticated, service_role;
grant execute on function auth.uid() to anon, authenticated, service_role;

-- Supabase 는 public 스키마의 새 표·함수를 API 롤에 기본으로 열어 둔다.
-- 마이그레이션이 그 기본값을 제대로 거두는지 보려고 같은 상태를 만든다.
alter default privileges in schema public grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public grant all on functions to anon, authenticated, service_role;

-- ───────────────────────── 테스트 도우미 ─────────────────────────

create schema test;
grant usage on schema test to public;

-- 로그인한 사용자로 전환한다(트랜잭션 안에서만 유효).
create function test.login(p_user uuid)
returns void
language plpgsql
as $$
begin
  reset role;
  perform set_config(
    'request.jwt.claims',
    jsonb_build_object('sub', p_user, 'role', 'authenticated')::text,
    true
  );
  set local role authenticated;
end;
$$;

-- 로그인하지 않은 방문자로 전환한다.
create function test.anonymous()
returns void
language plpgsql
as $$
begin
  reset role;
  perform set_config('request.jwt.claims', '', true);
  set local role anon;
end;
$$;

-- 결제 웹훅 등 서버 쪽 코드가 쓰는 서비스 롤로 전환한다.
create function test.service()
returns void
language plpgsql
as $$
begin
  reset role;
  perform set_config('request.jwt.claims', '', true);
  set local role service_role;
end;
$$;

-- 표 소유자(관리 콘솔·마이그레이션)로 돌아간다.
create function test.owner()
returns void
language plpgsql
as $$
begin
  reset role;
  perform set_config('request.jwt.claims', '', true);
end;
$$;

create function test.eq(p_actual text, p_expected text, p_label text)
returns void
language plpgsql
as $$
begin
  if p_actual is distinct from p_expected then
    raise exception 'FAIL %: expected [%] but got [%]', p_label, p_expected, p_actual;
  end if;
  raise notice 'ok - %', p_label;
end;
$$;

-- 조회 결과(한 값)가 기대와 같은지 확인한다.
create function test.query_is(p_sql text, p_expected text, p_label text)
returns void
language plpgsql
as $$
declare
  actual text;
begin
  execute p_sql into actual;
  perform test.eq(actual, p_expected, p_label);
end;
$$;

-- 문장이 지정한 SQLSTATE 로 실패하는지 확인한다.
create function test.throws(p_sql text, p_state text, p_label text)
returns void
language plpgsql
as $$
declare
  got_state text;
  got_message text;
begin
  begin
    execute p_sql;
  exception when others then
    get stacked diagnostics got_state = returned_sqlstate, got_message = message_text;
  end;
  if got_state is null then
    raise exception 'FAIL %: expected SQLSTATE % but the statement succeeded', p_label, p_state;
  end if;
  if got_state <> p_state then
    raise exception 'FAIL %: expected SQLSTATE % but got % (%)',
      p_label, p_state, got_state, got_message;
  end if;
  raise notice 'ok - %', p_label;
end;
$$;

-- 문장이 영향을 준 행 수가 기대와 같은지 확인한다.
create function test.affects(p_sql text, p_expected bigint, p_label text)
returns void
language plpgsql
as $$
declare
  n bigint;
begin
  execute p_sql;
  get diagnostics n = row_count;
  if n <> p_expected then
    raise exception 'FAIL %: expected % affected rows but got %', p_label, p_expected, n;
  end if;
  raise notice 'ok - %', p_label;
end;
$$;

grant execute on all functions in schema test to public;
