"""Stage 2 - normalize: make text comparable and clean without changing its meaning.

Rules: Unicode NFC, unified circled digits / quotes / middle dots, collapsed
whitespace, stripped ends, leading choice markers removed from choice text.
Line breaks inside stems and explanations are kept (e.g. <보기> blocks).
"""

from __future__ import annotations

import re
import unicodedata

from .models import Question
from .report import Report

CIRCLED = "①②③④⑤⑥⑦⑧⑨⑩"

_CHAR_MAP: dict[int, str] = {}
for _first in (0x24F5, 0x2776, 0x2780, 0x278A):  # ⓵.. ❶.. ➀.. ➊.. -> ①..⑩
    for _offset, _digit in enumerate(CIRCLED):
        _CHAR_MAP[_first + _offset] = _digit
_CHAR_MAP.update({ord(ch): '"' for ch in "“”„‟＂〝〞"})
_CHAR_MAP.update({ord(ch): "'" for ch in "‘’‚‛＇"})
_CHAR_MAP.update({ord(ch): "·" for ch in "ㆍ‧・･∙"})  # middle-dot look-alikes -> U+00B7
_CHAR_MAP.update({0xFF62: "「", 0xFF63: "」", 0xFF0D: "-"})  # half-width corner brackets, full-width hyphen

_INVISIBLE = re.compile("[​‌‍⁠﻿­]")
_CONTROL = re.compile("[\x00-\x08\x0e-\x1f\x7f]")


def normalize_text(text: str, *, keep_newlines: bool = False) -> str:
    text = unicodedata.normalize("NFC", text).translate(_CHAR_MAP)
    text = _CONTROL.sub("", _INVISIBLE.sub("", text))
    if not keep_newlines:
        return " ".join(text.split())
    lines = (" ".join(line.split()) for line in text.splitlines())
    return "\n".join(line for line in lines if line)


def strip_choice_marker(text: str, idx: int) -> str:
    """Drop a leading marker (①, 1), (1), 1.) when it matches the choice's own position.

    Matching on position keeps real content such as "3.5%" or "2인 이상" intact.
    """
    if not 1 <= idx <= len(CIRCLED):
        return text
    marker = rf"^(?:{CIRCLED[idx - 1]}|\({idx}\)|{idx}\)|{idx}\.(?!\d))\s*"
    return re.sub(marker, "", text, count=1)


def run(questions: list[Question], report: Report) -> list[Question]:
    changed = 0
    for q in questions:
        before = (q.stem, list(q.choices), q.explanation)
        q.stem = normalize_text(q.stem, keep_newlines=True)
        q.choices = [strip_choice_marker(normalize_text(choice), idx) for idx, choice in enumerate(q.choices, 1)]
        if q.explanation is not None:
            q.explanation = normalize_text(q.explanation, keep_newlines=True) or None
        changed += before != (q.stem, q.choices, q.explanation)
    report.stage("normalize", len(questions), len(questions), changed=changed)
    return questions
