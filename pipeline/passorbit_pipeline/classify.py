"""Stage 5 - classify: attach a chapter to every question.

A valid chapter_code from the input is kept. Otherwise keyword rules decide:
each keyword found in stem+choices scores one point for its chapter; the single
best chapter wins. No hit or a tie leaves the chapter empty and flags the
question needs_review.

Rules file (data/reference/chapter_rules.json):
  {"<subject_code>": {"<chapter_code>": ["keyword", ...], ...}, ...}
"""

from __future__ import annotations

import json
from pathlib import Path

from .catalog import Catalog
from .models import PipelineError, Question
from .report import Report

Rules = dict[str, dict[str, list[str]]]


def load_rules(path: Path, catalog: Catalog) -> Rules:
    try:
        data = json.loads(Path(path).read_text(encoding="utf-8"))
    except OSError as exc:
        raise PipelineError(f"{path}: cannot read chapter rules ({exc.strerror or exc})") from exc
    except json.JSONDecodeError as exc:
        raise PipelineError(f"{path}: invalid JSON ({exc})") from exc

    errors = []
    if not isinstance(data, dict):
        raise PipelineError(f"{path}: top level must be an object keyed by subject code")
    for subject_code, chapters in data.items():
        if subject_code not in catalog.subject_order:
            errors.append(f"unknown subject '{subject_code}'")
            continue
        if not isinstance(chapters, dict):
            errors.append(f"{subject_code}: must map chapter codes to keyword lists")
            continue
        for chapter_code, keywords in chapters.items():
            if chapter_code not in catalog.chapter_codes(subject_code):
                errors.append(f"{subject_code}: unknown chapter '{chapter_code}'")
            if not isinstance(keywords, list) or not all(isinstance(k, str) and k.strip() for k in keywords):
                errors.append(f"{subject_code}/{chapter_code}: keywords must be a list of non-empty strings")
    if errors:
        raise PipelineError(f"{path}: invalid chapter rules\n" + "\n".join(f"  - {e}" for e in errors))
    return data


def score(text: str, subject_rules: dict[str, list[str]]) -> dict[str, int]:
    """Number of distinct keywords of each chapter that occur in the text."""
    return {chapter: sum(keyword in text for keyword in set(keywords)) for chapter, keywords in subject_rules.items()}


def pick_chapter(text: str, subject_rules: dict[str, list[str]]) -> tuple[str | None, str | None]:
    """Return (chapter_code, None) for a clear winner, else (None, reason)."""
    scores = score(text, subject_rules)
    best = max(scores.values(), default=0)
    if best == 0:
        return None, "chapter_unclassified: no keyword rule matched"
    winners = sorted(chapter for chapter, points in scores.items() if points == best)
    if len(winners) > 1:
        return None, f"chapter_tie: {', '.join(winners)} ({best} keyword hit(s) each)"
    return winners[0], None


def run(questions: list[Question], catalog: Catalog, rules: Rules, report: Report) -> list[Question]:
    given = by_rules = unclassified = 0
    for q in questions:
        if q.chapter_code in catalog.chapter_codes(q.subject_code):
            given += 1
            continue
        if q.chapter_code is not None:
            q.flags.append(f"chapter_unknown: '{q.chapter_code}' is not a chapter of {q.subject_code}")
        text = "\n".join([q.stem, *q.choices])
        q.chapter_code, reason = pick_chapter(text, rules.get(q.subject_code, {}))
        if reason:
            unclassified += 1
            q.flags.append(reason)
        else:
            by_rules += 1
    report.stage("classify", len(questions), len(questions), given=given, by_rules=by_rules, unclassified=unclassified)
    return questions
