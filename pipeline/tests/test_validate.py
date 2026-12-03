import pytest
from helpers import SOURCES, make_question

from passorbit_pipeline import validate
from passorbit_pipeline.validate import check_question

REAL = SOURCES["real-2025"]
SAMPLE = SOURCES["sample-x"]


def codes(errors):
    return [error.split(":", 1)[0] for error in errors]


def test_valid_question_has_no_errors():
    assert check_question(make_question(), REAL) == []


@pytest.mark.parametrize(
    ("overrides", "expected_code"),
    [
        ({"stem": ""}, "stem_empty"),
        ({"choices": ["하나뿐"], "answer": 1}, "choice_count"),
        ({"choices": ["1", "2", "3", "4", "5", "6"], "answer": 1}, "choice_count"),
        ({"choices": ["가", "", "다", "라"]}, "choice_empty"),
        ({"choices": ["가", "나", "가", "라"]}, "choice_duplicate"),
        ({"answer": None}, "answer_missing"),
        ({"answer": 0}, "answer_out_of_range"),
        ({"answer": 5}, "answer_out_of_range"),
        ({"year": None}, "year_missing"),
        ({"year": 20250}, "year_out_of_range"),
        ({"law_basis_date": "2025-13-01"}, "law_basis_date"),
        ({"law_basis_date": "2025.01.01"}, "law_basis_date"),
        ({"law_review_status": "maybe"}, "law_review_status"),
    ],
)
def test_each_structural_failure_is_reported(overrides, expected_code):
    assert expected_code in codes(check_question(make_question(**overrides), REAL))


def test_two_to_five_choices_are_allowed():
    assert check_question(make_question(choices=["O", "X"], answer=2), REAL) == []
    assert check_question(make_question(choices=["1", "2", "3", "4", "5"], answer=5), REAL) == []


def test_explanation_needs_valid_origin_and_review_status():
    q = make_question(explanation="해설", explanation_origin="blog", explanation_review_status=None)
    assert codes(check_question(q, REAL)) == ["explanation_origin", "explanation_review_status"]

    ok = make_question(explanation="해설", explanation_origin="ai_draft", explanation_review_status="unreviewed")
    assert check_question(ok, REAL) == []


def test_sample_explanations_must_stay_marked_as_unreviewed_samples():
    disguised = make_question(
        source_code="sample-x", explanation="해설", explanation_origin="editor", explanation_review_status="reviewed"
    )
    assert codes(check_question(disguised, SAMPLE)) == ["sample_marking"]

    marked = make_question(
        source_code="sample-x", explanation="해설", explanation_origin="sample", explanation_review_status="unreviewed"
    )
    assert check_question(marked, SAMPLE) == []


def test_sample_origin_is_rejected_for_real_sources():
    q = make_question(explanation="해설", explanation_origin="sample", explanation_review_status="unreviewed")
    assert codes(check_question(q, REAL)) == ["sample_marking"]


def test_number_must_be_unique_within_source_and_subject(report):
    a = make_question(number=3, stem="줄기 하나")
    b = make_question(number=3, stem="줄기 둘")
    other_subject = make_question(number=3, subject_code="public-admin", chapter_code="policy")

    validate.run([a, b, other_subject], SOURCES, report)

    assert codes(a.errors) == ["number_duplicate"]
    assert codes(b.errors) == ["number_duplicate"]
    assert other_subject.errors == []
    assert report.stages[-1].details["invalid"] == 2


def test_answer_key_mismatch_flags_needs_review_without_making_it_invalid(report):
    right = make_question(number=1, answer=2)
    wrong = make_question(number=2, answer=2)
    answer_key = {"real-2025/admin-law/1": 2, "real-2025/admin-law/2": 4, "real-2025/admin-law/99": 1}

    validate.run([right, wrong], SOURCES, report, answer_key)

    assert right.flags == [] and right.errors == []
    assert wrong.errors == []
    assert wrong.flags == ["answer_key_mismatch: input says 2, answer key says 4"]
    details = report.stages[-1].details
    assert (details["answer_key_checked"], details["answer_key_mismatch"]) == (2, 1)
    assert report.warnings == ["answer key entry real-2025/admin-law/99 matches no question"]


def test_errors_found_at_ingest_are_kept(report):
    q = make_question(answer=None)
    q.errors.append("answer_unparseable: 'B'")

    validate.run([q], SOURCES, report)

    assert codes(q.errors) == ["answer_unparseable"]  # no extra answer_missing on top
