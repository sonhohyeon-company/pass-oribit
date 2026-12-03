"""Stage 4 - validate: structural checks and the optional answer-key cross-check.

Structural problems go to q.errors (the record can never be exported).
An answer that disagrees with the answer key goes to q.flags (needs_review).
"""

from __future__ import annotations

from collections import Counter

from .models import (
    EXPLANATION_ORIGINS,
    EXPLANATION_REVIEW_STATUSES,
    LAW_REVIEW_STATUSES,
    Question,
    Source,
    is_iso_date,
)
from .report import Report

MIN_CHOICES, MAX_CHOICES = 2, 5
MIN_YEAR, MAX_YEAR = 1948, 2100


def check_question(q: Question, source: Source) -> list[str]:
    """Return the structural errors of one record (empty list = valid)."""
    errors = []
    if not q.stem:
        errors.append("stem_empty: stem is empty")
    if not MIN_CHOICES <= len(q.choices) <= MAX_CHOICES:
        errors.append(f"choice_count: {len(q.choices)} choices (allowed {MIN_CHOICES}-{MAX_CHOICES})")
    if any(not choice for choice in q.choices):
        errors.append("choice_empty: a choice has no text")
    filled = [choice for choice in q.choices if choice]
    if len(set(filled)) != len(filled):
        errors.append("choice_duplicate: two choices have the same text")
    if q.answer is None:
        if not any(error.startswith("answer_") for error in q.errors):
            errors.append("answer_missing: no answer")
    elif not 1 <= q.answer <= len(q.choices):
        errors.append(f"answer_out_of_range: answer {q.answer} with {len(q.choices)} choices")
    if q.year is None:
        errors.append("year_missing: exam year is required on every item")
    elif not MIN_YEAR <= q.year <= MAX_YEAR:
        errors.append(f"year_out_of_range: {q.year}")
    if q.law_basis_date is not None and not is_iso_date(q.law_basis_date):
        errors.append(f"law_basis_date: '{q.law_basis_date}' is not a YYYY-MM-DD date")
    if q.law_review_status is not None and q.law_review_status not in LAW_REVIEW_STATUSES:
        errors.append(f"law_review_status: unknown value '{q.law_review_status}'")
    if q.explanation:
        errors += _check_explanation(q, source)
    return errors


def _check_explanation(q: Question, source: Source) -> list[str]:
    errors = []
    if q.explanation_origin not in EXPLANATION_ORIGINS:
        errors.append(f"explanation_origin: '{q.explanation_origin}' (expected {'|'.join(EXPLANATION_ORIGINS)})")
    if q.explanation_review_status not in EXPLANATION_REVIEW_STATUSES:
        errors.append(
            f"explanation_review_status: '{q.explanation_review_status}' "
            f"(expected {'|'.join(EXPLANATION_REVIEW_STATUSES)})"
        )
    # Samples must stay unmistakably marked as samples.
    if source.is_sample and (q.explanation_origin, q.explanation_review_status) != ("sample", "unreviewed"):
        errors.append("sample_marking: a sample explanation must be origin=sample, review_status=unreviewed")
    if not source.is_sample and q.explanation_origin == "sample":
        errors.append("sample_marking: origin=sample is only allowed for a sample source")
    return errors


def run(
    questions: list[Question],
    sources: dict[str, Source],
    report: Report,
    answer_key: dict[str, int] | None = None,
) -> list[Question]:
    key_counts = Counter(q.key for q in questions)
    invalid = mismatched = checked = 0
    for q in questions:
        q.errors += check_question(q, sources[q.source_code])
        if key_counts[q.key] > 1:
            q.errors.append(
                f"number_duplicate: number {q.number} appears {key_counts[q.key]} times in this source/subject"
            )
        invalid += bool(q.errors)
        if answer_key is not None and q.key in answer_key and q.answer is not None:
            checked += 1
            if answer_key[q.key] != q.answer:
                mismatched += 1
                q.flags.append(f"answer_key_mismatch: input says {q.answer}, answer key says {answer_key[q.key]}")

    details: dict[str, object] = {"invalid": invalid}
    if answer_key is None:
        details["answer_key"] = "none"
    else:
        details.update(answer_key_checked=checked, answer_key_mismatch=mismatched)
        for unused in sorted(set(answer_key) - set(key_counts)):
            report.warnings.append(f"answer key entry {unused} matches no question")
    report.stage("validate", len(questions), len(questions), **details)
    return questions
