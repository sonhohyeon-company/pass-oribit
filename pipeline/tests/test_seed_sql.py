import re

import pytest
from helpers import SOURCES, make_question, record

from passorbit_pipeline import export
from passorbit_pipeline.seed_sql import render_seed_sql, sql_literal, tables

TABLE_ORDER = [
    "exam_types", "exam_versions", "exam_sessions", "subjects", "chapters", "question_sources", "questions",
    "question_choices", "explanations",
]  # fmt: skip


def unquote(literal: str) -> str:
    """Read a Postgres string literal back the way the server would."""
    if literal.startswith("E'"):
        body = literal[2:-1]
        assert "'" not in body.replace("''", ""), "unescaped quote"
        return body.replace("''", "'").replace("\\\\", "\\")
    assert literal.startswith("'") and literal.endswith("'")
    body = literal[1:-1]
    assert "'" not in body.replace("''", ""), "unescaped quote"
    assert "\\" not in body
    return body.replace("''", "'")


def test_scalars():
    assert sql_literal(None) == "null"
    assert sql_literal(True) == "true"
    assert sql_literal(False) == "false"
    assert sql_literal(20) == "20"
    assert sql_literal("행정법") == "'행정법'"


def test_single_quotes_are_doubled():
    assert sql_literal("'처분 당시'의 법령") == "'''처분 당시''의 법령'"
    assert sql_literal("it's") == "'it''s'"


@pytest.mark.parametrize(
    "text",
    ["plain", "it's", "''", "'; drop table questions; --", "back\\slash", "both \\' and '", "줄\n바꿈", "100% $1 $$", ""],
)
def test_string_literals_round_trip(text):
    assert unquote(sql_literal(text)) == text


def test_backslashes_use_escape_string_syntax():
    assert sql_literal("a\\b") == "E'a\\\\b'"


def test_jsonb_literal():
    assert sql_literal([{"kind": "major", "note": "it's"}]) == """'[{"kind":"major","note":"it''s"}]'::jsonb"""
    assert sql_literal({"이름": "국어"}) == '\'{"이름":"국어"}\'::jsonb'


def test_nul_and_unknown_types_are_rejected():
    with pytest.raises(ValueError):
        sql_literal("a\x00b")
    with pytest.raises(TypeError):
        sql_literal(1.5)


def build(catalog, questions):
    return export.build_bundle(catalog, SOURCES, questions)


def explained(**overrides):
    return make_question(explanation="해설", **overrides)


def test_stem_with_a_single_quote_is_quoted_in_the_seed(catalog):
    stem = "'처분 당시'의 법령에 관한 설명으로 옳은 것은? It's a 'test'"
    q = make_question(stem=stem, explanation="해설: '신청 당시'가 아니다.", explanation_origin="editor",
                      explanation_review_status="reviewed")  # fmt: skip
    sql = render_seed_sql(build(catalog, [q]))

    assert "'''처분 당시''의 법령에 관한 설명으로 옳은 것은? It''s a ''test'''" in sql
    assert "'해설: ''신청 당시''가 아니다.'" in sql
    assert stem not in sql  # the raw, unescaped text never appears


def test_seed_structure(catalog):
    q1 = explained(number=1, explanation_origin="ai_draft", explanation_review_status="unreviewed")
    q2 = explained(number=2, explanation_origin="editor", explanation_review_status="reviewed")
    q3 = make_question(number=3, chapter_code=None)
    sql = render_seed_sql(build(catalog, [q1, q2, q3]))
    lines = sql.split("\n")

    assert lines[0].startswith("-- PASS ORBIT seed data")
    assert "GENERATED" in lines[1] and "DO NOT EDIT" in lines[1]
    assert lines[2] == "-- Contains no sample data."
    assert "begin;" in lines and lines[-2:] == ["commit;", ""]
    assert lines.index("begin;") < lines.index("commit;")

    inserted = re.findall(r"^insert into (\w+) \(", sql, flags=re.MULTILINE)
    assert inserted == TABLE_ORDER  # foreign-key order
    assert sql.count("on conflict (id) do update set ") == len(TABLE_ORDER)
    assert "id = excluded.id" not in sql

    assert (
        "insert into questions (id, source_id, subject_id, chapter_id, year, number, stem, answer_idx, "
        "choice_count, status, is_sample, law_basis_date, law_review_status, content_hash, version) values" in sql
    )
    assert "insert into question_choices (id, question_id, idx, body) values" in sql
    assert (
        "insert into explanations (id, question_id, body, origin, review_status, is_published, version) values" in sql
    )
    assert "'[{\"subject_code\":\"admin-law\"" in sql and "]'::jsonb" in sql


def test_seed_rows(catalog):
    q1 = explained(number=1, explanation_origin="ai_draft", explanation_review_status="unreviewed")
    q2 = explained(number=2, explanation_origin="editor", explanation_review_status="reviewed")
    q3 = make_question(number=3, chapter_code=None, choices=["O", "X"], answer=1)
    bundle = build(catalog, [q1, q2, q3])
    by_table = {name: (columns, rows) for name, columns, rows in tables(bundle)}

    columns, rows = by_table["questions"]
    as_dicts = [dict(zip(columns, row, strict=True)) for row in rows]
    assert [r["status"] for r in as_dicts] == ["approved"] * 3
    assert [r["choice_count"] for r in as_dicts] == [4, 4, 2]
    assert as_dicts[2]["chapter_id"] is None
    assert len(by_table["question_choices"][1]) == 10

    columns, rows = by_table["explanations"]
    published = {row[columns.index("origin")]: row[columns.index("is_published")] for row in rows}
    assert published == {"ai_draft": False, "editor": True}  # unreviewed is never published
    assert len(rows) == 2  # q3 has no explanation


def test_empty_table_becomes_a_comment(catalog):
    data = export.build_bundle(catalog, SOURCES, [make_question()])
    data["exam_sessions"] = []
    sql = render_seed_sql(data)
    assert "-- exam_sessions: no rows" in sql
    assert "insert into exam_sessions" not in sql


def test_sample_seed_says_so_in_the_header(catalog):
    q = make_question(source_code="sample-x")
    sql = render_seed_sql(build(catalog, [q]))
    assert sql.split("\n")[2].startswith("-- CONTAINS SAMPLE DATA")


def test_cli_build_writes_a_seed_with_escaped_quotes(workspace):
    workspace.write_questions([record(stem="'따옴표'가 있는 문항으로 옳은 것은?")])
    assert workspace.build() == 0
    assert "'''따옴표''가 있는 문항으로 옳은 것은?'" in workspace.seed.read_text(encoding="utf-8")
