"""Data structures and enums shared by every stage."""

from __future__ import annotations

import re
from dataclasses import dataclass, field
from datetime import date

STATUSES = ("approved", "needs_review", "rejected")
SOURCE_TYPES = ("official_exam", "mock_composed", "sample")
EXPLANATION_ORIGINS = ("official", "editor", "ai_draft", "sample")
EXPLANATION_REVIEW_STATUSES = ("unreviewed", "reviewed")
LAW_REVIEW_STATUSES = ("not_applicable", "unreviewed", "current", "affected", "superseded")

# Subjects whose answers depend on statute text. Their questions default to
# law_review_status "unreviewed"; every other subject defaults to
# "not_applicable" unless the record carries a law_basis_date.
LAW_SUBJECT_CODES = frozenset({"admin-law"})


class PipelineError(Exception):
    """Hard error: broken configuration or unreadable input. Stops the run."""


def is_iso_date(value: object) -> bool:
    """True for a real calendar date written exactly as YYYY-MM-DD."""
    if not isinstance(value, str) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", value):
        return False
    try:
        date.fromisoformat(value)
    except ValueError:
        return False
    return True


@dataclass(frozen=True)
class Source:
    code: str
    source_type: str
    title: str
    organization: str
    year: int
    license: str
    source_url: str | None
    is_sample: bool


@dataclass
class Question:
    """One question record as it travels through the stages.

    Stages never raise on a bad record. They append to:
      errors - structural problems; the record can never be exported
      flags  - "needs_review" reasons; only review/decisions.json can clear them
    """

    source_code: str
    subject_code: str
    number: int
    year: int | None
    stem: str
    choices: list[str]
    answer: int | None  # 1-based index into choices
    chapter_code: str | None = None
    explanation: str | None = None
    explanation_origin: str | None = None
    explanation_review_status: str | None = None
    law_basis_date: str | None = None
    law_review_status: str | None = None
    status: str = "needs_review"  # status claimed by the input record
    origin: str = ""  # "file.csv:12", used in messages
    errors: list[str] = field(default_factory=list)
    flags: list[str] = field(default_factory=list)
    final_status: str = ""  # set by the review stage

    @property
    def key(self) -> str:
        """Natural key; also the key used in decisions.json and for ids."""
        return f"{self.source_code}/{self.subject_code}/{self.number}"
