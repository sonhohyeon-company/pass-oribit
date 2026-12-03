"""Run the stages in order: ingest -> normalize -> dedupe -> validate -> classify -> review."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

from . import classify, dedupe, ingest, normalize, review, validate
from .catalog import Catalog, load_catalog
from .models import Question, Source
from .report import Report


@dataclass
class Result:
    catalog: Catalog
    sources: dict[str, Source]
    questions: list[Question]  # every surviving record, with final_status set
    report: Report

    @property
    def approved(self) -> list[Question]:
        return [q for q in self.questions if q.final_status == "approved"]


def run_stages(
    input_dir: Path,
    catalog_path: Path,
    *,
    rules_path: Path | None = None,
    answers_path: Path | None = None,
    decisions_path: Path | None = None,
    near_threshold: float = dedupe.DEFAULT_THRESHOLD,
) -> Result:
    """Run everything up to and including review. Raises PipelineError on broken config/input files.

    Optional files default to conventional locations and are skipped when absent:
      rules      <catalog dir>/chapter_rules.json
      answers    <input dir>/answers.csv
      decisions  <input dir>/review/decisions.json
    A path given explicitly must exist.
    """
    input_dir, catalog_path = Path(input_dir), Path(catalog_path)
    report = Report()
    catalog = load_catalog(catalog_path)

    rules_path = _optional(rules_path, catalog_path.parent / "chapter_rules.json")
    answers_path = _optional(answers_path, input_dir / "answers.csv")
    decisions_path = _optional(decisions_path, input_dir / "review" / "decisions.json")
    rules = classify.load_rules(rules_path, catalog) if rules_path else {}
    answer_key = ingest.load_answer_key(answers_path) if answers_path else None
    decisions = review.load_decisions(decisions_path) if decisions_path else {}
    if not rules_path:
        report.warnings.append("no chapter_rules.json: questions without a chapter_code cannot be classified")

    sources, questions = ingest.run(input_dir, catalog, report)
    questions = normalize.run(questions, report)
    questions = dedupe.run(questions, report, threshold=near_threshold)
    questions = validate.run(questions, sources, report, answer_key)
    questions = classify.run(questions, catalog, rules, report)
    questions = review.run(questions, catalog, decisions, report)
    return Result(catalog, sources, questions, report)


def _optional(explicit: Path | None, default: Path) -> Path | None:
    if explicit is not None:
        return Path(explicit)  # the loader reports a clear error if it is missing
    return default if default.is_file() else None
