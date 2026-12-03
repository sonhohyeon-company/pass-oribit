"""Exam import (best effort): PDF or HWPX -> text -> draft question records.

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
import struct
import zipfile
import zlib
import xml.etree.ElementTree as ET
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
        # After the question sentence ("…것은?") comes a box (case, <보기>), which starts on its own line.
        new_line = _STEM_BREAK.match(text) or question.stem.endswith("?")
        question.stem += ("\n" if new_line else " ") + text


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


_HP = "{http://www.hancom.co.kr/hwpml/2011/paragraph}"
# Inline elements that stand for whitespace between words (tab, full-width / non-breaking space, line break).
_HWPX_SPACES = frozenset(_HP + tag for tag in ("tab", "fwSpace", "nbSpace", "lineBreak"))
_HWPX_SECTION = re.compile(r"Contents/section(\d+)\.xml")

# Content that has no text form is replaced by one of these markers, so a question that depends on a
# picture, an equation or a data table can be found and left out instead of silently losing content.
PICTURE_MARK, EQUATION_MARK, TABLE_MARK = "⟦그림⟧", "⟦수식⟧", "⟦표⟧"
_HWPX_DRAWINGS = frozenset(
    _HP + tag
    for tag in ("pic", "ole", "chart", "container", "line", "ellipse", "arc", "polygon", "curve", "connectLine", "textart")
)


def has_object_marker(text: str) -> bool:
    return any(mark in text for mark in (PICTURE_MARK, EQUATION_MARK, TABLE_MARK))


def extract_hwpx_text(path: Path) -> str:
    """One line per paragraph of an HWPX file (the zipped XML format of 한글 2014+). Standard library only.

    Paragraphs inside tables and text boxes (the boxed <보기> or case text) follow the paragraph they sit in.
    Pictures, drawings, equations and tables with more than one cell become markers (see PICTURE_MARK).
    """
    try:
        with zipfile.ZipFile(path) as archive:
            sections = sorted(
                (int(match[1]), name) for name in archive.namelist() if (match := _HWPX_SECTION.fullmatch(name))
            )
            roots = [ET.fromstring(archive.read(name)) for _, name in sections]
    except (OSError, zipfile.BadZipFile, ET.ParseError) as exc:
        raise PipelineError(f"{path}: cannot read HWPX ({type(exc).__name__}: {exc})") from exc
    lines = [
        "".join(_hwpx_run_text(run) for run in paragraph.findall(_HP + "run"))
        for root in roots
        for paragraph in root.iter(_HP + "p")
    ]
    text = "\n".join(lines)
    if not text.strip():
        raise PipelineError(f"{path}: no text found in the HWPX sections")
    return text


def _hwpx_run_text(run: ET.Element) -> str:
    parts: list[str] = []
    for node in run:  # direct children only: text inside tables and boxes comes as separate paragraphs
        if node.tag == _HP + "t":
            parts.append(node.text or "")
            for child in node:
                if child.tag in _HWPX_SPACES:
                    parts.append(" ")
                parts.append(child.tail or "")
        elif node.tag == _HP + "equation":
            parts.append(EQUATION_MARK)
        elif node.tag in _HWPX_DRAWINGS or (node.tag == _HP + "rect" and node.find(_HP + "drawText") is None):
            parts.append(PICTURE_MARK)
        elif node.tag == _HP + "tbl" and int(node.get("rowCnt", 1)) * int(node.get("colCnt", 1)) > 1:
            parts.append(TABLE_MARK)  # a one-cell table is just a box around text (<보기>, a case)
    return "".join(parts)


def extract_hwp_text(path: Path) -> str:
    """One line per paragraph of a binary HWP 5.0 file (한글 2002-2010 format). Standard library only.

    Same output shape as extract_hwpx_text. Distribution-protected (배포용) and password files are refused.
    """
    try:
        streams = _ole_streams(Path(path).read_bytes())
        header = streams["FileHeader"]
        if not header.startswith(b"HWP Document File"):
            raise ValueError("not an HWP 5.0 document")
        flags = struct.unpack_from("<I", header, 36)[0]
        if flags & 0b110:
            raise ValueError("password-protected or distribution (배포용) document")
        sections = sorted(
            (int(name.rsplit("Section", 1)[1]), data)
            for name, data in streams.items()
            if re.fullmatch(r"BodyText/Section\d+", name)
        )
        lines = []
        for _, data in sections:
            lines += _hwp_section_lines(zlib.decompress(data, -15) if flags & 1 else data)
    except (OSError, KeyError, ValueError, IndexError, struct.error, zlib.error) as exc:
        raise PipelineError(f"{path}: cannot read HWP ({type(exc).__name__}: {exc})") from exc
    text = "\n".join(lines)
    if not text.strip():
        raise PipelineError(f"{path}: no text found in the HWP body")
    return text


_HWP_PARA_TEXT, _HWP_CTRL_HEADER, _HWP_TABLE = 0x10 + 51, 0x10 + 55, 0x10 + 61
_HWP_EXTENDED = frozenset({1, 2, 3, 11, 12, 14, 15, 16, 17, 18, 21, 22, 23})  # 8 code units, carries a control id
_HWP_INLINE = frozenset({4, 5, 6, 7, 8, 9, 19, 20})  # 8 code units, 9 = tab


def _hwp_records(data: bytes):
    pos = 0
    while pos + 4 <= len(data):
        head = struct.unpack_from("<I", data, pos)[0]
        tag, size, pos = head & 0x3FF, head >> 20, pos + 4
        if size == 0xFFF:
            size, pos = struct.unpack_from("<I", data, pos)[0], pos + 4
        yield tag, data[pos : pos + size]
        pos += size


def _hwp_section_lines(data: bytes) -> list[str]:
    lines: list[str] = []
    for tag, body in _hwp_records(data):
        if tag == _HWP_PARA_TEXT:
            lines.append(_hwp_para_text(body))
        elif tag == _HWP_TABLE and len(body) >= 8:
            rows, cols = struct.unpack_from("<HH", body, 4)
            if rows * cols > 1 and lines:
                lines[-1] = lines[-1].replace("\ufffctbl ", TABLE_MARK, 1)
    return [line.replace("\ufffctbl ", "") for line in lines]  # one-cell tables (boxes) leave no mark


def _hwp_para_text(body: bytes) -> str:
    units = struct.unpack(f"<{len(body) // 2}H", body[: len(body) // 2 * 2])
    out: list[str] = []
    i = 0
    while i < len(units):
        code = units[i]
        if code in _HWP_EXTENDED:
            ctrl = struct.pack("<2H", *units[i + 1 : i + 3])[::-1].decode("latin-1")
            if ctrl == "eqed":
                out.append(EQUATION_MARK)
            elif ctrl == "gso ":
                out.append(PICTURE_MARK)
            elif ctrl == "tbl ":
                out.append("\ufffctbl ")  # resolved by the TABLE record that follows (one cell or more)
            i += 8
        elif code in _HWP_INLINE:
            out.append(" " if code == 9 else "")
            i += 8
        elif code < 32:
            out.append({10: " ", 24: "-", 30: " ", 31: " "}.get(code, ""))
            i += 1
        else:
            out.append(chr(code))
            i += 1
    return "".join(out)


def _ole_streams(blob: bytes) -> dict[str, bytes]:
    """Every stream of an OLE2 compound file, keyed by its path ("BodyText/Section0")."""
    if blob[:8] != bytes.fromhex("D0CF11E0A1B11AE1"):
        raise ValueError("not an OLE2 compound file")
    sector = 1 << struct.unpack_from("<H", blob, 30)[0]
    mini = 1 << struct.unpack_from("<H", blob, 32)[0]
    (n_fat, first_dir, _, cutoff, first_minifat, n_minifat, first_difat, n_difat) = struct.unpack_from(
        "<8I", blob, 44
    )
    difat = [x for x in struct.unpack_from("<109I", blob, 76)]
    nxt = first_difat
    for _ in range(n_difat):
        entries = struct.unpack_from(f"<{sector // 4}I", blob, (nxt + 1) * sector)
        difat += entries[:-1]
        nxt = entries[-1]
    fat: list[int] = []
    for sid in difat[:n_fat]:
        fat += struct.unpack_from(f"<{sector // 4}I", blob, (sid + 1) * sector)

    def chain(start: int, table: list[int]) -> list[int]:
        out = []
        while start < 0xFFFFFFFA and len(out) <= len(table):
            out.append(start)
            start = table[start]
        return out

    def read(start: int) -> bytes:
        return b"".join(blob[(sid + 1) * sector : (sid + 2) * sector] for sid in chain(start, fat))

    directory = read(first_dir)
    entries = []
    for off in range(0, len(directory) - 127, 128):
        name_len = struct.unpack_from("<H", directory, off + 64)[0]
        name = directory[off : off + max(name_len - 2, 0)].decode("utf-16-le")
        kind = directory[off + 66]
        left, right, child, = struct.unpack_from("<3I", directory, off + 68)
        start, size = struct.unpack_from("<2I", directory, off + 116)
        entries.append((name, kind, left, right, child, start, size))
    minifat: list[int] = []
    if n_minifat:
        raw = read(first_minifat)
        minifat = list(struct.unpack(f"<{len(raw) // 4}I", raw))
    ministream = read(entries[0][5])

    streams: dict[str, bytes] = {}

    def walk(node: int, prefix: str) -> None:  # the children of a storage form a binary tree
        if node >= len(entries):
            return
        name, kind, left, right, child, start, size = entries[node]
        walk(left, prefix)
        walk(right, prefix)
        if kind == 2:
            if size < cutoff:
                data = b"".join(ministream[s * mini : (s + 1) * mini] for s in chain(start, minifat))
            else:
                data = read(start)
            streams[prefix + name] = data[:size]
        elif kind == 1:
            walk(child, prefix + name + "/")

    walk(entries[0][4], "")
    return streams
