import json

import pytest
from helpers import RULES_DATA, make_question

from passorbit_pipeline import classify
from passorbit_pipeline.models import PipelineError

ADMIN_LAW_RULES = RULES_DATA["admin-law"]


def test_keyword_hit_picks_the_chapter():
    assert classify.pick_chapter("취소소송의 제소기간에 관한 설명", ADMIN_LAW_RULES) == ("litigation", None)


def test_more_hits_win():
    text = "신뢰보호와 비례의 원칙, 그리고 취소소송"
    assert classify.score(text, ADMIN_LAW_RULES) == {"general": 2, "litigation": 1}
    assert classify.pick_chapter(text, ADMIN_LAW_RULES) == ("general", None)


def test_no_hit_leaves_chapter_empty_with_a_reason():
    chapter, reason = classify.pick_chapter("아무 키워드도 없는 문장", ADMIN_LAW_RULES)
    assert chapter is None
    assert reason.startswith("chapter_unclassified")


def test_tie_leaves_chapter_empty_with_a_reason():
    chapter, reason = classify.pick_chapter("신뢰보호와 취소소송", ADMIN_LAW_RULES)
    assert chapter is None
    assert reason == "chapter_tie: general, litigation (1 keyword hit(s) each)"


def test_run_keeps_a_valid_given_chapter(catalog, report):
    q = make_question(chapter_code="litigation", stem="신뢰보호에 관한 문항")  # rules would say "general"

    classify.run([q], catalog, RULES_DATA, report)

    assert q.chapter_code == "litigation"
    assert q.flags == []
    assert report.stages[-1].details == {"given": 1, "by_rules": 0, "unclassified": 0}


def test_run_classifies_by_rules_when_chapter_is_missing(catalog, report):
    hit = make_question(number=1, chapter_code=None, stem="취소소송의 대상", choices=["가", "나", "다", "라"])
    miss = make_question(number=2, chapter_code=None, stem="키워드 없음", choices=["가", "나", "다", "라"])
    tie = make_question(number=3, chapter_code=None, stem="신뢰보호", choices=["행정심판", "나", "다", "라"])

    classify.run([hit, miss, tie], catalog, RULES_DATA, report)

    assert (hit.chapter_code, hit.flags) == ("litigation", [])
    assert miss.chapter_code is None and miss.flags[0].startswith("chapter_unclassified")
    assert tie.chapter_code is None and tie.flags[0].startswith("chapter_tie")
    assert report.stages[-1].details == {"given": 0, "by_rules": 1, "unclassified": 2}


def test_run_flags_an_unknown_given_chapter_and_falls_back_to_rules(catalog, report):
    q = make_question(chapter_code="no-such-chapter", stem="행정심판의 청구기간")

    classify.run([q], catalog, RULES_DATA, report)

    assert q.chapter_code == "litigation"
    assert q.flags == ["chapter_unknown: 'no-such-chapter' is not a chapter of admin-law"]


def test_subject_without_rules_is_unclassified(catalog, report):
    q = make_question(chapter_code=None)

    classify.run([q], catalog, {}, report)

    assert q.chapter_code is None and q.flags[0].startswith("chapter_unclassified")


def test_load_rules_rejects_unknown_subjects_and_chapters(catalog, tmp_path):
    path = tmp_path / "rules.json"
    path.write_text(json.dumps({"admin-law": {"nope": ["x"]}, "physics": {}}), encoding="utf-8")

    with pytest.raises(PipelineError) as error:
        classify.load_rules(path, catalog)

    assert "unknown chapter 'nope'" in str(error.value)
    assert "unknown subject 'physics'" in str(error.value)


def test_load_rules_reads_a_valid_file(catalog, tmp_path):
    path = tmp_path / "rules.json"
    path.write_text(json.dumps(RULES_DATA, ensure_ascii=False), encoding="utf-8")
    assert classify.load_rules(path, catalog) == RULES_DATA
