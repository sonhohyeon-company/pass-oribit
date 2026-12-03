"""Command line: python -m passorbit_pipeline <build|validate|import-pdf> ..."""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

from . import dedupe, export, ingest, pdf_text, seed_sql
from .models import PipelineError
from .runner import Result, run_stages

DEFAULT_CATALOG = Path("data/reference/exam_catalog.json")


def main(argv: list[str] | None = None) -> int:
    args = _parser().parse_args(argv)
    try:
        return args.handler(args)
    except PipelineError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1


def _parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="passorbit_pipeline", description="PASS ORBIT content pipeline")
    commands = parser.add_subparsers(dest="command", required=True)

    stage_options = argparse.ArgumentParser(add_help=False)
    stage_options.add_argument("--input", type=Path, required=True, help="input directory (sources.json + CSV/JSON)")
    stage_options.add_argument("--catalog", type=Path, default=DEFAULT_CATALOG, help=f"default: {DEFAULT_CATALOG}")
    stage_options.add_argument("--rules", type=Path, help="default: chapter_rules.json next to the catalog")
    stage_options.add_argument("--answers", type=Path, help="answer key CSV; default: <input>/answers.csv if present")
    stage_options.add_argument("--decisions", type=Path, help="default: <input>/review/decisions.json if present")
    stage_options.add_argument(
        "--near-threshold", type=float, default=dedupe.DEFAULT_THRESHOLD,
        help=f"near-duplicate similarity ratio (default {dedupe.DEFAULT_THRESHOLD})",
    )  # fmt: skip
    stage_options.add_argument("--verbose", action="store_true", help="list every needs_review item and note")

    build = commands.add_parser("build", parents=[stage_options], help="run all stages, write bundle.json + seed.sql")
    build.add_argument("--out-bundle", type=Path, required=True)
    build.add_argument("--out-seed", type=Path, required=True)
    build.add_argument(
        "--release", action="store_true", help="refuse to export sample data or unreviewed explanations"
    )
    build.set_defaults(handler=cmd_build)

    validate = commands.add_parser("validate", parents=[stage_options], help="run through review; write nothing")
    validate.set_defaults(handler=cmd_validate)

    import_pdf = commands.add_parser("import-pdf", help="extract draft questions from a PDF, HWP or HWPX file (all needs_review)")
    import_pdf.add_argument("pdf", type=Path)
    import_pdf.add_argument("--source-code", required=True)
    import_pdf.add_argument("--subject-code", required=True)
    import_pdf.add_argument("--year", type=int, required=True)
    import_pdf.add_argument("--answers", type=Path, help="answer key CSV (source_code,subject_code,number,answer)")
    import_pdf.add_argument("--out", type=Path, required=True, help="drafts JSON to write")
    import_pdf.add_argument("--dump-text", type=Path, help="also write the raw extracted text here (for parser tuning)")
    import_pdf.set_defaults(handler=cmd_import_pdf)
    return parser


def _run(args: argparse.Namespace) -> Result:
    return run_stages(
        args.input,
        args.catalog,
        rules_path=args.rules,
        answers_path=args.answers,
        decisions_path=args.decisions,
        near_threshold=args.near_threshold,
    )


def cmd_validate(args: argparse.Namespace) -> int:
    result = _run(args)
    print(result.report.render(verbose=args.verbose))
    if result.report.errors:
        print(f"VALIDATION FAILED: {len(result.report.errors)} error(s)")
        return 1
    print(f"VALIDATION OK: {len(result.approved)} of {len(result.questions)} question(s) approved for export")
    return 0


def cmd_build(args: argparse.Namespace) -> int:
    result = _run(args)
    report = result.report
    bundle = None
    if not report.errors and not result.approved:
        report.errors.append("no approved questions to export")
    if not report.errors:
        bundle = export.build_bundle(result.catalog, result.sources, result.approved)
        questions = bundle["questions"]
        report.stage(
            "export", len(result.approved), len(questions),
            choices=sum(len(q["choices"]) for q in questions),
            explanations=sum(q["explanation"] is not None for q in questions),
            sources=len(bundle["sources"]),
        )  # fmt: skip
        if args.release:
            report.errors += export.release_problems(bundle)
            report.warnings += [
                f"release: exam_version {v['code']} is not verified against an official source"
                for v in bundle["exam_versions"]
                if not v["verified"]
            ]
    print(report.render(verbose=args.verbose))
    if report.errors or bundle is None:
        print(f"BUILD FAILED: {len(report.errors)} error(s); nothing was written")
        return 1

    export.write_text(args.out_bundle, export.render_bundle_json(bundle))
    export.write_text(args.out_seed, seed_sql.render_seed_sql(bundle))
    print(f"content_version: {bundle['content_version']}")
    print(f"wrote {args.out_bundle}")
    print(f"wrote {args.out_seed}")
    kind = "SAMPLE data - not real exam questions, not for release" if bundle["contains_sample"] else "release"
    print(f"BUILD OK ({kind}): {len(bundle['questions'])} question(s)")
    return 0


def cmd_import_pdf(args: argparse.Namespace) -> int:
    with open(args.pdf, "rb") as f:
        magic = f.read(8)  # by content, not extension: published ".hwpx" files are sometimes binary HWP
    if magic == bytes.fromhex("D0CF11E0A1B11AE1"):
        extract = pdf_text.extract_hwp_text
    elif magic.startswith(b"PK"):
        extract = pdf_text.extract_hwpx_text
    else:
        extract = pdf_text.extract_pdf_text
    text = extract(args.pdf)
    if args.dump_text:
        export.write_text(args.dump_text, text)
    parsed = pdf_text.parse_exam_text(text)

    answers: dict[int, int] = {}
    if args.answers:
        prefix = f"{args.source_code}/{args.subject_code}/"
        answers = {
            int(key.removeprefix(prefix)): answer
            for key, answer in ingest.load_answer_key(args.answers).items()
            if key.startswith(prefix)
        }
    drafts = pdf_text.build_drafts(parsed, args.source_code, args.subject_code, args.year, answers)
    export.write_text(args.out, json.dumps(drafts, ensure_ascii=False, indent=1) + "\n")

    for warning in pdf_text.parse_warnings(parsed):
        print(f"warning: {warning}")
    with_answer = sum(draft["answer"] is not None for draft in drafts)
    print(f"wrote {args.out}: {len(drafts)} draft(s), {with_answer} with an answer, all status=needs_review")
    print("The PDF parser is best effort and unverified on real exam PDFs - check every draft by hand.")
    return 0
