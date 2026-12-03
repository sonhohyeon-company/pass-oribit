"""The text parser is tested on SYNTHETIC strings only - it is not validated on real exam PDFs."""

import json
import struct
import sys

import pytest

from passorbit_pipeline import pdf_text
from passorbit_pipeline.cli import main
from passorbit_pipeline.models import PipelineError
from passorbit_pipeline.pdf_text import build_drafts, parse_exam_text, parse_warnings

LABELLED = """\
2026년도 모의 문제지  행정법총론  가책형
응시자 유의사항은 표지를 참고하십시오.

문 1. 행정지도에 관한 설명으로 옳은 것은?
① 첫째 선택지
② 둘째 선택지가 길어서
   다음 줄로 이어진다
③ 셋째 선택지
④ 넷째 선택지
- 1 -
문 2. 다음 <보기>에서 옳은 것만을
모두 고르면?
<보기>
ㄱ. 가나다
ㄴ. 라마바
① ㄱ    ② ㄴ    ③ ㄱ, ㄴ    ④ 없음
"""


def test_labelled_heads_and_circled_choices():
    q1, q2 = parse_exam_text(LABELLED)

    assert (q1.number, q1.stem) == (1, "행정지도에 관한 설명으로 옳은 것은?")
    assert q1.choices == ["첫째 선택지", "둘째 선택지가 길어서 다음 줄로 이어진다", "셋째 선택지", "넷째 선택지"]

    assert q2.number == 2
    # wrapped stem lines are joined; the <보기> block keeps its line breaks
    assert q2.stem == "다음 <보기>에서 옳은 것만을 모두 고르면?\n<보기>\nㄱ. 가나다\nㄴ. 라마바"
    assert q2.choices == ["ㄱ", "ㄴ", "ㄱ, ㄴ", "없음"]  # four choices on one line


def test_text_before_the_first_question_and_page_numbers_are_ignored():
    parsed = parse_exam_text(LABELLED)
    assert len(parsed) == 2
    assert all("유의사항" not in q.stem and "- 1 -" not in " ".join(q.choices) for q in parsed)


def test_bare_number_heads_with_paren_choices():
    text = """\
1. 첫 번째 문항으로 옳은 것은?
1) 가
2) 나
3) 다
4) 라
2. 두 번째 문항으로 옳지 않은 것은?
(1) 마 (2) 바 (3) 사 (4) 아
"""
    q1, q2 = parse_exam_text(text)
    assert (q1.number, q1.stem, q1.choices) == (1, "첫 번째 문항으로 옳은 것은?", ["가", "나", "다", "라"])
    assert (q2.number, q2.stem, q2.choices) == (2, "두 번째 문항으로 옳지 않은 것은?", ["마", "바", "사", "아"])


def test_five_choices_and_head_without_space():
    q = parse_exam_text("문3.줄기는 이것이다\n①가 ②나 ③다 ④라 ⑤마")[0]
    assert (q.number, q.stem, q.choices) == (3, "줄기는 이것이다", ["가", "나", "다", "라", "마"])


def test_circled_digit_variants_are_recognised():
    q = parse_exam_text("문 1. 줄기\n➀ 가\n➁ 나\n➂ 다\n➃ 라")[0]
    assert q.choices == ["가", "나", "다", "라"]


def test_numbered_lines_inside_a_question_do_not_start_a_new_question():
    text = """\
문 5. 다음 설명 중 옳은 것은?
3. 1 운동과 관련된 서술이다.
1.5배 이상인 경우를 말한다.
① 가 ② 나 ③ 다 ④ 라
"""
    parsed = parse_exam_text(text)
    assert [q.number for q in parsed] == [5]
    assert "3. 1 운동" in parsed[0].stem and "1.5배" in parsed[0].stem
    assert parsed[0].choices == ["가", "나", "다", "라"]


def test_out_of_order_markers_are_treated_as_text():
    q = parse_exam_text("문 1. ②번 조문에 관한 설명으로 옳은 것은?\n① 가 ② 나 ③ 다 ④ 라")[0]
    assert q.stem == "②번 조문에 관한 설명으로 옳은 것은?"
    assert q.choices == ["가", "나", "다", "라"]


def test_empty_or_headless_text_gives_no_questions():
    assert parse_exam_text("") == []
    assert parse_exam_text("표지\n유의사항만 있는 쪽") == []
    assert parse_warnings([]) == ["no question heads found ('문 1.' or '1.')"]


def test_warnings_point_at_suspicious_drafts():
    parsed = parse_exam_text("문 1. 줄기\n① 가 ② 나 ③ 다\n문 3. 줄기\n① 가 ② 나 ③ 다 ④ 라")
    assert parse_warnings(parsed) == ["numbering jumps from 1 to 3", "question 1: 3 choice(s) found"]


def test_drafts_are_always_needs_review():
    parsed = parse_exam_text(LABELLED)
    drafts = build_drafts(parsed, "real-2025", "admin-law", 2025, answers={1: 3})

    assert [d["status"] for d in drafts] == ["needs_review", "needs_review"]
    assert [d["answer"] for d in drafts] == [3, None]
    assert drafts[0] == {
        "source_code": "real-2025",
        "subject_code": "admin-law",
        "chapter_code": None,
        "year": 2025,
        "number": 1,
        "stem": "행정지도에 관한 설명으로 옳은 것은?",
        "choices": ["첫째 선택지", "둘째 선택지가 길어서 다음 줄로 이어진다", "셋째 선택지", "넷째 선택지"],
        "answer": 3,
        "explanation": None,
        "explanation_origin": None,
        "explanation_review_status": None,
        "law_basis_date": None,
        "status": "needs_review",
    }


def test_drafts_go_through_the_pipeline_as_needs_review(workspace, capsys):
    """Drafts are valid pipeline input, but never exported without a human decision."""
    drafts = build_drafts(parse_exam_text(LABELLED), "real-2025", "admin-law", 2025, answers={1: 3, 2: 1})
    workspace.write_questions(drafts, "drafts.json")

    assert workspace.validate() == 0
    out = capsys.readouterr().out
    assert "approved=0 needs_review=2" in out
    assert "VALIDATION OK: 0 of 2 question(s) approved" in out


def test_missing_pypdf_gives_a_clear_error(monkeypatch, tmp_path):
    monkeypatch.setitem(sys.modules, "pypdf", None)  # makes `import pypdf` raise ImportError
    with pytest.raises(PipelineError, match="pip install pypdf"):
        pdf_text.extract_pdf_text(tmp_path / "any.pdf")


def make_pdf(lines: list[str]) -> bytes:
    """A minimal one-page PDF with ASCII text lines (enough for pypdf's text extraction)."""
    content = "BT /F1 12 Tf 14 TL 72 720 Td " + " ".join(f"({line}) Tj T*" for line in lines) + " ET"
    objects = [
        "<< /Type /Catalog /Pages 2 0 R >>",
        "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R "
        "/Resources << /Font << /F1 5 0 R >> >> >>",
        f"<< /Length {len(content)} >>\nstream\n{content}\nendstream",
        "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
    ]
    out = "%PDF-1.4\n"
    offsets = []
    for number, body in enumerate(objects, 1):
        offsets.append(len(out))
        out += f"{number} 0 obj\n{body}\nendobj\n"
    xref = len(out)
    out += f"xref\n0 {len(objects) + 1}\n0000000000 65535 f \n"
    out += "".join(f"{offset:010d} 00000 n \n" for offset in offsets)
    out += f"trailer\n<< /Size {len(objects) + 1} /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n"
    return out.encode("ascii")


def test_import_pdf_command_on_a_synthetic_pdf(tmp_path, capsys):
    pytest.importorskip("pypdf")
    pdf = tmp_path / "exam.pdf"
    pdf.write_bytes(
        make_pdf(
            ["Synthetic exam", "1. Which one is right?", "1\\) alpha", "2\\) beta", "3\\) gamma", "4\\) delta",
             "2. Which one is wrong?", "1\\) one 2\\) two 3\\) three 4\\) four"]
        )  # fmt: skip
    )
    answers = tmp_path / "answers.csv"
    answers.write_text(
        "source_code,subject_code,number,answer\nreal-2025,admin-law,1,2\nother,admin-law,2,4\n", encoding="utf-8"
    )
    out = tmp_path / "drafts.json"

    code = main(
        ["import-pdf", str(pdf), "--source-code", "real-2025", "--subject-code", "admin-law", "--year", "2025",
         "--answers", str(answers), "--out", str(out), "--dump-text", str(tmp_path / "raw.txt")]
    )  # fmt: skip

    assert code == 0
    drafts = json.loads(out.read_text(encoding="utf-8"))
    assert [(d["number"], d["stem"], d["choices"]) for d in drafts] == [
        (1, "Which one is right?", ["alpha", "beta", "gamma", "delta"]),
        (2, "Which one is wrong?", ["one", "two", "three", "four"]),
    ]
    assert [d["answer"] for d in drafts] == [2, None]  # the key for another source is not used
    assert {d["status"] for d in drafts} == {"needs_review"}
    assert "Which one is right?" in (tmp_path / "raw.txt").read_text(encoding="utf-8")
    assert "2 draft(s), 1 with an answer, all status=needs_review" in capsys.readouterr().out


def test_import_pdf_reports_unreadable_files(tmp_path, capsys):
    pytest.importorskip("pypdf")
    broken = tmp_path / "broken.pdf"
    broken.write_bytes(b"this is not a pdf")

    code = main(["import-pdf", str(broken), "--source-code", "s", "--subject-code", "admin-law", "--year", "2025",
                 "--out", str(tmp_path / "drafts.json")])  # fmt: skip

    assert code == 1
    assert "cannot extract text" in capsys.readouterr().err
    assert not (tmp_path / "drafts.json").exists()


def test_text_after_the_question_sentence_starts_a_new_line():
    (q,) = parse_exam_text("1. 다음 사례에 대한 설명으로 옳은 것은?\nA행정청은 甲에게 처분을 하였다.\n① 가 ② 나 ③ 다 ④ 라")
    assert q.stem == "다음 사례에 대한 설명으로 옳은 것은?\nA행정청은 甲에게 처분을 하였다."


def _write_hwpx(path, section_xml):
    import zipfile

    with zipfile.ZipFile(path, "w") as archive:
        archive.writestr("mimetype", "application/hwp+zip")
        archive.writestr("Contents/section0.xml", section_xml)


HP = 'xmlns:hp="http://www.hancom.co.kr/hwpml/2011/paragraph"'


def test_hwpx_paragraphs_tabs_and_boxed_text(tmp_path):
    # Shapes taken from a real 2026 exam paper: tabs/full-width spaces separate words, and the
    # <보기> box is a table whose cell paragraphs follow the paragraph holding the table.
    xml = f"""<hs:sec xmlns:hs="http://www.hancom.co.kr/hwpml/2011/section" {HP}>
<hp:p><hp:run><hp:t>1.</hp:t></hp:run><hp:run><hp:t><hp:tab/>옳은 것만을 모두 고르면?</hp:t></hp:run></hp:p>
<hp:p><hp:run><hp:tbl><hp:tr><hp:tc><hp:subList>
  <hp:p><hp:run><hp:t>ㄱ.</hp:t></hp:run><hp:run><hp:t><hp:fwSpace/><hp:fwSpace/></hp:t></hp:run><hp:run><hp:t>가나다</hp:t></hp:run></hp:p>
  <hp:p><hp:run><hp:t>ㄴ.<hp:fwSpace/>라마바</hp:t></hp:run></hp:p>
</hp:subList></hp:tc></hp:tr></hp:tbl></hp:run></hp:p>
<hp:p><hp:run><hp:t><hp:tab/>①<hp:tab/>ㄱ<hp:tab/>②<hp:tab/>ㄴ</hp:t></hp:run></hp:p>
<hp:p><hp:run><hp:t><hp:tab/>③<hp:tab/>ㄱ, ㄴ<hp:tab/>④<hp:tab/>없음</hp:t></hp:run></hp:p>
</hs:sec>"""
    path = tmp_path / "exam.hwpx"
    _write_hwpx(path, xml)

    (q,) = parse_exam_text(pdf_text.extract_hwpx_text(path))
    assert q.number == 1
    assert q.stem == "옳은 것만을 모두 고르면?\nㄱ. 가나다\nㄴ. 라마바"
    assert q.choices == ["ㄱ", "ㄴ", "ㄱ, ㄴ", "없음"]


def test_hwpx_that_is_not_a_zip_is_a_pipeline_error(tmp_path):
    path = tmp_path / "broken.hwpx"
    path.write_text("not a zip")
    with pytest.raises(PipelineError, match="cannot read HWPX"):
        pdf_text.extract_hwpx_text(path)


def _hwp_record(tag, body):
    return struct.pack("<I", tag | len(body) << 20) + body


def _hwp_units(*parts):
    """Text and 8-unit controls as one PARA_TEXT body; a control is (code, 4-char id)."""
    units = []
    for part in parts:
        if isinstance(part, str):
            units += [ord(ch) for ch in part]
        else:
            code, ctrl = part
            units += [code, *struct.unpack("<2H", ctrl[::-1].encode("latin-1")), 0, 0, 0, 0, code]
    return struct.pack(f"<{len(units)}H", *units)


def test_hwp_paragraph_controls_become_marks_or_spaces():
    para, table = pdf_text._HWP_PARA_TEXT, pdf_text._HWP_TABLE
    section = b"".join([
        _hwp_record(para, _hwp_units("1.", (9, "\0\0\0\0"), "그림", (11, "gso "), "과 수식", (11, "eqed"))),
        _hwp_record(para, _hwp_units("표", (11, "tbl "))),
        _hwp_record(table, struct.pack("<IHH", 0, 2, 3)),
        _hwp_record(para, _hwp_units("상자", (11, "tbl "))),
        _hwp_record(table, struct.pack("<IHH", 0, 1, 1)),
    ])  # fmt: skip
    assert pdf_text._hwp_section_lines(section) == [
        f"1. 그림{pdf_text.PICTURE_MARK}과 수식{pdf_text.EQUATION_MARK}",
        f"표{pdf_text.TABLE_MARK}",
        "상자",  # a one-cell table is a box around text, not a table
    ]


def test_hwp_that_is_not_ole_is_a_pipeline_error(tmp_path):
    path = tmp_path / "broken.hwp"
    path.write_bytes(b"not an ole file" * 40)
    with pytest.raises(PipelineError, match="cannot read HWP"):
        pdf_text.extract_hwp_text(path)
