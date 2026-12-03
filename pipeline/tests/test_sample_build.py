"""End-to-end build of the sample set in data/sample, plus the check that the shipped outputs are up to date."""

import json
import os
import re
import subprocess
import sys
from collections import Counter

import pytest
from helpers import CATALOG_PATH, PIPELINE_DIR, SAMPLE_DIR

from passorbit_pipeline.cli import main

REPO_DIR = PIPELINE_DIR.parent
COMMITTED_BUNDLE = REPO_DIR / "app" / "assets" / "content" / "bundle.json"
COMMITTED_SEED = REPO_DIR / "supabase" / "seed.sql"
REAL_DIR = PIPELINE_DIR / "data" / "official"


def build_args(out_dir, *extra):
    return [
        "build", "--input", str(SAMPLE_DIR), "--catalog", str(CATALOG_PATH),
        "--out-bundle", str(out_dir / "bundle.json"), "--out-seed", str(out_dir / "seed.sql"), *extra,
    ]  # fmt: skip


@pytest.fixture(scope="module")
def built(tmp_path_factory):
    out_dir = tmp_path_factory.mktemp("sample-build")
    assert main(build_args(out_dir)) == 0
    return out_dir


@pytest.fixture(scope="module")
def bundle(built):
    return json.loads((built / "bundle.json").read_text(encoding="utf-8"))


def test_sample_build_has_40_questions_and_160_choices(bundle):
    questions = bundle["questions"]
    assert len(questions) == 40
    assert sum(len(q["choices"]) for q in questions) == 160
    assert all(q["explanation"] is not None for q in questions)
    assert len({q["id"] for q in questions}) == 40
    assert len({c["id"] for q in questions for c in q["choices"]}) == 160


def test_sample_build_is_flagged_as_sample_everywhere(bundle, built):
    assert bundle["contains_sample"] is True
    assert bundle["content_version"] == "sample-" + bundle["content_hash"][:12]
    assert [(s["code"], s["source_type"], s["is_sample"]) for s in bundle["sources"]] == [
        ("sample-2026", "sample", True)
    ]
    assert "실제 기출 아님" in bundle["sources"][0]["title"]
    for q in bundle["questions"]:
        assert q["is_sample"] is True
        assert q["explanation"]["origin"] == "sample"
        assert q["explanation"]["review_status"] == "unreviewed"
        assert q["year"] == 2026

    seed = (built / "seed.sql").read_text(encoding="utf-8")
    assert "-- CONTAINS SAMPLE DATA" in seed.split("begin;")[0]
    explanation_rows = seed.split("insert into explanations")[1].split("on conflict")[0]
    assert explanation_rows.count("'sample', 'unreviewed', false, 1)") == 40  # none is published


def test_sample_questions_per_subject_and_chapter(bundle):
    subjects = {s["id"]: s["code"] for s in bundle["subjects"]}
    chapters = {c["id"]: c for c in bundle["chapters"]}
    numbers = {"admin-law": [], "public-admin": []}
    per_chapter = Counter()
    for q in bundle["questions"]:
        numbers[subjects[q["subject_id"]]].append(q["number"])
        assert q["chapter_id"] in chapters, "every sample question has a chapter"
        assert chapters[q["chapter_id"]]["subject_id"] == q["subject_id"]
        per_chapter[q["chapter_id"]] += 1
        assert len(q["choices"]) == 4

    assert numbers == {"admin-law": list(range(1, 21)), "public-admin": list(range(1, 21))}
    sample_subjects = {s["id"] for s in bundle["subjects"] if s["code"] in numbers}
    for chapter in bundle["chapters"]:
        # the sample set predates the 7급 subjects and the admin-law "special" (조직·각론) chapter
        if chapter["subject_id"] in sample_subjects and chapter["code"] != "special":
            assert per_chapter[chapter["id"]] >= 2, f"chapter {chapter['code']} needs at least 2 questions"


def test_sample_answers_are_spread_evenly(bundle):
    subjects = {s["id"]: s["code"] for s in bundle["subjects"]}
    for code in ("admin-law", "public-admin"):
        counts = Counter(q["answer_idx"] for q in bundle["questions"] if subjects[q["subject_id"]] == code)
        assert set(counts) == {1, 2, 3, 4}
        assert all(4 <= count <= 6 for count in counts.values()), counts


def test_sample_explanations_and_law_fields(bundle):
    subjects = {s["id"]: s["code"] for s in bundle["subjects"]}
    for q in bundle["questions"]:
        sentences = [s for s in re.split(r"(?<=다\.)\s+", q["explanation"]["body"]) if s]
        assert 2 <= len(sentences) <= 4, (q["number"], len(sentences))
        answer_mark = "①②③④"[q["answer_idx"] - 1]
        assert answer_mark in q["explanation"]["body"], "the explanation names the correct choice"
        assert re.search(r"옳은 것은\?$|옳지 않은 것은\?$", q["stem"])
        if q["law_basis_date"] is not None:
            assert q["law_basis_date"] == "2026-01-01"
            assert q["law_review_status"] == "unreviewed"
        elif subjects[q["subject_id"]] == "public-admin":
            assert q["law_review_status"] == "not_applicable"
        else:
            assert q["law_review_status"] == "unreviewed"


def test_release_build_refuses_the_sample_set(tmp_path, capsys):
    assert main(build_args(tmp_path, "--release")) == 1
    out = capsys.readouterr().out
    assert "release refused: 1 sample source(s): sample-2026" in out
    assert "release refused: 40 sample question(s)" in out
    assert "release refused: 40 question(s) with an unreviewed explanation" in out
    assert list(tmp_path.iterdir()) == []


def test_validate_command_on_the_sample_set(capsys):
    assert main(["validate", "--input", str(SAMPLE_DIR), "--catalog", str(CATALOG_PATH)]) == 0
    out = capsys.readouterr().out
    assert "needs_review reasons: (none)" in out
    assert "VALIDATION OK: 40 of 40 question(s) approved for export" in out


def test_module_entry_point_rebuilds_byte_identically(built, tmp_path):
    """`python -m passorbit_pipeline` from pipeline/, twice, with different hash seeds."""
    outputs = []
    for seed in ("1", "2"):
        out_dir = tmp_path / seed
        result = subprocess.run(
            [sys.executable, "-m", "passorbit_pipeline", *build_args(out_dir)],
            cwd=PIPELINE_DIR,
            env={**os.environ, "PYTHONHASHSEED": seed, "PYTHONDONTWRITEBYTECODE": "1"},
            capture_output=True,
            text=True,
        )
        assert result.returncode == 0, result.stderr
        assert "BUILD OK (SAMPLE data" in result.stdout
        outputs.append(((out_dir / "bundle.json").read_bytes(), (out_dir / "seed.sql").read_bytes()))

    assert outputs[0] == outputs[1]
    assert outputs[0] == ((built / "bundle.json").read_bytes(), (built / "seed.sql").read_bytes())


def test_committed_outputs_match_the_real_exam_input(tmp_path):
    """The app ships the real 2023-2026 exam set; its bundle.json and seed.sql must be rebuilt after any input change."""
    if not COMMITTED_BUNDLE.exists() or not COMMITTED_SEED.exists():
        pytest.skip("outputs not built yet - run the build command from the README")
    args = [
        "build", "--release", "--input", str(REAL_DIR), "--catalog", str(CATALOG_PATH),
        "--out-bundle", str(tmp_path / "bundle.json"), "--out-seed", str(tmp_path / "seed.sql"),
    ]  # fmt: skip
    assert main(args) == 0
    hint = "stale output - rerun the build command from pipeline/README.md"
    assert COMMITTED_BUNDLE.read_bytes() == (tmp_path / "bundle.json").read_bytes(), hint
    assert COMMITTED_SEED.read_bytes() == (tmp_path / "seed.sql").read_bytes(), hint
    bundle = json.loads(COMMITTED_BUNDLE.read_text(encoding="utf-8"))
    assert bundle["contains_sample"] is False
    assert len(bundle["questions"]) == 818
