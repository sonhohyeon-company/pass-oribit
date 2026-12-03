from helpers import make_question

from passorbit_pipeline import dedupe

LONG_STEM = "행정청이 처분을 할 때 당사자에게 그 근거와 이유를 제시하여야 하는 경우에 관한 설명으로 옳은 것은?"
CHOICES = ["신청을 모두 인정하는 경우", "경미한 처분인 경우", "긴급한 처분인 경우", "그 밖의 모든 경우"]


def test_exact_duplicate_is_dropped_and_reported(report):
    first = make_question(number=1, stem=LONG_STEM, choices=CHOICES)
    # same text: different choice order, spacing and letter case do not matter
    copy = make_question(number=2, stem=LONG_STEM.replace(" ", "  "), choices=list(reversed(CHOICES)), answer=3)
    other = make_question(number=3, stem="전혀 다른 문항의 줄기", choices=["가", "나", "다", "라"])

    kept = dedupe.run([first, copy, other], report)

    assert [q.number for q in kept] == [1, 3]
    assert any("dropped exact duplicate real-2025/admin-law/2" in note for note in report.notes)
    stage = report.stages[-1]
    assert (stage.count_in, stage.count_out, stage.details["exact_dropped"]) == (3, 2, 1)
    assert first.flags == []  # same correct answer text -> nothing to review


def test_keeps_first_by_source_year_number_whatever_the_input_order(report):
    late = make_question(source_code="real-2025", year=2025, number=7, stem=LONG_STEM, choices=CHOICES)
    early = make_question(source_code="real-2025", year=2024, number=9, stem=LONG_STEM, choices=CHOICES)
    other_source = make_question(source_code="sample-x", year=2020, number=1, stem=LONG_STEM, choices=CHOICES)

    kept = dedupe.run([other_source, late, early], report)

    assert kept == [early]


def test_exact_duplicate_with_a_different_answer_flags_the_kept_question(report):
    first = make_question(number=1, stem=LONG_STEM, choices=CHOICES, answer=1)
    conflicting = make_question(number=2, stem=LONG_STEM, choices=CHOICES, answer=4)

    kept = dedupe.run([first, conflicting], report)

    assert kept == [first]
    assert first.flags and first.flags[0].startswith("duplicate_answer_conflict")


def test_near_duplicate_is_flagged_not_dropped(report):
    first = make_question(number=1, stem=LONG_STEM, choices=CHOICES)
    near = make_question(number=2, stem=LONG_STEM.replace("옳은 것은?", "옳지 않은 것은?"), choices=CHOICES)

    kept = dedupe.run([first, near], report)

    assert kept == [first, near]
    assert first.flags == []
    assert len(near.flags) == 1
    assert near.flags[0].startswith("near_duplicate: similar to real-2025/admin-law/1")
    assert report.stages[-1].details["near_flagged"] == 1


def test_near_duplicate_threshold_is_configurable(report):
    first = make_question(number=1, stem=LONG_STEM, choices=CHOICES)
    near = make_question(number=2, stem=LONG_STEM.replace("옳은 것은?", "옳지 않은 것은?"), choices=CHOICES)

    dedupe.run([first, near], report, threshold=0.999)

    assert near.flags == []


def test_unrelated_questions_are_not_flagged(report):
    a = make_question(number=1, stem=LONG_STEM, choices=CHOICES)
    b = make_question(number=2, stem="지방자치단체의 종류에 관한 설명으로 옳은 것은?", choices=["가", "나", "다", "라"])

    dedupe.run([a, b], report)

    assert a.flags == [] and b.flags == []


def test_near_duplicates_are_only_compared_within_a_subject(report):
    a = make_question(number=1, subject_code="admin-law", stem=LONG_STEM, choices=CHOICES)
    b = make_question(number=1, subject_code="public-admin", stem=LONG_STEM + " (단, 예외 있음)", choices=CHOICES)

    kept = dedupe.run([a, b], report)

    assert len(kept) == 2
    assert a.flags == [] and b.flags == []
