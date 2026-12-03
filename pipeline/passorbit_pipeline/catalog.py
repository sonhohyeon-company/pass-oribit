"""Strict loader for data/reference/exam_catalog.json (hand-maintained reference data).

The file holds exam types, exam versions, exam sessions, subjects and chapters
WITHOUT ids; the export stage adds them. Unknown keys, missing keys, wrong types
and dangling references are all hard errors, so a typo cannot reach the app.
"""

from __future__ import annotations

import json
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path

from .models import PipelineError, is_iso_date

Check = tuple[Callable[[object], bool], str]  # (predicate, description for messages)


def _is_str(value: object) -> bool:
    return isinstance(value, str) and value != "" and value == value.strip()


def _is_int(value: object) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _optional(check: Check) -> Check:
    return (lambda value: value is None or check[0](value), f"{check[1]} or null")


def _one_of(*allowed: str) -> Check:
    return (lambda value: value in allowed, "one of " + "|".join(allowed))


STR: Check = (_is_str, "non-empty string")
INT: Check = (_is_int, "integer")
POSITIVE: Check = (lambda value: _is_int(value) and value > 0, "positive integer")
BOOL: Check = (lambda value: isinstance(value, bool), "boolean")
DATE: Check = (is_iso_date, "date YYYY-MM-DD")
LIST: Check = (lambda value: isinstance(value, list) and len(value) > 0, "non-empty list")

SPECS: dict[str, dict[str, Check]] = {
    "exam_types": {"code": STR, "name": STR, "sort_order": INT},
    "exam_versions": {
        "code": STR,
        "exam_type_code": STR,
        "valid_from_year": INT,
        "valid_to_year": _optional(INT),
        "total_minutes": POSITIVE,
        "choices_per_question": POSITIVE,
        "structure": LIST,
        "source_url": _optional(STR),
        "source_note": _optional(STR),
        "verified": BOOL,
    },
    "exam_sessions": {
        "exam_type_code": STR,
        "year": INT,
        "name": STR,
        "written_exam_date": _optional(DATE),
        "date_status": _one_of("confirmed", "tentative", "unknown"),
        "source_url": _optional(STR),
    },
    "subjects": {"code": STR, "name": STR, "sort_order": INT, "is_active": BOOL},
    "chapters": {"subject_code": STR, "code": STR, "name": STR, "sort_order": INT},
}
STRUCTURE_SPEC: dict[str, Check] = {
    "subject_code": STR,
    "subject_name": STR,
    "question_count": POSITIVE,
    "kind": _one_of("common", "major"),
}


@dataclass(frozen=True)
class Catalog:
    exam_types: list[dict]
    exam_versions: list[dict]
    exam_sessions: list[dict]
    subjects: list[dict]
    chapters: list[dict]

    @property
    def subject_order(self) -> dict[str, int]:
        return {subject["code"]: subject["sort_order"] for subject in self.subjects}

    def chapter_codes(self, subject_code: str) -> list[str]:
        chapters = [c for c in self.chapters if c["subject_code"] == subject_code]
        return [c["code"] for c in sorted(chapters, key=lambda c: (c["sort_order"], c["code"]))]


def load_catalog(path: Path) -> Catalog:
    try:
        data = json.loads(Path(path).read_text(encoding="utf-8"))
    except OSError as exc:
        raise PipelineError(f"{path}: cannot read catalog ({exc})") from exc
    except json.JSONDecodeError as exc:
        raise PipelineError(f"{path}: invalid JSON ({exc})") from exc
    return parse_catalog(data, str(path))


def parse_catalog(data: object, where: str = "catalog") -> Catalog:
    errors: list[str] = []
    if not isinstance(data, dict):
        raise PipelineError(f"{where}: top level must be an object")
    for name in sorted(set(SPECS) - set(data)):
        errors.append(f"missing top-level key '{name}'")
    for name in sorted(set(data) - set(SPECS)):
        errors.append(f"unknown top-level key '{name}'")

    for name, spec in SPECS.items():
        rows = data.get(name, [])
        if not isinstance(rows, list):
            errors.append(f"{name}: must be a list")
            continue
        for i, row in enumerate(rows):
            _check_object(row, spec, f"{name}[{i}]", errors)
    if not errors:
        _check_references(data, errors)
    if errors:
        raise PipelineError(f"{where}: invalid catalog\n" + "\n".join(f"  - {e}" for e in errors))
    return Catalog(**{name: data[name] for name in SPECS})


def _check_object(obj: object, spec: dict[str, Check], where: str, errors: list[str]) -> None:
    if not isinstance(obj, dict):
        errors.append(f"{where}: must be an object")
        return
    for name in sorted(set(spec) - set(obj)):
        errors.append(f"{where}: missing key '{name}'")
    for name in sorted(set(obj) - set(spec)):
        errors.append(f"{where}: unknown key '{name}'")
    for name, (predicate, description) in spec.items():
        if name in obj and not predicate(obj[name]):
            errors.append(f"{where}.{name}: expected {description}, got {obj[name]!r}")


def _check_references(data: dict, errors: list[str]) -> None:
    exam_types = _unique(data["exam_types"], ("code",), "exam_types", errors)
    subjects = _unique(data["subjects"], ("code",), "subjects", errors)
    _unique(data["exam_versions"], ("code",), "exam_versions", errors)
    _unique(data["exam_sessions"], ("exam_type_code", "year"), "exam_sessions", errors)
    _unique(data["chapters"], ("subject_code", "code"), "chapters", errors)

    for i, version in enumerate(data["exam_versions"]):
        where = f"exam_versions[{i}]"
        if (version["exam_type_code"],) not in exam_types:
            errors.append(f"{where}: unknown exam_type_code '{version['exam_type_code']}'")
        if version["valid_to_year"] is not None and version["valid_to_year"] < version["valid_from_year"]:
            errors.append(f"{where}: valid_to_year is before valid_from_year")
        before = len(errors)
        for j, item in enumerate(version["structure"]):
            _check_object(item, STRUCTURE_SPEC, f"{where}.structure[{j}]", errors)
        if len(errors) == before:
            for j, item in enumerate(version["structure"]):
                if (item["subject_code"],) not in subjects:
                    errors.append(f"{where}.structure[{j}]: unknown subject_code '{item['subject_code']}'")
            _unique(version["structure"], ("subject_code",), f"{where}.structure", errors)

    for i, session in enumerate(data["exam_sessions"]):
        where = f"exam_sessions[{i}]"
        if (session["exam_type_code"],) not in exam_types:
            errors.append(f"{where}: unknown exam_type_code '{session['exam_type_code']}'")
        if session["date_status"] == "confirmed" and session["written_exam_date"] is None:
            errors.append(f"{where}: date_status 'confirmed' needs a written_exam_date")

    for i, chapter in enumerate(data["chapters"]):
        if (chapter["subject_code"],) not in subjects:
            errors.append(f"chapters[{i}]: unknown subject_code '{chapter['subject_code']}'")


def _unique(rows: list[dict], fields: tuple[str, ...], where: str, errors: list[str]) -> set[tuple]:
    seen: set[tuple] = set()
    for row in rows:
        key = tuple(row[f] for f in fields)
        if key in seen:
            errors.append(f"{where}: duplicate {'/'.join(fields)} {'/'.join(map(str, key))}")
        seen.add(key)
    return seen
