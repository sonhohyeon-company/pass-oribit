"""PDF import (best effort): PDF -> text -> draft question records.

`parse_exam_text` is a pure function over plain text and is the only part with
unit tests (on synthetic strings). It has NOT been validated on real exam PDFs:
two-column pages, headers/footers and tables will need tuning. Every draft is
emitted with status "needs_review".

Recognised layout:
  question head   "문 1." / "문1)" (always) or "1." (only when it continues the numbering)
  choice markers  ① ② ③ ④ ⑤, or "1)" / "(1)" at a line start or after a space
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field
from pathlib import Path

from .models import PipelineError
from .normalize import normalize_text

CIRCLED = "①②③④⑤"
_HEAD_LABELLED = re.compile(r"^문\s*(\d{1,3})\s*[.)]\s*(.*)$")
_HEAD_BARE = re.compile(r"^(\d{1,3})\.(?!\d)\s*(.*)$")
_PAGE_NOISE = re.compile(r"^(?:-\s*\d+\s*-|\d+\s*쪽|\d+\s*/\s*\d+)$")
_MARKER = re.compile(r"(?P<circled>[①②③④⑤])|(?:^|(?<=\s))\(?(?P<digit>[1-5])\)")
# Stem lines that open a new visual line (kept as a line break); other wrapped lines are joined.
_STEM_BREAK = re.compile(r"^(?:[<〈＜]\s*보\s*기\s*[>〉＞]|[ㄱ-ㅎ]\s*[.)]|\([가-하]\)|[㉠-㉭○◦※-])")


@dataclass
class ParsedQuestion:
    number: int
    stem: str = ""
    choices: list[str] = field(default_factory=list)


def parse_exam_text(text: str) -> list[ParsedQuestion]:
    """Split exam text into questions. Pure function; text before the first question head is ignored."""
    questions: list[ParsedQuestion] = []
    for line in normalize_text(text, keep_newlines=True).split("\n"):
        if _PAGE_NOISE.match(line):
            continue
        number, line = _question_head(line, questions[-1].number if questions else None)
        if number is not None:
            questions.append(ParsedQuestion(number))
        if questions and line:
            _consume(questions[-1], line)
    return questions


def _question_head(line: str, last_number: int | None) -> tuple[int | None, str]:
    match = _HEAD_LABELLED.match(line)
    if match:
        return int(match[1]), match[2]
    match = _HEAD_BARE.match(line)
    # A bare "12." only starts a question when it continues the numbering,
    # so numbered sentences inside a stem are not mistaken for a new question.
    if match and (last_number is None or int(match[1]) == last_number + 1):
        return int(match[1]), match[2]
    return None, line


def _consume(question: ParsedQuestion, line: str) -> None:
    """Add one line to the question, starting a new choice at each expected marker."""
    position = 0
    for match in _MARKER.finditer(line):
        idx = CIRCLED.index(match["circled"]) + 1 if match["circled"] else int(match["digit"])
        if idx != len(question.choices) + 1:  # markers must come in order: 1, 2, 3, ...
            continue
        _append(question, line[position : match.start()])
        question.choices.append("")
        position = match.end()
    _append(question, line[position:])


def _append(question: ParsedQuestion, text: str) -> None:
    text = text.strip()
    if not text:
        return
    if question.choices:
        question.choices[-1] = f"{question.choices[-1]} {text}".strip()
    elif not question.stem:
        question.stem = text
    else:
        question.stem += ("\n" if _STEM_BREAK.match(text) else " ") + text


def parse_warnings(parsed: list[ParsedQuestion]) -> list[str]:
    warnings = []
    if not parsed:
        return ["no question heads found ('문 1.' or '1.')"]
    for previous, current in zip(parsed, parsed[1:], strict=False):
        if current.number != previous.number + 1:
            warnings.append(f"numbering jumps from {previous.number} to {current.number}")
    for question in parsed:
        if not question.stem:
            warnings.append(f"question {question.number}: empty stem")
        if len(question.choices) not in (4, 5):
            warnings.append(f"question {question.number}: {len(question.choices)} choice(s) found")
    return warnings


def build_drafts(
    parsed: list[ParsedQuestion],
    source_code: str,
    subject_code: str,
    year: int,
    answers: dict[int, int] | None = None,
) -> list[dict]:
    """Draft records in the JSON input format. Always status "needs_review"."""
    answers = answers or {}
    return [
        {
            "source_code": source_code,
            "subject_code": subject_code,
            "chapter_code": None,
            "year": year,
            "number": question.number,
            "stem": question.stem,
            "choices": list(question.choices),
            "answer": answers.get(question.number),
            "explanation": None,
            "explanation_origin": None,
            "explanation_review_status": None,
            "law_basis_date": None,
            "status": "needs_review",
        }
        for question in parsed
    ]


def extract_pdf_text(path: Path) -> str:
    """Extract the text layer of a PDF with pypdf (optional dependency, imported lazily)."""
    try:
        from pypdf import PdfReader
    except ImportError as exc:
        raise PipelineError(
            "import-pdf needs the optional 'pypdf' package: pip install pypdf  (or: pip install -e '.[pdf]')"
        ) from exc
    try:
        reader = PdfReader(str(path))
        text = "\n".join(page.extract_text() or "" for page in reader.pages)
    except Exception as exc:  # pypdf raises many different error types for broken files
        raise PipelineError(f"{path}: cannot extract text ({type(exc).__name__}: {exc})") from exc
    if not text.strip():
        raise PipelineError(f"{path}: no text layer found (scanned PDFs need OCR, which this tool does not do)")
    return text
