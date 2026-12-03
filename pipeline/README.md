# PASS ORBIT 콘텐츠 파이프라인

문항 데이터를 읽어 앱 번들(`app/assets/content/bundle.json`)과 Supabase 시드(`supabase/seed.sql`)를 만드는 파이썬 도구입니다.

```
ingest → normalize → dedupe → validate → classify → review → export
```

- 핵심 코드는 **표준 라이브러리만** 사용합니다(Python 3.11 이상 문법, 테스트는 3.13에서만 실행). `pypdf`는 `import-pdf` 명령에서만 쓰는 선택 의존성입니다.
- 출력 파일 두 개는 **생성물**입니다. 직접 고치지 말고 입력을 고친 뒤 다시 빌드하세요.

> **앱에 들어가는 문항은 `data/official/`의 2023~2026년 국가직·지방직 9급·7급 실제 기출 818문항입니다**(895문항 중 77문항 반려)(출처와 확인 방법은 [설계 문서 9장](../docs/ARCHITECTURE.md#9-콘텐츠-파이프라인과-데이터-이용-조건)).
> `data/sample/`의 40문항은 직접 쓴 테스트용 문항이며 테스트에서만 씁니다. 샘플로 빌드하면 출처·문항·해설·번들·시드에 모두 샘플 표시가 들어갑니다.

## 실행 방법

모든 명령은 `pipeline/` 디렉터리에서 실행합니다.

```bash
cd pipeline

# 번들 + 시드 생성 (앱에 들어가는 실제 기출)
python -m passorbit_pipeline build --release \
  --input data/official \
  --catalog data/reference/exam_catalog.json \
  --out-bundle ../app/assets/content/bundle.json \
  --out-seed ../supabase/seed.sql

# 출력 없이 검사만 (review 단계까지 실행하고 보고서만 출력)
python -m passorbit_pipeline validate --input data/official

# 테스트
python -m pip install pytest      # 가상환경을 만든다면 .venv/ (gitignore 됨) 또는 저장소 밖에
python -m pytest
```

| 명령 | 하는 일 |
| --- | --- |
| `build` | 전 단계를 실행하고 번들과 시드를 씁니다. 오류가 하나라도 있으면 **아무것도 쓰지 않고** 종료 코드 1로 끝납니다. |
| `build --release` | 위와 같되, 샘플 출처·샘플 문항·미검수 해설이 하나라도 있으면 내보내기를 거부합니다. |
| `validate` | `review` 단계까지 실행하고 보고서만 출력합니다. |
| `import-pdf` | PDF·HWP·HWPX에서 텍스트를 뽑아 초안 JSON을 만듭니다(모두 `needs_review`). 아래 참고. |

공통 옵션:

| 옵션 | 기본값 |
| --- | --- |
| `--input DIR` | (필수) 입력 디렉터리 |
| `--catalog FILE` | `data/reference/exam_catalog.json` |
| `--rules FILE` | 카탈로그와 같은 폴더의 `chapter_rules.json` |
| `--answers FILE` | `<input>/answers.csv` (있을 때만) |
| `--decisions FILE` | `<input>/review/decisions.json` (있을 때만) |
| `--near-threshold N` | `0.92` (유사 중복 판정 비율) |
| `--verbose` | 검수 대기 항목과 메모를 전부 출력 (기본은 30줄까지) |

실행하면 단계별 요약이 나옵니다.

```
[ingest   ] in=40    out=40    files=2 sources=1
[normalize] in=40    out=40    changed=0
[dedupe   ] in=40    out=40    exact_dropped=0 near_flagged=0 threshold=0.92
[validate ] in=40    out=40    invalid=0 answer_key=none
[classify ] in=40    out=40    given=40 by_rules=0 unclassified=0
[review   ] in=40    out=40    approved=40 needs_review=0 rejected=0 decisions=0
[export   ] in=40    out=40    choices=160 explanations=40 sources=1
needs_review reasons: (none)
```

## 폴더 구조

```
pipeline/
  passorbit_pipeline/      단계별 모듈 (ingest, normalize, dedupe, validate, classify, review, export)
    seed_sql.py            번들 → seed.sql
    pdf_text.py            PDF 텍스트 파서 (import-pdf)
    catalog.py, ids.py, runner.py, cli.py, report.py, models.py
  data/reference/
    exam_catalog.json      시험·과목·단원 기준 데이터 (사람이 관리, id 없음)
    chapter_rules.json     단원 분류용 키워드 규칙
  data/sample/             샘플 입력 (sources.json + CSV 2개)
  data/official/           실제 기출 입력 (sources.json, 시험지별 JSON 41개, answers.csv, review/decisions.json)
  tests/
```

## 입력 형식

입력 디렉터리 하나가 데이터 세트 하나입니다. 샘플과 실제 데이터는 **디렉터리를 나눠** 두세요(`--release`는 샘플이 섞인 입력을 거부합니다).

```
<input>/
  sources.json            필수. 출처 목록
  *.csv, *.json           문항 파일 (파일 이름 순으로 읽음)
  answers.csv             선택. 정답표 (대조용)
  review/decisions.json   선택. 검수 결정
```

### sources.json

```json
[{"code": "sample-2026", "source_type": "sample", "title": "…", "organization": "…",
  "year": 2026, "license": "…", "source_url": null, "is_sample": true}]
```

- `source_type`: `official_exam` | `mock_composed` | `sample`
- `is_sample`은 `source_type`이 `sample`일 때만 `true`여야 합니다(어긋나면 오류).
- 키가 빠지거나 남으면 오류입니다.

### 문항 CSV (UTF-8, 첫 줄은 헤더)

```
source_code,subject_code,chapter_code,year,number,stem,choice_1,choice_2,choice_3,choice_4,choice_5,
answer,explanation,explanation_origin,explanation_review_status,law_basis_date,status
```

| 열 | 설명 |
| --- | --- |
| `source_code`, `subject_code`, `number`, `stem` | 필수. `source_code`는 sources.json에, `subject_code`는 카탈로그에 있어야 합니다. |
| `year` | 시험 연도. 비어 있으면 그 문항은 내보낼 수 없습니다. |
| `choice_1`…`choice_5` | 선택지. 뒤쪽 빈 칸은 무시합니다(4지선다면 `choice_5`를 비움). |
| `answer` | 정답 번호(1부터). `③` 같은 원문자도 됩니다. |
| `chapter_code` | 단원 코드. 비우면 키워드 규칙으로 분류합니다. |
| `explanation`, `explanation_origin`, `explanation_review_status` | 해설과 그 출처(`official`\|`editor`\|`ai_draft`\|`sample`), 검수 상태(`unreviewed`\|`reviewed`) |
| `law_basis_date` | 정답이 법령 조문에 근거할 때 기준일(`YYYY-MM-DD`) |
| `status` | `approved` \| `needs_review` \| `rejected`. 비우면 `needs_review` |
| `law_review_status` (선택 열) | 기본값을 바꾸고 싶을 때만: `not_applicable`\|`unreviewed`\|`current`\|`affected`\|`superseded` |

- 모르는 열 이름이 있으면 오류입니다(오타 방지). 쉼표가 들어간 칸은 큰따옴표로 감싸야 합니다.
- 엑셀에서 저장한 UTF-8(BOM) 파일도 읽습니다.

### 문항 JSON

같은 필드 이름을 가진 객체의 배열입니다. 선택지는 `choice_1…5` 대신 `"choices": ["…", "…"]` 배열로 줄 수 있습니다.

### answers.csv (정답표)

```
source_code,subject_code,number,answer
```

### exam_catalog.json (기준 데이터)

`exam_types`, `exam_versions`, `exam_sessions`, `subjects`, `chapters` 다섯 목록을 담습니다. **id는 넣지 않습니다**(파이프라인이 만듭니다). 로더는 엄격해서 키가 빠지거나 남거나, 형식이 다르거나, 없는 코드를 가리키면 빌드가 실패합니다.

| 목록 | 키 |
| --- | --- |
| `exam_types` | `code`, `name`, `sort_order` |
| `exam_versions` | `code`, `exam_type_code`, `valid_from_year`, `valid_to_year`(정수\|null), `total_minutes`, `choices_per_question`, `structure`, `source_url`(문자열\|null), `source_note`(문자열\|null), `verified`(불리언) |
| `exam_versions[].structure[]` | `subject_code`(subjects에 있어야 함), `subject_name`, `question_count`, `kind`(`common`\|`major`) |
| `exam_sessions` | `exam_type_code`, `year`, `name`, `written_exam_date`(`YYYY-MM-DD`\|null), `date_status`(`confirmed`\|`tentative`\|`unknown`), `source_url`(문자열\|null). `confirmed`면 날짜 필수, `(exam_type_code, year)`는 중복 불가 |
| `subjects` | `code`, `name`, `sort_order`, `is_active` |
| `chapters` | `subject_code`, `code`, `name`, `sort_order` |

현재 `exam_versions`는 **공식 자료 확인 전 임시값**(`verified: false`)이고 `exam_sessions`는 비어 있습니다.

## 단계별 규칙

문제가 있는 문항은 예외를 던지지 않고 두 가지 표시를 답니다.

- **errors** — 구조적 오류. 이 문항은 어떤 경우에도 내보내지 않습니다.
- **flags** — 검수 필요 사유. `decisions.json`으로 승인해야만 내보냅니다.

| 단계 | 규칙 |
| --- | --- |
| **ingest** | CSV/JSON을 읽습니다. 모르는 출처·과목, 숫자가 아닌 번호·연도, 모르는 `status`·필드는 **즉시 오류**(빌드 실패)입니다. |
| **normalize** | 유니코드 NFC, 공백 정리, 원문자(➀❶ → ①)·따옴표(“” → ")·가운뎃점(ㆍ → ·) 통일, 선택지 앞 번호(`①`, `1)`, `(1)`, `1.`) 제거. 문항 줄기와 해설의 줄바꿈은 유지합니다(`<보기>` 등). 선택지 앞 번호는 **자기 순번과 같을 때만** 지웁니다(`3.5%`, `2인 이상`은 그대로). |
| **dedupe** | 정규화한 (줄기 + 정렬한 선택지)의 해시가 같으면 **완전 중복**: (출처, 연도, 번호) 순으로 첫 문항만 남기고 나머지는 버리며 보고서 notes에 남깁니다. 버려진 문항의 정답이 다르면 남긴 문항에 `duplicate_answer_conflict` 표시. 같은 과목 안에서 difflib 유사도가 임계값(기본 0.92) 이상이면 **유사 중복**: 버리지 않고 뒤 문항에 `near_duplicate` 표시. |
| **validate** | 선택지 2~5개, 정답 범위, 빈·중복 선택지, 빈 줄기, 연도, 같은 (출처, 과목) 안의 번호 중복, 해설 출처/검수 상태 값, 날짜 형식을 검사합니다(errors). 샘플 출처의 해설은 반드시 `sample`/`unreviewed`여야 하고, 실제 출처의 해설에는 `sample`을 쓸 수 없습니다. 정답표와 다르면 `answer_key_mismatch` 표시(flag). |
| **classify** | 입력의 `chapter_code`가 유효하면 그대로 씁니다. 없거나 틀리면 `chapter_rules.json`의 키워드로 점수를 매겨(줄기+선택지에 나온 서로 다른 키워드 수) 1등 단원을 고릅니다. 일치 없음·동점이면 단원을 비우고 `chapter_unclassified`/`chapter_tie` 표시. 입력 코드가 틀렸으면 `chapter_unknown` 표시. |
| **review** | 최종 상태를 정합니다(아래). `approved`만 내보냅니다. |
| **export** | 번들 dict 하나를 만들고 거기서 `bundle.json`과 `seed.sql`을 둘 다 만듭니다. |

### 검수 흐름 (review)

1. 문항의 최종 상태는 기본적으로 입력의 `status`입니다.
2. 어느 단계에서든 표시(flag)가 붙으면 `approved`였더라도 `needs_review`로 내려갑니다.
3. `validate`나 `build` 출력의 `needs_review reasons`에서 사유를 확인합니다.
4. 확인한 뒤 `<input>/review/decisions.json`에 결정을 적습니다. 키는 `<source_code>/<subject_code>/<number>`입니다.

```json
{
  "kr-2025/admin-law/7": {"status": "approved", "chapter_code": "litigation", "note": "유사 문항 아님 확인"},
  "kr-2025/admin-law/9": {"status": "rejected", "note": "3번과 사실상 같은 문항"}
}
```

- `status`(필수): `approved` | `rejected`, `chapter_code`(선택): 단원 지정, `note`(선택): 메모
- 결정은 입력의 `status`와 모든 표시보다 우선합니다. **표시가 붙은 문항은 이 파일로만 승인할 수 있습니다.**
- 구조적 오류(errors)가 있는 문항은 승인할 수 없습니다. `approved`로 표시된 문항에 오류가 있으면 빌드가 실패합니다(조용히 빠지는 일을 막기 위함). 초안처럼 `needs_review`인 문항의 오류는 보고서에만 나옵니다.
- 주의: 결정은 문항 키에만 묶입니다. 승인 뒤 문항 내용을 고쳐도 승인은 유지되므로, 내용을 바꿨다면 결정도 다시 확인하세요.

### 릴리스 빌드 (`--release`)

다음 중 하나라도 있으면 종료 코드 1로 끝나고 파일을 쓰지 않습니다.

- 샘플 출처 또는 샘플 문항
- `review_status`가 `reviewed`가 아닌 해설(AI 초안 포함)

해설이 없는 문항, 사람이 검수한(`reviewed`) 해설은 통과합니다. `verified: false`인 시험 버전이 있으면 경고만 출력합니다.

## 출력

### 식별자

모든 id는 UUIDv5입니다. 네임스페이스는 `uuid5(NAMESPACE_DNS, "passorbit.app")`, 이름은 `"<종류>:<자연키>"`입니다. 같은 입력이면 항상 같은 id가 나옵니다.

| 종류 | 자연키 |
| --- | --- |
| `exam_type`, `exam_version`, `subject`, `source` | `<code>` |
| `exam_session` | `<exam_type_code>/<year>` |
| `chapter` | `<subject_code>/<chapter_code>` |
| `question`, `explanation` | `<source_code>/<subject_code>/<number>` |
| `choice` | `<문항 자연키>/<idx>` |

출처 코드·과목 코드·문항 번호를 바꾸면 id가 바뀝니다. 한번 배포한 뒤에는 바꾸지 마세요.

### bundle.json

- 정렬: 과목은 `sort_order`, 문항은 (과목 순서, 출처 코드, 번호), 선택지는 `idx`. 출처는 내보낸 문항이 실제로 쓰는 것만 포함합니다.
- `ensure_ascii=False`, 들여쓰기 1칸, 끝에 줄바꿈 하나, **시각 정보 없음** → 같은 입력이면 바이트 단위로 같은 파일이 나옵니다.
- `content_hash`: `content_version`·`content_hash`를 뺀 전체의 정규 JSON(키 정렬, 공백 없음)의 sha256
- `content_version`: 샘플이 하나라도 있으면 `sample-<해시 앞 12자>`, 없으면 `release-<해시 앞 12자>`
- 문항의 `content_hash`: `{stem, choices(순서대로), answer_idx}`의 sha256. 해설·단원 같은 부가 정보는 포함하지 않습니다.
- `law_review_status` 기본값: 행정법총론은 `unreviewed`, 그 밖의 과목은 `not_applicable`. 단, `law_basis_date`가 있으면 과목과 관계없이 `unreviewed`, 입력에 `law_review_status`가 있으면 그 값.
- `version`은 항상 1입니다(파이프라인은 이력을 관리하지 않습니다).

### seed.sql

- `begin; … commit;` 한 트랜잭션, 외래키 순서대로 표마다 `insert … on conflict (id) do update set …` 한 문장
- 문자열은 작은따옴표를 두 번 써서 이스케이프하고, 역슬래시가 있으면 `E'…'` 형식으로 씁니다. jsonb는 `'…'::jsonb`
- `questions.status`는 모두 `'approved'`, `explanations.is_published`는 검수된(`reviewed`) 해설만 `true`
- 다시 실행하면 같은 id의 행을 갱신합니다. **번들에서 빠진 행을 지우지는 않습니다**(예: 문항을 반려해도 DB의 기존 행은 남음).

## PDF·HWP·HWPX 가져오기 (import-pdf)

형식은 확장자가 아니라 파일 앞부분으로 고릅니다(공개된 `.hwpx` 중 실제로는 HWP인 파일이 있음).

- **HWPX**(압축된 XML)와 **HWP 5.0**(OLE 복합 문서)은 표준 라이브러리만으로 문단을 읽습니다. 표 안 문단(<보기>, 사례 상자)은 그 표가 있는 문단 뒤에 이어 붙고, 탭·전각 공백은 공백 하나로 바꿉니다.
- 그림·수식·두 칸 이상의 표는 `⟦그림⟧` `⟦수식⟧` `⟦표⟧` 표시로 남깁니다. 글자만으로 보여 줄 수 없는 문항이니 검수에서 반려하세요. 한 칸짜리 표(글상자)는 표시 없이 글자만 남깁니다.
- 암호가 걸린 문서와 배포용 문서는 읽지 않습니다.
- 공공데이터포털의 2023~2026년 9급·7급 시험지 39개(HWPX 22, HWP 17)로 확인했습니다. 모두 문항 수와 문항별 선지 4개가 맞게 나뉘었습니다.

```bash
python -m passorbit_pipeline import-pdf 행정법총론_가.hwpx \
  --source-code kr-national9-2026 --subject-code admin-law --year 2026 \
  --answers data/official/answers.csv --out data/official/kr-national9-2026-admin-law.json
```

PDF:

```bash
python -m pip install pypdf
python -m passorbit_pipeline import-pdf 시험지.pdf \
  --source-code kr-2025 --subject-code admin-law --year 2025 \
  --answers answers.csv --out data/real/drafts_admin_law.json \
  --dump-text /tmp/raw.txt        # 선택: 추출한 원문 텍스트 저장(파서 조정용)
```

- pypdf로 텍스트를 뽑은 뒤 텍스트 파서로 문항을 나눕니다. 인식하는 형태는 문항 머리 `문 1.` / `1.`, 선택지 `①②③④(⑤)` 또는 `1)` `(1)`입니다.
- 결과는 문항 JSON 형식의 초안이며 **전부 `status: "needs_review"`** 입니다. 사람이 원문과 대조한 뒤 `status`를 고치거나 `decisions.json`으로 승인해야 내보내집니다.
- **이 파서는 실제 시험지 PDF로 검증하지 않았습니다.** 테스트는 직접 만든 문자열과 아주 단순한 합성 PDF로만 했습니다. 2단 편집 시험지는 텍스트 추출 순서가 섞일 수 있어 조정이 필요하고, 표·그림·머리말/꼬리말·표지의 번호 목록도 잘못 읽을 수 있습니다. 스캔본(이미지 PDF)은 지원하지 않습니다(OCR 없음).
- 번호만 있는 머리(`12.`)는 직전 문항 번호 + 1일 때만 새 문항으로 봅니다. 선택지 번호는 순서대로(1, 2, 3…) 나올 때만 인정합니다.

## 검증된 것과 안 된 것

검증됨:

- `python -m pytest` — 단계별 규칙, 결정적 id, 바이트 동일 재빌드, 릴리스 거부, SQL 인용, 샘플 세트 전체 빌드(40문항/160선택지)
- 생성한 `seed.sql`은 `supabase/tests/run_local.sh`가 실제 마이그레이션(`supabase/migrations/`)을 적용한 로컬 PostgreSQL 16 DB에 두 번 실행합니다. 두 번째 실행에서도 오류가 없고 문항 변경 이력이 생기지 않는 것을 확인합니다. 작은따옴표·역슬래시·줄바꿈이 든 문자열이 그대로 저장되는 것은 임시 스키마에서 수동으로 확인했습니다. **호스팅된 Supabase 프로젝트에는 아직 적용해 보지 않았습니다.**

검증 안 됨:

- **샘플 문항의 내용.** 직접 작성했고 사람이 검수하지 않았습니다. 법령 조문 번호와 기간 등은 원문 대조 없이 썼습니다(일부만 검색 결과로 확인). 그래서 모든 해설이 `unreviewed`이고, 조문에 근거한 문항은 `law_review_status: "unreviewed"`입니다.
- **exam_catalog.json의 시험 버전**(과목 구성, 시험 시간). 공식 자료 확인 전 임시값입니다.
- **PDF 파서.** 실제 시험지 PDF로 문항을 만든 적이 없습니다(HWP·HWPX 경로는 위처럼 확인). 2026년 PDF는 「」가 빠지고 쪽 머리글이 섞여 한글 파일 사본을 썼습니다.
- **단원 키워드 규칙.** 샘플 40문항에서 단원 코드를 지우고 돌리면 38개가 맞고 2개는 동점으로 검수 대기가 됩니다. 실제 기출 818문항에서는 규칙이 594문항만 하나로 정했고 그중에도 틀린 것이 있어(예: 예비타당성조사 → 지방행정), 818문항 모두 사람이 단원을 정했습니다.
