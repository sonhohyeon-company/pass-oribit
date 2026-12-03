"""Run report: per-stage counts, hard errors, warnings and review reasons."""

from __future__ import annotations

from collections import Counter
from dataclasses import dataclass, field

MAX_DETAIL_LINES = 30


@dataclass
class Stage:
    name: str
    count_in: int
    count_out: int
    details: dict[str, object] = field(default_factory=dict)


@dataclass
class Report:
    stages: list[Stage] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)  # any entry -> non-zero exit, nothing written
    warnings: list[str] = field(default_factory=list)
    notes: list[str] = field(default_factory=list)  # e.g. dropped duplicates
    needs_review: dict[str, list[str]] = field(default_factory=dict)  # question key -> reasons

    def stage(self, name: str, count_in: int, count_out: int, **details: object) -> None:
        self.stages.append(Stage(name, count_in, count_out, details))

    def reason_counts(self) -> Counter[str]:
        """Count needs_review reasons by their code (the text before the first colon)."""
        counts: Counter[str] = Counter()
        for reasons in self.needs_review.values():
            counts.update({reason.split(":", 1)[0] for reason in reasons})
        return counts

    def render(self, verbose: bool = False) -> str:
        lines = []
        for stage in self.stages:
            details = " ".join(f"{name}={value}" for name, value in stage.details.items())
            lines.append(f"[{stage.name:<9}] in={stage.count_in:<5} out={stage.count_out:<5} {details}".rstrip())

        counts = self.reason_counts()
        if counts:
            lines.append("needs_review reasons:")
            lines += [f"  {code}: {count}" for code, count in sorted(counts.items())]
            details = [f"  {key}: {'; '.join(reasons)}" for key, reasons in sorted(self.needs_review.items())]
            lines += _capped(details, verbose)
        else:
            lines.append("needs_review reasons: (none)")

        for title, items in (("notes", self.notes), ("warnings", self.warnings), ("ERRORS", self.errors)):
            if items:
                lines.append(f"{title}:")
                lines += _capped([f"  {item}" for item in items], verbose or title == "ERRORS")
        return "\n".join(lines)


def _capped(lines: list[str], show_all: bool) -> list[str]:
    if show_all or len(lines) <= MAX_DETAIL_LINES:
        return lines
    hidden = len(lines) - MAX_DETAIL_LINES
    return lines[:MAX_DETAIL_LINES] + [f"  ... and {hidden} more (use --verbose to list all)"]
