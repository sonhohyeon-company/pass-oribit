import hashlib
import json

from helpers import SOURCES, distinct_records, make_question, record

from passorbit_pipeline import export, ids

BUNDLE_KEYS = [
    "schema_version", "content_version", "content_hash", "contains_sample", "exam_types", "exam_versions",
    "exam_sessions", "subjects", "chapters", "sources", "questions",
]  # fmt: skip
QUESTION_KEYS = [
    "id", "source_id", "subject_id", "chapter_id", "year", "number", "stem", "choices", "answer_idx",
    "explanation", "is_sample", "law_basis_date", "law_review_status", "content_hash", "version",
]  # fmt: skip


def reviewed(**overrides):
    return make_question(
        explanation="해설 본문", explanation_origin="editor", explanation_review_status="reviewed", **overrides
    )


def test_bundle_follows_the_contract(catalog):
    q = reviewed(number=3, law_basis_date="2025-01-01")
    bundle = export.build_bundle(catalog, SOURCES, [q])

    assert list(bundle) == BUNDLE_KEYS
    assert bundle["schema_version"] == 1
    assert bundle["contains_sample"] is False

    assert list(bundle["exam_types"][0]) == ["id", "code", "name", "sort_order"]
    version = bundle["exam_versions"][0]
    assert list(version) == [
        "id", "exam_type_id", "code", "valid_from_year", "valid_to_year", "total_minutes", "choices_per_question",
        "structure", "source_url", "source_note", "verified",
    ]  # fmt: skip
    assert version["exam_type_id"] == bundle["exam_types"][0]["id"] == ids.exam_type_id("national-9")
    assert list(version["structure"][0]) == ["subject_code", "subject_name", "question_count", "kind"]
    session = bundle["exam_sessions"][0]
    assert list(session) == ["id", "exam_type_id", "year", "name", "written_exam_date", "date_status", "source_url"]
    assert session["id"] == ids.exam_session_id("national-9", 2026)
    assert list(bundle["subjects"][0]) == ["id", "code", "name", "sort_order", "is_active"]
    assert list(bundle["chapters"][0]) == ["id", "subject_id", "code", "name", "sort_order"]
    assert list(bundle["sources"][0]) == [
        "id", "code", "source_type", "title", "organization", "year", "license", "source_url", "is_sample",
    ]  # fmt: skip

    item = bundle["questions"][0]
    assert list(item) == QUESTION_KEYS
    assert item["id"] == ids.question_id("real-2025/admin-law/3")
    assert item["source_id"] == ids.source_id("real-2025") == bundle["sources"][0]["id"]
    assert item["subject_id"] == ids.subject_id("admin-law")
    assert item["chapter_id"] == ids.chapter_id("admin-law", "general")
    assert (item["year"], item["number"], item["answer_idx"], item["version"]) == (2025, 3, 2, 1)
    assert [(c["idx"], c["body"]) for c in item["choices"]] == list(enumerate(q.choices, 1))
    assert item["choices"][0] == {"id": ids.choice_id(q.key, 1), "idx": 1, "body": q.choices[0]}
    assert item["explanation"] == {
        "id": ids.explanation_id(q.key),
        "body": "해설 본문",
        "origin": "editor",
        "review_status": "reviewed",
    }
    assert (item["is_sample"], item["law_basis_date"], item["law_review_status"]) == (False, "2025-01-01", "unreviewed")


def test_question_without_explanation_or_chapter_exports_nulls(catalog):
    bundle = export.build_bundle(catalog, SOURCES, [make_question(chapter_code=None)])
    item = bundle["questions"][0]
    assert item["explanation"] is None and item["chapter_id"] is None and item["law_basis_date"] is None


def test_ordering_is_stable(catalog):
    questions = [
        make_question(subject_code="public-admin", chapter_code="policy", number=1),
        make_question(source_code="sample-x", number=1),
        make_question(number=10),
        make_question(number=2),
    ]
    forward = export.build_bundle(catalog, SOURCES, questions)
    backward = export.build_bundle(catalog, SOURCES, list(reversed(questions)))

    assert forward == backward
    labels = [(q["subject_id"], q["source_id"], q["number"]) for q in forward["questions"]]
    admin_law, public_admin = ids.subject_id("admin-law"), ids.subject_id("public-admin")
    real, sample = ids.source_id("real-2025"), ids.source_id("sample-x")
    # subjects by sort_order, then source code, then number
    assert labels == [(admin_law, real, 2), (admin_law, real, 10), (admin_law, sample, 1), (public_admin, real, 1)]
    assert [s["code"] for s in forward["sources"]] == ["real-2025", "sample-x"]
    assert [c["code"] for c in forward["chapters"]] == ["general", "litigation", "policy"]


def test_only_sources_that_are_used_are_exported(catalog):
    bundle = export.build_bundle(catalog, SOURCES, [make_question()])
    assert [s["code"] for s in bundle["sources"]] == ["real-2025"]


def test_content_hash_and_version(catalog):
    bundle = export.build_bundle(catalog, SOURCES, [make_question()])

    rest = {k: v for k, v in bundle.items() if k not in ("content_version", "content_hash")}
    canonical = json.dumps(rest, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    assert bundle["content_hash"] == hashlib.sha256(canonical.encode("utf-8")).hexdigest()
    assert bundle["content_version"] == "release-" + bundle["content_hash"][:12]

    changed = export.build_bundle(catalog, SOURCES, [make_question(stem="다른 줄기")])
    assert changed["content_hash"] != bundle["content_hash"]


def test_any_sample_marks_the_whole_bundle_as_sample(catalog):
    bundle = export.build_bundle(catalog, SOURCES, [make_question(), make_question(source_code="sample-x")])
    assert bundle["contains_sample"] is True
    assert bundle["content_version"] == "sample-" + bundle["content_hash"][:12]
    assert [q["is_sample"] for q in bundle["questions"]] == [False, True]


def test_question_content_hash_covers_stem_choices_and_answer(catalog):
    def content_hash(**overrides):
        return export.build_bundle(catalog, SOURCES, [reviewed(**overrides)])["questions"][0]["content_hash"]

    base = content_hash()
    assert len(base) == 64
    assert content_hash(stem="다른 줄기") != base
    assert content_hash(answer=3) != base
    assert content_hash(choices=["첫째 설명이다.", "둘째 설명이다.", "넷째 설명이다.", "셋째 설명이다."]) != base
    assert content_hash(chapter_code="litigation") == base  # metadata is not part of the question hash


def test_law_review_status_defaults(catalog):
    def status(**overrides):
        return export.law_review_status(make_question(**overrides))

    assert status(subject_code="admin-law") == "unreviewed"
    assert status(subject_code="public-admin") == "not_applicable"
    assert status(subject_code="public-admin", law_basis_date="2026-01-01") == "unreviewed"
    assert status(subject_code="public-admin", law_review_status="current") == "current"
    assert status(subject_code="admin-law", law_review_status="not_applicable") == "not_applicable"


def test_json_rendering_is_utf8_indent_1_with_trailing_newline(catalog):
    text = export.render_bundle_json(export.build_bundle(catalog, SOURCES, [make_question()]))
    assert text.startswith('{\n "schema_version": 1,\n')
    assert text.endswith("}\n") and not text.endswith("\n\n")
    assert "신뢰보호" in text and "\\u" not in text


def test_rebuild_is_byte_identical(workspace):
    records = distinct_records(6)
    workspace.write_questions(records)
    assert workspace.build() == 0
    first = (workspace.bundle.read_bytes(), workspace.seed.read_bytes())

    assert workspace.build() == 0
    assert (workspace.bundle.read_bytes(), workspace.seed.read_bytes()) == first

    # the order of the input records and files does not matter either
    (workspace.input / "questions.json").unlink()
    workspace.write_questions(list(reversed(records[:3])), "z.json")
    workspace.write_questions(list(reversed(records[3:])), "a.json")
    assert workspace.build() == 0
    assert (workspace.bundle.read_bytes(), workspace.seed.read_bytes()) == first


def test_outputs_contain_no_timestamps_or_machine_paths(workspace):
    workspace.write_questions(distinct_records(2))
    assert workspace.build() == 0
    for path in (workspace.bundle, workspace.seed):
        text = path.read_text(encoding="utf-8")
        assert str(workspace.root) not in text
        assert "generated_at" not in text and "built_at" not in text
        assert text.endswith("\n") and "\r" not in text


def test_release_build_of_reviewed_real_data_succeeds(workspace, capsys):
    workspace.write_questions(distinct_records(3))

    assert workspace.build("--release") == 0

    bundle = workspace.read_bundle()
    assert bundle["contains_sample"] is False
    assert bundle["content_version"].startswith("release-")
    assert "Contains no sample data" in workspace.seed.read_text(encoding="utf-8")
    assert "BUILD OK (release)" in capsys.readouterr().out


def test_release_refuses_sample_questions(workspace, capsys):
    records = distinct_records(3)
    records[2].update(source_code="sample-x", explanation_origin="sample", explanation_review_status="unreviewed")
    workspace.write_questions(records)

    assert workspace.build("--release") == 1

    assert not workspace.bundle.exists() and not workspace.seed.exists()
    out = capsys.readouterr().out
    assert "release refused: 1 sample source(s): sample-x" in out
    assert "release refused: 1 sample question(s): sample-x/admin-law/3" in out
    assert "nothing was written" in out

    assert workspace.build() == 0  # the same input is fine for a non-release (sample) build
    assert workspace.read_bundle()["content_version"].startswith("sample-")


def test_release_refuses_unreviewed_explanations(workspace, capsys):
    records = distinct_records(3)
    records[1].update(explanation_origin="ai_draft", explanation_review_status="unreviewed")
    workspace.write_questions(records)

    assert workspace.build("--release") == 1

    assert not workspace.bundle.exists() and not workspace.seed.exists()
    out = capsys.readouterr().out
    assert "release refused: 1 question(s) with an unreviewed explanation: real-2025/admin-law/2" in out


def test_release_does_not_overwrite_an_earlier_build(workspace):
    workspace.write_questions([record(source_code="sample-x", explanation_origin="sample",
                                      explanation_review_status="unreviewed")])  # fmt: skip
    assert workspace.build() == 0
    before = workspace.bundle.read_bytes()

    assert workspace.build("--release") == 1
    assert workspace.bundle.read_bytes() == before


def test_release_allows_reviewed_ai_drafts_and_questions_without_explanation(workspace):
    records = distinct_records(2)
    records[0].update(explanation_origin="ai_draft", explanation_review_status="reviewed")
    records[1].update(explanation=None, explanation_origin=None, explanation_review_status=None)
    workspace.write_questions(records)
    assert workspace.build("--release") == 0


def test_build_with_nothing_approved_fails(workspace, capsys):
    workspace.write_questions([record(status="needs_review")])
    assert workspace.build() == 1
    assert "no approved questions to export" in capsys.readouterr().out
    assert not workspace.bundle.exists()
