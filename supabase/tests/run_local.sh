#!/usr/bin/env bash
# 마이그레이션·시드·RLS 를 로컬 PostgreSQL 에서 검증한다. Supabase 계정이나 Docker 없이 돌아간다.
#
# 준비: psql 과, 표준 PG* 환경변수(PGHOST, PGPORT, PGUSER …)로 접속되는 PostgreSQL 15 이상.
#       접속 계정은 데이터베이스와 롤을 만들 수 있어야 한다(로컬 개발용 슈퍼유저).
# 실행: supabase/tests/run_local.sh
#
# 테스트용 데이터베이스를 새로 만들어 쓰고 끝나면 지운다. API 롤(anon, authenticated,
# service_role)은 클러스터 전체에 만들어지므로 개발용 서버에서만 실행한다.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
db="${PASSORBIT_TEST_DB:-passorbit_schema_test}"

sql() { psql -X -q -v ON_ERROR_STOP=1 "$@"; }

sql -d postgres -c "drop database if exists ${db}" -c "create database ${db}"
trap 'sql -d postgres -c "drop database if exists ${db}" >/dev/null' EXIT

echo "· Supabase 기본 환경 흉내 내기"
sql -d "$db" -f "$root/tests/00_supabase_stub.sql"

for migration in "$root"/migrations/*.sql; do
  echo "· 마이그레이션 $(basename "$migration")"
  sql -d "$db" -f "$migration"
done

echo "· 시드 적용(두 번: 다시 넣어도 안전한지 확인)"
sql -d "$db" -f "$root/seed.sql"
sql -d "$db" -f "$root/seed.sql"

echo "· 스키마·RLS 검증"
log="$(mktemp)"
if ! sql -d "$db" -f "$root/tests/schema_test.sql" >"$log" 2>&1; then
  grep -v '^psql:.*NOTICE:  ok - ' "$log" || true
  echo "실패: 위 메시지를 확인하세요." >&2
  rm -f "$log"
  exit 1
fi
passed="$(grep -c 'NOTICE:  ok - ' "$log" || true)"
rm -f "$log"
echo "통과: ${passed}개 검증"
