import pytest
from helpers import CATALOG_PATH, catalog_data

from passorbit_pipeline.catalog import load_catalog, parse_catalog
from passorbit_pipeline.models import PipelineError


def errors_of(data) -> str:
    with pytest.raises(PipelineError) as error:
        parse_catalog(data)
    return str(error.value)


def test_valid_catalog_parses():
    catalog = parse_catalog(catalog_data())
    assert catalog.subject_order == {"admin-law": 1, "public-admin": 2}
    assert catalog.chapter_codes("admin-law") == ["general", "litigation"]
    assert catalog.chapter_codes("nope") == []


def test_unknown_and_missing_keys_are_rejected():
    data = catalog_data()
    data["subjects"][0]["colour"] = "blue"
    del data["subjects"][1]["is_active"]
    data["extra_table"] = []
    del data["exam_sessions"]
    message = errors_of(data)
    assert "subjects[0]: unknown key 'colour'" in message
    assert "subjects[1]: missing key 'is_active'" in message
    assert "unknown top-level key 'extra_table'" in message
    assert "missing top-level key 'exam_sessions'" in message


def test_wrong_types_are_rejected():
    data = catalog_data()
    data["subjects"][0]["sort_order"] = "1"
    data["subjects"][1]["is_active"] = 1
    data["exam_versions"][0]["total_minutes"] = 0
    data["exam_sessions"][0]["written_exam_date"] = "2026/04/04"
    data["exam_sessions"][0]["date_status"] = "soon"
    message = errors_of(data)
    for expected in (
        "subjects[0].sort_order: expected integer",
        "subjects[1].is_active: expected boolean",
        "exam_versions[0].total_minutes: expected positive integer",
        "exam_sessions[0].written_exam_date: expected date YYYY-MM-DD or null",
        "exam_sessions[0].date_status: expected one of confirmed|tentative|unknown",
    ):
        assert expected in message

    data = catalog_data()  # structure items are checked once the rest is well-formed
    data["exam_versions"][0]["structure"][0]["kind"] = "elective"
    assert "structure[0].kind: expected one of common|major" in errors_of(data)


def test_dangling_references_and_duplicates_are_rejected():
    data = catalog_data()
    data["exam_versions"][0]["exam_type_code"] = "ghost"
    data["exam_versions"][0]["structure"][0]["subject_code"] = "physics"
    data["exam_sessions"][0]["exam_type_code"] = "ghost"
    data["chapters"].append({"subject_code": "physics", "code": "x", "name": "x", "sort_order": 1})
    data["chapters"].append(dict(data["chapters"][0]))
    message = errors_of(data)
    assert "exam_versions[0]: unknown exam_type_code 'ghost'" in message
    assert "structure[0]: unknown subject_code 'physics'" in message
    assert "exam_sessions[0]: unknown exam_type_code 'ghost'" in message
    assert "chapters[3]: unknown subject_code 'physics'" in message
    assert "chapters: duplicate subject_code/code admin-law/general" in message


def test_confirmed_session_needs_a_date():
    data = catalog_data()
    data["exam_sessions"][0]["date_status"] = "confirmed"
    assert "date_status 'confirmed' needs a written_exam_date" in errors_of(data)

    data["exam_sessions"][0]["written_exam_date"] = "2026-04-04"
    assert parse_catalog(data).exam_sessions[0]["written_exam_date"] == "2026-04-04"


def test_missing_file_is_a_pipeline_error(tmp_path):
    with pytest.raises(PipelineError):
        load_catalog(tmp_path / "nope.json")


def test_reference_catalog_in_the_repo_is_valid_and_has_the_agreed_subjects():
    """Schema and the hand-agreed subject/chapter codes. exam_versions / exam_sessions are
    expected to change after official verification, so only their shape is checked."""
    catalog = load_catalog(CATALOG_PATH)

    assert [t["code"] for t in catalog.exam_types] == [
        "national-9-general-admin", "local-9-general-admin", "national-7-general-admin", "local-7-general-admin",
    ]  # fmt: skip
    assert [(s["code"], s["is_active"]) for s in sorted(catalog.subjects, key=lambda s: s["sort_order"])] == [
        ("admin-law", True),
        ("public-admin", True),
        ("constitution", True),
        ("economics", True),
        ("korean", False),
        ("english", False),
        ("korean-history", False),
    ]
    assert catalog.chapter_codes("admin-law") == [
        "general", "legislation", "admin-act", "other-actions", "procedure-info", "enforcement",
        "compensation", "litigation", "special",
    ]  # fmt: skip
    assert catalog.chapter_codes("public-admin") == [
        "foundations", "policy", "organization", "personnel", "finance", "reform-control", "local",
    ]  # fmt: skip
    assert catalog.chapter_codes("constitution") == [
        "general", "rights-general", "rights", "assembly", "executive", "judiciary",
    ]  # fmt: skip
    assert catalog.chapter_codes("economics") == [
        "consumer-producer", "markets", "welfare", "macro", "money", "growth-cycle", "international",
    ]  # fmt: skip
    assert {v["exam_type_code"] for v in catalog.exam_versions} <= {t["code"] for t in catalog.exam_types}
