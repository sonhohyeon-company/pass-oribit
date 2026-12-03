"""Stage 7 - export: build the bundle (bundle.json) from approved questions.

The bundle is the single source for both outputs: bundle.json is its JSON
rendering and seed.sql (see seed_sql.py) is generated from the same dict.

Output is byte-for-byte reproducible: stable ordering, no timestamps, and
content_hash = sha256 of the canonical JSON of everything except
content_version / content_hash.
"""

from __future__ import annotations

import hashlib
import json
import os
from pathlib import Path

from . import ids
from .catalog import Catalog
from .models import LAW_SUBJECT_CODES, Question, Source

SCHEMA_VERSION = 1


def canonical_json(obj: object) -> str:
    return json.dumps(obj, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def sha256_hex(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def question_content_hash(stem: str, choices: list[str], answer_idx: int) -> str:
    """Hash of what the learner answers: stem, ordered choices, correct index."""
    return sha256_hex(canonical_json({"stem": stem, "choices": choices, "answer_idx": answer_idx}))


def law_review_status(q: Question) -> str:
    if q.law_review_status:
        return q.law_review_status
    if q.subject_code in LAW_SUBJECT_CODES or q.law_basis_date:
        return "unreviewed"
    return "not_applicable"


def build_bundle(catalog: Catalog, sources: dict[str, Source], questions: list[Question]) -> dict:
    """Build the bundle dict from the given (approved) questions."""
    subject_order = catalog.subject_order
    exam_type_order = {t["code"]: t["sort_order"] for t in catalog.exam_types}
    questions = sorted(questions, key=lambda q: (subject_order[q.subject_code], q.source_code, q.number))
    used_sources = sorted({q.source_code for q in questions})

    bundle = {
        "schema_version": SCHEMA_VERSION,
        "content_version": "",
        "content_hash": "",
        "contains_sample": any(sources[code].is_sample for code in used_sources),
        "exam_types": [
            {"id": ids.exam_type_id(t["code"]), "code": t["code"], "name": t["name"], "sort_order": t["sort_order"]}
            for t in sorted(catalog.exam_types, key=lambda t: (t["sort_order"], t["code"]))
        ],
        "exam_versions": [
            {
                "id": ids.exam_version_id(v["code"]),
                "exam_type_id": ids.exam_type_id(v["exam_type_code"]),
                "code": v["code"],
                "valid_from_year": v["valid_from_year"],
                "valid_to_year": v["valid_to_year"],
                "total_minutes": v["total_minutes"],
                "choices_per_question": v["choices_per_question"],
                "structure": [
                    {
                        "subject_code": item["subject_code"],
                        "subject_name": item["subject_name"],
                        "question_count": item["question_count"],
                        "kind": item["kind"],
                    }
                    for item in v["structure"]
                ],
                "source_url": v["source_url"],
                "source_note": v["source_note"],
                "verified": v["verified"],
            }
            for v in sorted(catalog.exam_versions, key=lambda v: (exam_type_order[v["exam_type_code"]], v["code"]))
        ],
        "exam_sessions": [
            {
                "id": ids.exam_session_id(s["exam_type_code"], s["year"]),
                "exam_type_id": ids.exam_type_id(s["exam_type_code"]),
                "year": s["year"],
                "name": s["name"],
                "written_exam_date": s["written_exam_date"],
                "date_status": s["date_status"],
                "source_url": s["source_url"],
            }
            for s in sorted(catalog.exam_sessions, key=lambda s: (exam_type_order[s["exam_type_code"]], s["year"]))
        ],
        "subjects": [
            {
                "id": ids.subject_id(s["code"]),
                "code": s["code"],
                "name": s["name"],
                "sort_order": s["sort_order"],
                "is_active": s["is_active"],
            }
            for s in sorted(catalog.subjects, key=lambda s: (s["sort_order"], s["code"]))
        ],
        "chapters": [
            {
                "id": ids.chapter_id(c["subject_code"], c["code"]),
                "subject_id": ids.subject_id(c["subject_code"]),
                "code": c["code"],
                "name": c["name"],
                "sort_order": c["sort_order"],
            }
            for c in sorted(
                catalog.chapters, key=lambda c: (subject_order[c["subject_code"]], c["sort_order"], c["code"])
            )
        ],
        "sources": [_source_item(sources[code]) for code in used_sources],
        "questions": [_question_item(q, sources[q.source_code]) for q in questions],
    }
    hashed = {k: v for k, v in bundle.items() if k not in ("content_version", "content_hash")}
    bundle["content_hash"] = sha256_hex(canonical_json(hashed))
    prefix = "sample" if bundle["contains_sample"] else "release"
    bundle["content_version"] = f"{prefix}-{bundle['content_hash'][:12]}"
    return bundle


def _source_item(source: Source) -> dict:
    return {
        "id": ids.source_id(source.code),
        "code": source.code,
        "source_type": source.source_type,
        "title": source.title,
        "organization": source.organization,
        "year": source.year,
        "license": source.license,
        "source_url": source.source_url,
        "is_sample": source.is_sample,
    }


def _question_item(q: Question, source: Source) -> dict:
    explanation = None
    if q.explanation:
        explanation = {
            "id": ids.explanation_id(q.key),
            "body": q.explanation,
            "origin": q.explanation_origin,
            "review_status": q.explanation_review_status,
        }
    return {
        "id": ids.question_id(q.key),
        "source_id": ids.source_id(q.source_code),
        "subject_id": ids.subject_id(q.subject_code),
        "chapter_id": ids.chapter_id(q.subject_code, q.chapter_code) if q.chapter_code else None,
        "year": q.year,
        "number": q.number,
        "stem": q.stem,
        "choices": [
            {"id": ids.choice_id(q.key, idx), "idx": idx, "body": body} for idx, body in enumerate(q.choices, 1)
        ],
        "answer_idx": q.answer,
        "explanation": explanation,
        "is_sample": source.is_sample,
        "law_basis_date": q.law_basis_date,
        "law_review_status": law_review_status(q),
        "content_hash": question_content_hash(q.stem, q.choices, q.answer),
        "version": 1,
    }


def release_problems(bundle: dict) -> list[str]:
    """Reasons why this bundle must not be released (empty list = releasable).

    A release may contain no sample data and no explanation that a human has
    not reviewed.
    """
    source_codes = {s["id"]: s["code"] for s in bundle["sources"]}
    subject_codes = {s["id"]: s["code"] for s in bundle["subjects"]}

    def label(q: dict) -> str:
        return f"{source_codes[q['source_id']]}/{subject_codes[q['subject_id']]}/{q['number']}"

    sample_sources = [s["code"] for s in bundle["sources"] if s["is_sample"] or s["source_type"] == "sample"]
    sample_questions = [label(q) for q in bundle["questions"] if q["is_sample"]]
    unreviewed = [
        label(q)
        for q in bundle["questions"]
        if (e := q["explanation"]) and (e["origin"] == "sample" or e["review_status"] != "reviewed")
    ]
    problems = []
    for title, items in (
        ("sample source(s)", sample_sources),
        ("sample question(s)", sample_questions),
        ("question(s) with an unreviewed explanation", unreviewed),
    ):
        if items:
            shown = ", ".join(items[:5]) + (", ..." if len(items) > 5 else "")
            problems.append(f"release refused: {len(items)} {title}: {shown}")
    return problems


def render_bundle_json(bundle: dict) -> str:
    return json.dumps(bundle, ensure_ascii=False, indent=1) + "\n"


def write_text(path: Path, text: str) -> None:
    """Write UTF-8 with LF newlines, replacing the file in one step."""
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_name(path.name + ".tmp")
    temp.write_text(text, encoding="utf-8", newline="\n")
    os.replace(temp, path)
