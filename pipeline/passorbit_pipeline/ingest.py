"""Stage 1 - ingest: read sources.json and question records (CSV / JSON).

PDF input goes through `import-pdf` first (see pdf_text.py); it writes a
drafts JSON file in the same format that this module reads.

Input directory layout:
  sources.json      required - list of sources
  *.csv, *.json     question records (read in file-name order)
  answers.csv       optional - answer key used by the validate stage
  review/decisions.json  optional - read by the review stage
"""

from __future__ import annotations

import csv
import json
from pathlib import Path

from .catalog import Catalog
from .models import SOURCE_TYPES, STATUSES, PipelineError, Question, Source
from .report import Report

RESERVED_FILES = frozenset({"sources.json", "answers.csv"})
CHOICE_FIELDS = tuple(f"choice_{i}" for i in range(1, 6))
QUESTION_FIELDS = (
    "source_code", "subject_code", "chapter_code", "year", "number", "stem",
    *CHOICE_FIELDS,
    "answer", "explanation", "explanation_origin", "explanation_review_status",
    "law_basis_date", "status",
)  # fmt: skip
OPTIONAL_EXTRA_FIELDS = ("law_review_status",)
REQUIRED_FIELDS = ("source_code", "subject_code", "number", "stem")
ANSWER_KEY_FIELDS = ("source_code", "subject_code", "number", "answer")
SOURCE_FIELDS = ("code", "source_type", "title", "organization", "year", "license", "source_url", "is_sample")
CIRCLED = "①②③④⑤"


def run(input_dir: Path, catalog: Catalog, report: Report) -> tuple[dict[str, Source], list[Question]]:
    input_dir = Path(input_dir)
    if not input_dir.is_dir():
        raise PipelineError(f"{input_dir}: input directory not found")
    sources = load_sources(input_dir / "sources.json")
    files = sorted(
        path
        for path in input_dir.iterdir()
        if path.is_file() and path.suffix.lower() in (".csv", ".json") and path.name not in RESERVED_FILES
    )
    source_codes, subject_codes = set(sources), set(catalog.subject_order)
    questions: list[Question] = []
    record_count = 0
    for path in files:
        try:
            records = read_records(path)
        except PipelineError as exc:
            report.errors.append(str(exc))
            continue
        for origin, raw in records:
            record_count += 1
            try:
                questions.append(to_question(raw, origin, source_codes, subject_codes))
            except ValueError as exc:
                report.errors.append(f"{origin}: {exc}")
    report.stage("ingest", record_count, len(questions), files=len(files), sources=len(sources))
    return sources, questions


def load_sources(path: Path) -> dict[str, Source]:
    data = _read_json(path)
    if not isinstance(data, list) or not data:
        raise PipelineError(f"{path}: must be a non-empty list of sources")
    sources: dict[str, Source] = {}
    errors: list[str] = []
    for i, raw in enumerate(data):
        where = f"{path}[{i}]"
        if not isinstance(raw, dict) or set(raw) != set(SOURCE_FIELDS):
            errors.append(f"{where}: must be an object with exactly the keys {', '.join(SOURCE_FIELDS)}")
            continue
        for name in ("code", "title", "organization", "license"):
            if not isinstance(raw[name], str) or not raw[name].strip():
                errors.append(f"{where}.{name}: must be a non-empty string")
        if raw["source_type"] not in SOURCE_TYPES:
            errors.append(f"{where}.source_type: must be one of {'|'.join(SOURCE_TYPES)}")
        if not isinstance(raw["year"], int) or isinstance(raw["year"], bool):
            errors.append(f"{where}.year: must be an integer")
        if raw["source_url"] is not None and not isinstance(raw["source_url"], str):
            errors.append(f"{where}.source_url: must be a string or null")
        if not isinstance(raw["is_sample"], bool):
            errors.append(f"{where}.is_sample: must be true or false")
        elif raw["is_sample"] != (raw["source_type"] == "sample"):
            errors.append(f"{where}: is_sample must be true exactly when source_type is 'sample'")
        if isinstance(raw["code"], str) and raw["code"] in sources:
            errors.append(f"{where}: duplicate source code '{raw['code']}'")
        if not errors:
            sources[raw["code"]] = Source(**raw)
    if errors:
        raise PipelineError("invalid sources.json\n" + "\n".join(f"  - {e}" for e in errors))
    return sources


def read_records(path: Path) -> list[tuple[str, dict]]:
    """Return (origin, raw record) pairs from one CSV or JSON question file."""
    if path.suffix.lower() == ".json":
        data = _read_json(path)
        if not isinstance(data, list) or not all(isinstance(item, dict) for item in data):
            raise PipelineError(f"{path}: must be a JSON list of question objects")
        return [(f"{path.name}[{i}]", item) for i, item in enumerate(data)]
    known = (*QUESTION_FIELDS, *OPTIONAL_EXTRA_FIELDS)
    return [(f"{path.name}:{line}", row) for line, row in _read_csv(path, known, REQUIRED_FIELDS)]


def to_question(raw: dict, origin: str, source_codes: set[str], subject_codes: set[str]) -> Question:
    """Turn one raw record into a Question. Raises ValueError for unusable records."""
    allowed = {*QUESTION_FIELDS, *OPTIONAL_EXTRA_FIELDS, "choices"}
    unknown = sorted(set(raw) - allowed)
    if unknown:
        raise ValueError(f"unknown field(s): {', '.join(unknown)}")
    missing = [name for name in REQUIRED_FIELDS if _text(raw.get(name), name) == ""]
    if missing:
        raise ValueError(f"missing required field(s): {', '.join(missing)}")

    text = {name: _text(raw.get(name), name) for name in (*QUESTION_FIELDS, *OPTIONAL_EXTRA_FIELDS)}
    if text["source_code"] not in source_codes:
        raise ValueError(f"unknown source_code '{text['source_code']}' (not in sources.json)")
    if text["subject_code"] not in subject_codes:
        raise ValueError(f"unknown subject_code '{text['subject_code']}' (not in the catalog)")
    status = text["status"] or "needs_review"
    if status not in STATUSES:
        raise ValueError(f"unknown status '{status}' (expected {'|'.join(STATUSES)})")

    question = Question(
        source_code=text["source_code"],
        subject_code=text["subject_code"],
        number=_integer(text["number"], "number"),
        year=_integer(text["year"], "year") if text["year"] else None,
        stem=text["stem"],
        choices=_choices(raw, text),
        answer=None,
        chapter_code=text["chapter_code"] or None,
        explanation=text["explanation"] or None,
        explanation_origin=text["explanation_origin"] or None,
        explanation_review_status=text["explanation_review_status"] or None,
        law_basis_date=text["law_basis_date"] or None,
        law_review_status=text["law_review_status"] or None,
        status=status,
        origin=origin,
    )
    answer = text["answer"]
    if answer in tuple(CIRCLED):
        question.answer = CIRCLED.index(answer) + 1
    elif answer:
        try:
            question.answer = _integer(answer, "answer")
        except ValueError:
            question.errors.append(f"answer_unparseable: '{answer}'")
    return question


def load_answer_key(path: Path) -> dict[str, int]:
    """Read an answers CSV (source_code,subject_code,number,answer) -> {question key: answer}."""
    key: dict[str, int] = {}
    for line, row in _read_csv(Path(path), ANSWER_KEY_FIELDS, ANSWER_KEY_FIELDS):
        try:
            cell = {name: (row.get(name) or "").strip() for name in ANSWER_KEY_FIELDS}
            answer = cell["answer"]
            value = CIRCLED.index(answer) + 1 if answer in tuple(CIRCLED) else _integer(answer, "answer")
            question_key = f"{cell['source_code']}/{cell['subject_code']}/{_integer(cell['number'], 'number')}"
        except ValueError as exc:
            raise PipelineError(f"{path}:{line}: {exc}") from exc
        if key.get(question_key, value) != value:
            raise PipelineError(f"{path}:{line}: conflicting answers for {question_key}")
        key[question_key] = value
    return key


def _choices(raw: dict, text: dict[str, str]) -> list[str]:
    if raw.get("choices") is not None:
        if any(text[name] for name in CHOICE_FIELDS):
            raise ValueError("give either 'choices' or choice_1..choice_5, not both")
        if not isinstance(raw["choices"], list):
            raise ValueError("'choices' must be a list of strings")
        return [_text(choice, "choices") for choice in raw["choices"]]
    choices = [text[name] for name in CHOICE_FIELDS]
    while choices and not choices[-1]:  # unused trailing columns (e.g. choice_5 of a 4-choice item)
        choices.pop()
    return choices


def _text(value: object, name: str) -> str:
    if value is None:
        return ""
    if isinstance(value, str):
        return value.strip()
    if isinstance(value, int) and not isinstance(value, bool):
        return str(value)
    raise ValueError(f"field '{name}' must be text or an integer, got {type(value).__name__}")


def _integer(value: str, name: str) -> int:
    value = value.strip()
    if not value.isascii() or not value.isdigit():
        raise ValueError(f"field '{name}' must be a whole number, got '{value}'")
    return int(value)


def _read_json(path: Path) -> object:
    try:
        return json.loads(path.read_text(encoding="utf-8-sig"))
    except OSError as exc:
        raise PipelineError(f"{path}: cannot read ({exc.strerror or exc})") from exc
    except (json.JSONDecodeError, UnicodeDecodeError) as exc:
        raise PipelineError(f"{path}: not valid UTF-8 JSON ({exc})") from exc


def _read_csv(path: Path, known: tuple[str, ...], required: tuple[str, ...]) -> list[tuple[int, dict]]:
    """Read a UTF-8 CSV with a header row. Returns (line number, row) pairs."""
    try:
        with path.open(encoding="utf-8-sig", newline="") as handle:
            reader = csv.DictReader(handle, restkey="__extra__")
            header = [name.strip() for name in reader.fieldnames or []]
            reader.fieldnames = header
            unknown = sorted(set(header) - set(known))
            missing = [name for name in required if name not in header]
            if unknown or missing or len(set(header)) != len(header):
                problem = (
                    f"unknown column(s) {', '.join(unknown)}" if unknown
                    else f"missing column(s) {', '.join(missing)}" if missing
                    else "duplicated column name"
                )  # fmt: skip
                raise PipelineError(f"{path}: {problem}; allowed columns: {', '.join(known)}")
            rows = []
            for row in reader:
                if "__extra__" in row:
                    raise PipelineError(f"{path}:{reader.line_num}: more cells than header columns (unquoted comma?)")
                if any((value or "").strip() for value in row.values()):  # skip blank lines
                    rows.append((reader.line_num, row))
            return rows
    except OSError as exc:
        raise PipelineError(f"{path}: cannot read ({exc.strerror or exc})") from exc
    except (csv.Error, UnicodeDecodeError) as exc:
        raise PipelineError(f"{path}: not a valid UTF-8 CSV ({exc})") from exc
