import uuid

import pytest

from passorbit_pipeline import ids


def test_namespace_is_uuid5_of_the_app_domain():
    assert uuid.uuid5(uuid.NAMESPACE_DNS, "passorbit.app") == ids.NAMESPACE
    assert str(ids.NAMESPACE) == "04c9be54-4300-5989-9d48-a0eb124cc7e1"


def test_ids_are_pinned():
    """Literal values: if these change, every id in the app and the database changes."""
    assert ids.subject_id("admin-law") == "1c0fe0ad-6ae2-5fb4-b475-496c4022b8b4"
    assert ids.chapter_id("admin-law", "general") == "da557352-d52f-5612-8d86-906c7ee9b74f"
    assert ids.exam_session_id("national-9-general-admin", 2026) == "97f015eb-ea89-5365-8100-69ac8b82c1d4"
    assert ids.question_id("sample-2026/admin-law/1") == "a43f083f-5dea-5732-ab6e-5e0b578bf78c"
    assert ids.choice_id("sample-2026/admin-law/1", 1) == "686d6732-9357-56ef-806c-f6d03b0d45f9"
    assert ids.explanation_id("sample-2026/admin-law/1") == "1e05a1b4-1bdb-5334-bce8-f3802bd76a66"


def test_name_is_kind_colon_natural_key():
    key = "sample-2026/admin-law/7"
    assert ids.exam_type_id("x") == str(uuid.uuid5(ids.NAMESPACE, "exam_type:x"))
    assert ids.exam_version_id("x-2025") == str(uuid.uuid5(ids.NAMESPACE, "exam_version:x-2025"))
    assert ids.exam_session_id("x", 2026) == str(uuid.uuid5(ids.NAMESPACE, "exam_session:x/2026"))
    assert ids.subject_id("admin-law") == str(uuid.uuid5(ids.NAMESPACE, "subject:admin-law"))
    assert ids.chapter_id("admin-law", "general") == str(uuid.uuid5(ids.NAMESPACE, "chapter:admin-law/general"))
    assert ids.source_id("sample-2026") == str(uuid.uuid5(ids.NAMESPACE, "source:sample-2026"))
    assert ids.question_id(key) == str(uuid.uuid5(ids.NAMESPACE, f"question:{key}"))
    assert ids.choice_id(key, 3) == str(uuid.uuid5(ids.NAMESPACE, f"choice:{key}/3"))
    assert ids.explanation_id(key) == str(uuid.uuid5(ids.NAMESPACE, f"explanation:{key}"))


def test_same_key_gives_same_id_and_kinds_do_not_collide():
    key = "sample-2026/admin-law/7"
    assert ids.question_id(key) == ids.question_id(key)
    assert len({ids.question_id(key), ids.explanation_id(key), ids.source_id(key), ids.subject_id(key)}) == 4
    assert len({ids.choice_id(key, idx) for idx in range(1, 6)}) == 5


def test_ids_are_version_5_uuids():
    assert uuid.UUID(ids.question_id("a/b/1")).version == 5


def test_unknown_kind_is_rejected():
    with pytest.raises(ValueError):
        ids.make_id("user", "x")
