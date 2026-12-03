"""Deterministic ids: UUIDv5 over "<kind>:<natural key>".

Re-running the pipeline always yields the same id for the same natural key,
so the app and the database can upsert by id.
"""

from __future__ import annotations

import uuid

NAMESPACE = uuid.uuid5(uuid.NAMESPACE_DNS, "passorbit.app")

KINDS = frozenset(
    {"exam_type", "exam_version", "exam_session", "subject", "chapter", "source", "question", "choice", "explanation"}
)


def make_id(kind: str, natural_key: str) -> str:
    if kind not in KINDS:
        raise ValueError(f"unknown id kind: {kind!r}")
    return str(uuid.uuid5(NAMESPACE, f"{kind}:{natural_key}"))


def exam_type_id(code: str) -> str:
    return make_id("exam_type", code)


def exam_version_id(code: str) -> str:
    return make_id("exam_version", code)


def exam_session_id(exam_type_code: str, year: int) -> str:
    return make_id("exam_session", f"{exam_type_code}/{year}")


def subject_id(code: str) -> str:
    return make_id("subject", code)


def chapter_id(subject_code: str, chapter_code: str) -> str:
    return make_id("chapter", f"{subject_code}/{chapter_code}")


def source_id(code: str) -> str:
    return make_id("source", code)


def question_id(question_key: str) -> str:
    """question_key is "<source_code>/<subject_code>/<number>"."""
    return make_id("question", question_key)


def choice_id(question_key: str, idx: int) -> str:
    return make_id("choice", f"{question_key}/{idx}")


def explanation_id(question_key: str) -> str:
    return make_id("explanation", question_key)
