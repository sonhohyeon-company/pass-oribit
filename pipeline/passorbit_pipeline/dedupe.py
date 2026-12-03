"""Stage 3 - dedupe.

Exact duplicates (same normalized stem + same set of choices) are dropped; the
first one in (source, year, number) order is kept and the drop is reported.
Near duplicates (difflib ratio >= threshold, same subject) are NOT dropped: the
later one is flagged needs_review so a human decides.
"""

from __future__ import annotations

import hashlib
import json
from difflib import SequenceMatcher

from .models import Question
from .report import Report

DEFAULT_THRESHOLD = 0.92


def comparable(text: str) -> str:
    return " ".join(text.split()).casefold()


def exact_key(q: Question) -> str:
    payload = json.dumps([comparable(q.stem), sorted(comparable(c) for c in q.choices)], ensure_ascii=False)
    return hashlib.sha256(payload.encode("utf-8")).hexdigest()


def similarity_text(q: Question) -> str:
    return "\n".join([comparable(q.stem), *sorted(comparable(c) for c in q.choices)])


def run(questions: list[Question], report: Report, threshold: float = DEFAULT_THRESHOLD) -> list[Question]:
    ordered = sorted(questions, key=lambda q: (q.source_code, q.year or 0, q.number))

    kept: list[Question] = []
    first_seen: dict[str, Question] = {}
    for q in ordered:
        original = first_seen.setdefault(exact_key(q), q)
        if original is q:
            kept.append(q)
            continue
        report.notes.append(f"dropped exact duplicate {q.key} ({q.origin}); kept {original.key}")
        if _answer_text(q) != _answer_text(original):
            original.flags.append(f"duplicate_answer_conflict: dropped duplicate {q.key} gives a different answer")

    near = 0
    texts = [similarity_text(q) for q in kept]
    matcher = SequenceMatcher(autojunk=False)
    for j, later in enumerate(kept):
        matcher.set_seq2(texts[j])  # difflib caches seq2, so vary seq1
        best_ratio, best = 0.0, None
        for i in range(j):
            if kept[i].subject_code != later.subject_code:
                continue
            matcher.set_seq1(texts[i])
            # the two quick ratios are cheap upper bounds on ratio()
            if matcher.real_quick_ratio() < threshold or matcher.quick_ratio() < threshold:
                continue
            ratio = matcher.ratio()
            if ratio >= threshold and ratio > best_ratio:
                best_ratio, best = ratio, kept[i]
        if best is not None:
            near += 1
            later.flags.append(f"near_duplicate: similar to {best.key} (ratio {best_ratio:.3f})")

    report.stage(
        "dedupe", len(questions), len(kept),
        exact_dropped=len(questions) - len(kept), near_flagged=near, threshold=threshold,
    )  # fmt: skip
    return kept


def _answer_text(q: Question) -> str | None:
    if q.answer is None or not 1 <= q.answer <= len(q.choices):
        return None
    return comparable(q.choices[q.answer - 1])
