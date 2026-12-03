"""FSRS 기준 벡터 생성기.

공식 참조 구현 py-fsrs 로 복습 시퀀스를 돌려 그 결과를 JSON 으로 저장한다.
Dart 구현(lib/domain/srs/fsrs.dart)이 이 값과 일치하는지
test/domain/fsrs_reference_test.dart 가 검증한다.

    pip install fsrs==6.3.4
    python tool/gen_fsrs_vectors.py > test/fixtures/fsrs_reference_vectors.json
"""

import json
import random
import sys
from datetime import datetime, timedelta, timezone
from importlib.metadata import version

from fsrs import Card, Rating, Scheduler

START = datetime(2026, 1, 1, 12, 0, tzinfo=timezone.utc)


def run_case(name, retention, steps):
    scheduler = Scheduler(
        desired_retention=retention,
        learning_steps=(),
        relearning_steps=(),
        maximum_interval=365,
        enable_fuzzing=False,
    )
    card = Card()
    now = START
    out = []
    for gap, rating in steps:
        now = now + timedelta(days=gap)
        before = (
            scheduler.get_card_retrievability(card, now)
            if card.stability is not None
            else None
        )
        card, _ = scheduler.review_card(card, Rating(rating), now)
        out.append(
            {
                "gap_days": gap,
                "rating": rating,
                "retrievability_before": before,
                "stability": card.stability,
                "difficulty": card.difficulty,
                "scheduled_days": (card.due - now).days,
            }
        )
    return {"name": name, "desired_retention": retention, "steps": out}


def main():
    cases = [
        run_case("all_good_on_schedule", 0.9, [(0, 3), (2, 3), (11, 3), (46, 3), (160, 3)]),
        run_case("first_again_then_recover", 0.9, [(0, 1), (1, 1), (1, 3), (2, 3), (7, 4)]),
        run_case("lapse_after_long_interval", 0.9, [(0, 3), (2, 3), (11, 3), (60, 1), (1, 3), (4, 3)]),
        run_case("same_day_repeats", 0.9, [(0, 1), (0, 3), (0, 3), (3, 2), (0, 1), (0, 4)]),
        run_case("hard_and_easy_mix", 0.9, [(0, 2), (1, 2), (3, 4), (20, 2), (25, 4)]),
        run_case("final_stretch_retention", 0.94, [(0, 3), (1, 3), (5, 3), (20, 1), (1, 3)]),
        run_case("approaching_retention", 0.92, [(0, 4), (10, 3), (30, 2), (30, 3)]),
        run_case("overdue_reviews", 0.9, [(0, 3), (30, 3), (200, 2), (400, 3)]),
    ]
    rng = random.Random(20261203)
    for i in range(24):
        retention = rng.choice([0.9, 0.92, 0.94])
        steps = [(0, rng.randint(1, 4))]
        for _ in range(rng.randint(4, 14)):
            gap = rng.choice([0, 0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144])
            steps.append((gap, rng.randint(1, 4)))
        cases.append(run_case(f"random_{i:02d}", retention, steps))

    json.dump(
        {"generator": "py-fsrs", "version": version("fsrs"), "cases": cases},
        sys.stdout,
        indent=1,
    )
    sys.stdout.write("\n")


if __name__ == "__main__":
    main()
