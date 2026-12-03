import json

import pytest
from helpers import distinct_records, make_question, record

from passorbit_pipeline import review
from passorbit_pipeline.models import PipelineError

KEY = "real-2025/admin-law/1"


def final(question, catalog, report, decisions=None):
    review.run([question], catalog, decisions or {}, report)
    return question.final_status


def test_clean_approved_question_stays_approved(catalog, report):
    assert final(make_question(status="approved"), catalog, report) == "approved"
    assert report.needs_review == {}


def test_input_status_is_respected(catalog, report):
    assert final(make_question(status="rejected"), catalog, report) == "rejected"
    assert final(make_question(status="needs_review"), catalog, report) == "needs_review"
    assert report.needs_review[KEY] == ["input_status: the input record is marked needs_review"]


def test_flagged_question_loses_its_approval(catalog, report):
    q = make_question(status="approved")
    q.flags.append("near_duplicate: similar to real-2025/admin-law/9 (ratio 0.950)")

    assert final(q, catalog, report) == "needs_review"
    assert report.needs_review[KEY] == q.flags
    assert report.reason_counts() == {"near_duplicate": 1}


def test_flagged_question_can_only_be_approved_through_decisions(catalog, report):
    q = make_question(status="approved")
    q.flags.append("chapter_tie: general, litigation (1 keyword hit(s) each)")

    assert final(q, catalog, report, {KEY: {"status": "approved", "note": "직접 확인"}}) == "approved"
    assert report.needs_review == {}


def test_decision_can_reject_an_approved_question(catalog, report):
    assert final(make_question(status="approved"), catalog, report, {KEY: {"status": "rejected"}}) == "rejected"


def test_decision_can_set_the_chapter(catalog, report):
    q = make_question(chapter_code=None)
    q.flags.append("chapter_unclassified: no keyword rule matched")

    final(q, catalog, report, {KEY: {"status": "approved", "chapter_code": "litigation"}})

    assert (q.final_status, q.chapter_code) == ("approved", "litigation")
    assert report.errors == []


def test_decision_with_unknown_chapter_is_a_hard_error(catalog, report):
    final(make_question(), catalog, report, {KEY: {"status": "approved", "chapter_code": "nope"}})
    assert report.errors == ["decisions: real-2025/admin-law/1: 'nope' is not a chapter of admin-law"]


def test_invalid_question_cannot_be_approved_by_input_status(catalog, report):
    q = make_question(status="approved")
    q.errors.append("answer_out_of_range: answer 5 with 4 choices")

    assert final(q, catalog, report) == "needs_review"
    assert len(report.errors) == 1 and "marked approved but invalid" in report.errors[0]
    assert report.needs_review[KEY] == ["invalid: answer_out_of_range: answer 5 with 4 choices"]


def test_invalid_question_cannot_be_approved_by_a_decision(catalog, report):
    q = make_question(status="needs_review")
    q.errors.append("choice_count: 1 choices (allowed 2-5)")

    assert final(q, catalog, report, {KEY: {"status": "approved"}}) == "needs_review"
    assert len(report.errors) == 1


def test_invalid_draft_that_nobody_approved_is_not_a_hard_error(catalog, report):
    draft = make_question(status="needs_review")
    draft.errors.append("answer_missing: no answer")
    rejected = make_question(number=2, status="approved")
    rejected.errors.append("stem_empty: stem is empty")

    review.run([draft, rejected], catalog, {"real-2025/admin-law/2": {"status": "rejected"}}, report)

    assert (draft.final_status, rejected.final_status) == ("needs_review", "rejected")
    assert report.errors == []


def test_decision_for_an_unknown_question_is_a_warning(catalog, report):
    final(make_question(), catalog, report, {"real-2025/admin-law/404": {"status": "approved"}})
    assert report.warnings == ["decisions: real-2025/admin-law/404 matches no question"]


def test_stage_counts(catalog, report):
    questions = [make_question(number=1), make_question(number=2, status="rejected"), make_question(number=3)]
    questions[2].flags.append("near_duplicate: x")

    review.run(questions, catalog, {}, report)

    stage = report.stages[-1]
    assert (stage.count_in, stage.count_out) == (3, 1)
    assert stage.details == {"approved": 1, "needs_review": 1, "rejected": 1, "decisions": 0}


@pytest.mark.parametrize(
    "bad",
    [
        ["not", "an", "object"],
        {KEY: "approved"},
        {KEY: {"status": "maybe"}},
        {KEY: {"chapter_code": "general"}},
        {KEY: {"status": "approved", "reviewer": "me"}},
        {KEY: {"status": "approved", "note": 3}},
    ],
)
def test_load_decisions_rejects_malformed_files(tmp_path, bad):
    path = tmp_path / "decisions.json"
    path.write_text(json.dumps(bad), encoding="utf-8")
    with pytest.raises(PipelineError):
        review.load_decisions(path)


def test_only_approved_questions_are_exported(workspace, capsys):
    """End to end through the CLI: status gate + decisions.json."""
    records = distinct_records(5)
    records[1]["status"] = "needs_review"  # 2: stays out
    records[2]["status"] = "rejected"  # 3: stays out
    records[3]["chapter_code"] = ""  # 4: no rule matches -> flagged -> needs a decision
    records[4]["status"] = "needs_review"  # 5: approved by decision
    workspace.write_questions(records)
    workspace.write_decisions({"real-2025/admin-law/5": {"status": "approved", "note": "검수 완료"}})

    assert workspace.build() == 0

    assert [q["number"] for q in workspace.read_bundle()["questions"]] == [1, 5]
    out = capsys.readouterr().out
    assert "approved=2 needs_review=2 rejected=1" in out
    assert "chapter_unclassified: 1" in out
    assert "input_status: 1" in out

    workspace.write_decisions(
        {
            "real-2025/admin-law/4": {"status": "approved", "chapter_code": "litigation"},
            "real-2025/admin-law/5": {"status": "approved"},
        }
    )
    assert workspace.build() == 0
    bundle = workspace.read_bundle()
    assert [q["number"] for q in bundle["questions"]] == [1, 4, 5]
    litigation_id = next(c["id"] for c in bundle["chapters"] if c["code"] == "litigation")
    assert bundle["questions"][1]["chapter_id"] == litigation_id


def test_approved_but_invalid_input_fails_the_build_and_writes_nothing(workspace, capsys):
    workspace.write_questions([record(answer=9)])

    assert workspace.build() == 1

    assert not workspace.bundle.exists() and not workspace.seed.exists()
    assert "marked approved but invalid" in capsys.readouterr().out
