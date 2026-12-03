"""Stage 6 - review: decide the final status of every question.

Only `approved` questions are exported. The final status is the record's own
status, except:
  * a question that any stage flagged drops to needs_review, and
  * review/decisions.json overrides everything:
      {"<source_code>/<subject_code>/<number>":
          {"status": "approved"|"rejected", "chapter_code": "...", "note": "..."}}
So a flagged question can only become approved through decisions.json.
A structurally invalid question can never be approved; asking for it is a hard error.
"""

from __future__ import annotations

import json
from collections import Counter
from pathlib import Path

from .catalog import Catalog
from .models import PipelineError, Question
from .report import Report

DECISION_STATUSES = ("approved", "rejected")
DECISION_KEYS = {"status", "chapter_code", "note"}


def load_decisions(path: Path) -> dict[str, dict]:
    try:
        data = json.loads(Path(path).read_text(encoding="utf-8"))
    except OSError as exc:
        raise PipelineError(f"{path}: cannot read decisions ({exc.strerror or exc})") from exc
    except json.JSONDecodeError as exc:
        raise PipelineError(f"{path}: invalid JSON ({exc})") from exc
    if not isinstance(data, dict):
        raise PipelineError(f"{path}: must be an object keyed by '<source_code>/<subject_code>/<number>'")
    errors = []
    for key, decision in data.items():
        if not isinstance(decision, dict) or not set(decision) <= DECISION_KEYS:
            errors.append(f"{key}: must be an object with only {', '.join(sorted(DECISION_KEYS))}")
        elif decision.get("status") not in DECISION_STATUSES:
            errors.append(f"{key}: status must be one of {'|'.join(DECISION_STATUSES)}")
        elif not all(isinstance(decision.get(name, ""), str) for name in ("chapter_code", "note")):
            errors.append(f"{key}: chapter_code and note must be strings")
    if errors:
        raise PipelineError(f"{path}: invalid decisions\n" + "\n".join(f"  - {e}" for e in errors))
    return data


def run(questions: list[Question], catalog: Catalog, decisions: dict[str, dict], report: Report) -> list[Question]:
    for q in questions:
        decision = decisions.get(q.key)
        requested = decision["status"] if decision else q.status

        if decision and decision.get("chapter_code"):
            if decision["chapter_code"] in catalog.chapter_codes(q.subject_code):
                q.chapter_code = decision["chapter_code"]
            else:
                report.errors.append(
                    f"decisions: {q.key}: '{decision['chapter_code']}' is not a chapter of {q.subject_code}"
                )

        if q.errors:
            if requested == "approved":
                report.errors.append(f"{q.key} ({q.origin}): marked approved but invalid - " + "; ".join(q.errors))
            q.final_status = "rejected" if requested == "rejected" else "needs_review"
        elif decision:
            q.final_status = decision["status"]
        elif q.status == "approved" and q.flags:
            q.final_status = "needs_review"
        else:
            q.final_status = q.status

        if q.final_status == "needs_review":
            reasons = [f"invalid: {error}" for error in q.errors] + q.flags
            report.needs_review[q.key] = reasons or ["input_status: the input record is marked needs_review"]

    known = {q.key for q in questions}
    for key in sorted(set(decisions) - known):
        report.warnings.append(f"decisions: {key} matches no question")

    counts = Counter(q.final_status for q in questions)
    report.stage(
        "review", len(questions), counts["approved"],
        approved=counts["approved"], needs_review=counts["needs_review"], rejected=counts["rejected"],
        decisions=len(decisions),
    )  # fmt: skip
    return questions
