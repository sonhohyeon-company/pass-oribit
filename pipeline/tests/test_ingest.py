import csv
import json

import pytest
from helpers import REAL_SOURCE, SAMPLE_SOURCE, record

from passorbit_pipeline import ingest
from passorbit_pipeline.models import PipelineError
from passorbit_pipeline.report import Report

CSV_HEADER = list(ingest.QUESTION_FIELDS)


def write_csv(path, rows, header=CSV_HEADER, bom=False):
    with path.open("w", encoding="utf-8-sig" if bom else "utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=header, restval="")
        writer.writeheader()
        writer.writerows(rows)


def csv_row(**overrides):
    row = {
        "source_code": "real-2025", "subject_code": "admin-law", "chapter_code": "general", "year": "2025",
        "number": "1", "stem": "줄기, 쉼표 포함", "choice_1": "가", "choice_2": "나", "choice_3": "다",
        "choice_4": "라", "choice_5": "", "answer": "3", "explanation": "해설", "explanation_origin": "editor",
        "explanation_review_status": "reviewed", "law_basis_date": "2025-01-01", "status": "approved",
    }  # fmt: skip
    row.update(overrides)
    return row


def ingest_dir(workspace, catalog):
    report = Report()
    sources, questions = ingest.run(workspace.input, catalog, report)
    return sources, questions, report


def test_csv_and_json_give_the_same_question(workspace, catalog):
    write_csv(workspace.input / "a.csv", [csv_row()])
    as_json = {**csv_row(number=2), "year": 2025, "answer": 3}
    workspace.write_questions([as_json], "b.json")

    sources, questions, report = ingest_dir(workspace, catalog)

    assert report.errors == []
    assert set(sources) == {"real-2025", "sample-x"}
    from_csv, from_json = questions
    assert (from_csv.origin, from_json.origin) == ("a.csv:2", "b.json[0]")
    assert from_csv.choices == from_json.choices == ["가", "나", "다", "라"]  # empty choice_5 dropped
    assert (from_csv.year, from_csv.number, from_csv.answer) == (2025, 1, 3)
    assert (from_json.year, from_json.number, from_json.answer) == (2025, 2, 3)
    assert from_csv.stem == "줄기, 쉼표 포함"
    assert from_csv.status == "approved" and from_csv.law_basis_date == "2025-01-01"
    stage = report.stages[-1]
    assert (stage.name, stage.count_in, stage.count_out) == ("ingest", 2, 2)


def test_json_accepts_a_choices_array(workspace, catalog):
    workspace.write_questions([record(choices=["O", "X"], answer=1)])
    _, questions, report = ingest_dir(workspace, catalog)
    assert report.errors == [] and questions[0].choices == ["O", "X"]


def test_csv_with_bom_and_missing_optional_columns(workspace, catalog):
    header = ["source_code", "subject_code", "year", "number", "stem", "choice_1", "choice_2", "answer"]
    write_csv(workspace.input / "minimal.csv", [{k: csv_row()[k] for k in header}], header=header, bom=True)

    _, questions, report = ingest_dir(workspace, catalog)

    assert report.errors == []
    q = questions[0]
    assert q.status == "needs_review"  # no status column -> never approved by default
    assert (q.chapter_code, q.explanation, q.law_basis_date) == (None, None, None)


def test_circled_answer_and_unparseable_answer(workspace, catalog):
    workspace.write_questions([record(number=1, answer="③"), record(number=2, answer="B")])
    _, questions, report = ingest_dir(workspace, catalog)
    assert report.errors == []
    assert questions[0].answer == 3
    assert questions[1].answer is None and questions[1].errors == ["answer_unparseable: 'B'"]


@pytest.mark.parametrize(
    ("overrides", "message"),
    [
        ({"source_code": "ghost"}, "unknown source_code 'ghost'"),
        ({"subject_code": "physics"}, "unknown subject_code 'physics'"),
        ({"number": "1번"}, "field 'number' must be a whole number"),
        ({"number": None}, "missing required field(s): number"),
        ({"year": "이천이십오"}, "field 'year' must be a whole number"),
        ({"status": "done"}, "unknown status 'done'"),
        ({"difficulty": "hard"}, "unknown field(s): difficulty"),
        ({"choice_1": "가"}, "either 'choices' or choice_1..choice_5"),
        ({"stem": ["list"]}, "field 'stem' must be text"),
    ],
)
def test_unusable_records_are_hard_errors(workspace, catalog, overrides, message):
    workspace.write_questions([record(**overrides), record(number=2)])

    _, questions, report = ingest_dir(workspace, catalog)

    assert [q.number for q in questions] == [2]  # the good record is still read
    assert len(report.errors) == 1 and message in report.errors[0]
    assert report.errors[0].startswith("questions.json[0]: ")


def test_csv_with_unknown_column_is_rejected(workspace, catalog):
    write_csv(workspace.input / "typo.csv", [], header=[*CSV_HEADER, "explantion"])
    _, questions, report = ingest_dir(workspace, catalog)
    assert questions == []
    assert "unknown column(s) explantion" in report.errors[0]


def test_csv_row_with_too_many_cells_is_rejected(workspace, catalog):
    path = workspace.input / "broken.csv"
    path.write_text("source_code,subject_code,number,stem\nreal-2025,admin-law,1,줄기,쉼표\n", encoding="utf-8")
    _, _, report = ingest_dir(workspace, catalog)
    assert "more cells than header columns" in report.errors[0]


def test_reserved_files_and_subdirectories_are_not_read_as_questions(workspace, catalog):
    workspace.write_questions([record()])
    (workspace.input / "answers.csv").write_text("source_code,subject_code,number,answer\n", encoding="utf-8")
    workspace.write_decisions({})

    _, questions, report = ingest_dir(workspace, catalog)

    assert report.errors == [] and len(questions) == 1
    assert report.stages[-1].details["files"] == 1


@pytest.mark.parametrize(
    "mutate",
    [
        lambda s: s.update(source_type="textbook"),
        lambda s: s.update(is_sample=True),  # official_exam cannot be a sample
        lambda s: s.update(year="2025"),
        lambda s: s.pop("license"),
        lambda s: s.update(extra=1),
        lambda s: s.update(title=" "),
    ],
)
def test_sources_json_is_strict(tmp_path, mutate):
    source = dict(REAL_SOURCE)
    mutate(source)
    path = tmp_path / "sources.json"
    path.write_text(json.dumps([source]), encoding="utf-8")
    with pytest.raises(PipelineError):
        ingest.load_sources(path)


def test_sample_source_must_be_flagged_as_sample(tmp_path):
    path = tmp_path / "sources.json"
    path.write_text(json.dumps([{**SAMPLE_SOURCE, "is_sample": False}]), encoding="utf-8")
    with pytest.raises(PipelineError, match="is_sample must be true exactly when source_type is 'sample'"):
        ingest.load_sources(path)


def test_duplicate_source_codes_are_rejected(tmp_path):
    path = tmp_path / "sources.json"
    path.write_text(json.dumps([REAL_SOURCE, REAL_SOURCE]), encoding="utf-8")
    with pytest.raises(PipelineError, match="duplicate source code"):
        ingest.load_sources(path)


def test_missing_sources_json_is_a_pipeline_error(tmp_path, catalog):
    with pytest.raises(PipelineError, match="sources.json"):
        ingest.run(tmp_path, catalog, Report())


def test_answer_key_loader(tmp_path):
    path = tmp_path / "answers.csv"
    path.write_text(
        "source_code,subject_code,number,answer\nreal-2025,admin-law,1,2\nreal-2025,admin-law,2,④\n", encoding="utf-8"
    )
    assert ingest.load_answer_key(path) == {"real-2025/admin-law/1": 2, "real-2025/admin-law/2": 4}


@pytest.mark.parametrize(
    "content",
    [
        "source_code,subject_code,number\nreal-2025,admin-law,1\n",  # no answer column
        "source_code,subject_code,number,answer\nreal-2025,admin-law,1,x\n",
        "source_code,subject_code,number,answer\nreal-2025,admin-law,1,2\nreal-2025,admin-law,1,3\n",  # conflict
    ],
)
def test_answer_key_loader_rejects_bad_files(tmp_path, content):
    path = tmp_path / "answers.csv"
    path.write_text(content, encoding="utf-8")
    with pytest.raises(PipelineError):
        ingest.load_answer_key(path)
