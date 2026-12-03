import unicodedata

import pytest
from helpers import make_question

from passorbit_pipeline import normalize
from passorbit_pipeline.normalize import normalize_text, strip_choice_marker


def test_nfc_composes_decomposed_hangul():
    decomposed = unicodedata.normalize("NFD", "행정법총론")
    assert decomposed != "행정법총론"
    assert normalize_text(decomposed) == "행정법총론"


def test_collapses_whitespace_and_strips():
    assert normalize_text("  가  나\t다 라　마  ") == "가 나 다 라 마"


def test_removes_invisible_and_control_characters():
    assert normalize_text("행​정﻿법\x00") == "행정법"


def test_unifies_circled_digit_variants():
    assert normalize_text("➀ ❷ ⓷ ➍") == "① ② ③ ④"


def test_unifies_quotes_but_keeps_law_title_brackets():
    assert normalize_text("“처분”과 ‘재결’") == "\"처분\"과 '재결'"
    assert normalize_text("「행정절차법」 제21조") == "「행정절차법」 제21조"


def test_unifies_middle_dot_variants():
    assert normalize_text("제정ㆍ개정・폐지") == "제정·개정·폐지"


def test_single_line_mode_folds_line_breaks():
    assert normalize_text("첫 줄\n둘째 줄") == "첫 줄 둘째 줄"


def test_stem_mode_keeps_meaningful_line_breaks():
    raw = "다음  <보기>에서 옳은 것은?\r\n\r\n  <보기>  \nㄱ.   가나다\n\n\nㄴ. 라마바 "
    assert normalize_text(raw, keep_newlines=True) == "다음 <보기>에서 옳은 것은?\n<보기>\nㄱ. 가나다\nㄴ. 라마바"


@pytest.mark.parametrize(
    ("text", "idx", "expected"),
    [
        ("① 가나다", 1, "가나다"),
        ("②가나다", 2, "가나다"),
        ("3) 가나다", 3, "가나다"),
        ("(4) 가나다", 4, "가나다"),
        ("2. 가나다", 2, "가나다"),
        ("⑤ 가나다", 5, "가나다"),
        # real content that only looks like a marker is kept
        ("3.5퍼센트", 3, "3.5퍼센트"),
        ("2인 이상", 2, "2인 이상"),
        # a marker that does not match the choice's own position is kept
        ("① 가나다", 2, "① 가나다"),
        ("가나다", 1, "가나다"),
    ],
)
def test_strip_choice_marker(text, idx, expected):
    assert strip_choice_marker(text, idx) == expected


def test_run_normalizes_every_text_field(report):
    q = make_question(
        stem="  다음 중  옳은 것은?\n\n<보기>\nㄱ.  가  ",
        choices=["➀  첫째", "② 둘째 ", "3) 셋째", "(4)  넷째"],
        explanation="  해설  첫 줄\n\n둘째 줄  ",
    )
    normalize.run([q], report)
    assert q.stem == "다음 중 옳은 것은?\n<보기>\nㄱ. 가"
    assert q.choices == ["첫째", "둘째", "셋째", "넷째"]
    assert q.explanation == "해설 첫 줄\n둘째 줄"
    stage = report.stages[-1]
    assert (stage.name, stage.count_in, stage.count_out, stage.details["changed"]) == ("normalize", 1, 1, 1)


def test_run_turns_blank_explanation_into_none(report):
    q = make_question(explanation="   ")
    normalize.run([q], report)
    assert q.explanation is None
