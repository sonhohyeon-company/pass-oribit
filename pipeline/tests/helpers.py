"""Shared builders for the tests (plain functions; fixtures live in conftest.py)."""

from __future__ import annotations

import copy
import json
from pathlib import Path

from passorbit_pipeline.cli import main
from passorbit_pipeline.models import Question, Source

PIPELINE_DIR = Path(__file__).resolve().parents[1]
SAMPLE_DIR = PIPELINE_DIR / "data" / "sample"
CATALOG_PATH = PIPELINE_DIR / "data" / "reference" / "exam_catalog.json"
RULES_PATH = PIPELINE_DIR / "data" / "reference" / "chapter_rules.json"

CATALOG_DATA = {
    "exam_types": [{"code": "national-9", "name": "국가직 9급", "sort_order": 1}],
    "exam_versions": [
        {
            "code": "national-9-2025",
            "exam_type_code": "national-9",
            "valid_from_year": 2025,
            "valid_to_year": None,
            "total_minutes": 110,
            "choices_per_question": 4,
            "structure": [
                {"subject_code": "admin-law", "subject_name": "행정법총론", "question_count": 20, "kind": "major"},
                {"subject_code": "public-admin", "subject_name": "행정학개론", "question_count": 20, "kind": "major"},
            ],
            "source_url": None,
            "source_note": "테스트",
            "verified": True,
        }
    ],
    "exam_sessions": [
        {
            "exam_type_code": "national-9",
            "year": 2026,
            "name": "2026 국가직 9급",
            "written_exam_date": None,
            "date_status": "unknown",
            "source_url": None,
        }
    ],
    "subjects": [
        {"code": "admin-law", "name": "행정법총론", "sort_order": 1, "is_active": True},
        {"code": "public-admin", "name": "행정학개론", "sort_order": 2, "is_active": True},
    ],
    "chapters": [
        {"subject_code": "admin-law", "code": "general", "name": "행정법 통론", "sort_order": 1},
        {"subject_code": "admin-law", "code": "litigation", "name": "행정쟁송", "sort_order": 2},
        {"subject_code": "public-admin", "code": "policy", "name": "정책론", "sort_order": 1},
    ],
}

RULES_DATA = {
    "admin-law": {"general": ["신뢰보호", "비례의 원칙"], "litigation": ["취소소송", "행정심판"]},
    "public-admin": {"policy": ["정책결정"]},
}

REAL_SOURCE = {
    "code": "real-2025",
    "source_type": "official_exam",
    "title": "테스트용 공식 출처",
    "organization": "테스트 기관",
    "year": 2025,
    "license": "테스트",
    "source_url": "https://example.org/exam",
    "is_sample": False,
}
SAMPLE_SOURCE = {
    "code": "sample-x",
    "source_type": "sample",
    "title": "샘플 (실제 기출 아님)",
    "organization": "PASS ORBIT",
    "year": 2026,
    "license": "자체 제작 테스트 데이터",
    "source_url": None,
    "is_sample": True,
}
SOURCES = {raw["code"]: Source(**raw) for raw in (REAL_SOURCE, SAMPLE_SOURCE)}


def catalog_data() -> dict:
    return copy.deepcopy(CATALOG_DATA)


def make_question(**overrides) -> Question:
    """A valid, approved, non-sample Question object."""
    fields = {
        "source_code": "real-2025",
        "subject_code": "admin-law",
        "number": 1,
        "year": 2025,
        "stem": "신뢰보호의 원칙에 관한 설명으로 옳은 것은?",
        "choices": ["첫째 설명이다.", "둘째 설명이다.", "셋째 설명이다.", "넷째 설명이다."],
        "answer": 2,
        "chapter_code": "general",
        "status": "approved",
        "origin": "test",
    }
    fields.update(overrides)
    return Question(**fields)


def record(**overrides) -> dict:
    """A valid raw input record (JSON input format) with a reviewed, non-sample explanation."""
    fields = {
        "source_code": "real-2025",
        "subject_code": "admin-law",
        "chapter_code": "general",
        "year": 2025,
        "number": 1,
        "stem": "신뢰보호의 원칙에 관한 설명으로 옳은 것은?",
        "choices": ["첫째 설명이다.", "둘째 설명이다.", "셋째 설명이다.", "넷째 설명이다."],
        "answer": 2,
        "explanation": "둘째 설명이 옳다.",
        "explanation_origin": "editor",
        "explanation_review_status": "reviewed",
        "law_basis_date": "2025-01-01",
        "status": "approved",
    }
    fields.update(overrides)
    return fields


def distinct_records(count: int, **overrides) -> list[dict]:
    """`count` valid records whose texts are different enough not to be near duplicates."""
    topics = ["법치행정", "평등원칙", "부관", "행정지도", "정보공개", "대집행", "국가배상", "취소소송", "행정입법", "확약"]
    return [
        record(
            number=n,
            stem=f"{topics[n - 1]}에 관한 {n}번째 문항의 설명으로 옳은 것은?",
            choices=[f"{topics[n - 1]} 관련 {label} 진술 {n}-{i}" for i, label in enumerate("가나다라", 1)],
            **overrides,
        )
        for n in range(1, count + 1)
    ]


class Workspace:
    """A throw-away input dir + catalog + output paths for CLI-level tests."""

    def __init__(self, root: Path) -> None:
        self.root = root
        self.input = root / "input"
        self.input.mkdir()
        self.catalog = root / "reference" / "exam_catalog.json"
        self.catalog.parent.mkdir()
        self.bundle = root / "out" / "bundle.json"
        self.seed = root / "out" / "seed.sql"
        self.write_json(self.catalog, CATALOG_DATA)
        self.write_json(self.catalog.parent / "chapter_rules.json", RULES_DATA)
        self.write_json(self.input / "sources.json", [REAL_SOURCE, SAMPLE_SOURCE])

    @staticmethod
    def write_json(path: Path, data: object) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")

    def write_questions(self, records: list[dict], name: str = "questions.json") -> None:
        self.write_json(self.input / name, records)

    def write_decisions(self, decisions: dict) -> None:
        self.write_json(self.input / "review" / "decisions.json", decisions)

    def build(self, *extra: str) -> int:
        return main(
            ["build", "--input", str(self.input), "--catalog", str(self.catalog),
             "--out-bundle", str(self.bundle), "--out-seed", str(self.seed), *extra]
        )  # fmt: skip

    def validate(self, *extra: str) -> int:
        return main(["validate", "--input", str(self.input), "--catalog", str(self.catalog), *extra])

    def read_bundle(self) -> dict:
        return json.loads(self.bundle.read_text(encoding="utf-8"))
