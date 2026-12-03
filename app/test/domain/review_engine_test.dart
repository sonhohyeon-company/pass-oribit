import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/domain/models.dart';
import 'package:pass_orbit/domain/srs/fsrs.dart';
import 'package:pass_orbit/domain/srs/rating_policy.dart';
import 'package:pass_orbit/domain/srs/retention_policy.dart';
import 'package:pass_orbit/domain/srs/review_engine.dart';

const _target = 66000; // 110분 / 100문항

ReviewInput _input({
  bool correct = true,
  Confidence confidence = Confidence.sure,
  int elapsedMs = 50000,
  int today = 20000,
  int? daysToExam = 200,
}) => ReviewInput(
  correct: correct,
  confidence: confidence,
  elapsedMs: elapsedMs,
  targetMs: _target,
  today: today,
  daysToExam: daysToExam,
);

void main() {
  group('RatingPolicy', () {
    const policy = RatingPolicy();

    Rating rate(bool correct, Confidence confidence, [int elapsedMs = 50000]) =>
        policy.rate(
          correct: correct,
          confidence: confidence,
          elapsedMs: elapsedMs,
          targetMs: _target,
        );

    test('오답은 확신도와 무관하게 Again', () {
      for (final c in Confidence.values) {
        expect(rate(false, c), Rating.again, reason: c.name);
      }
    });

    test('찍어서 맞힌 문제는 학습한 것으로 치지 않는다', () {
      expect(rate(true, Confidence.guess), Rating.again);
      expect(rate(true, Confidence.noIdea), Rating.again);
    });

    test('헷갈렸지만 맞히면 Hard', () {
      expect(rate(true, Confidence.unsure), Rating.hard);
      expect(rate(true, Confidence.unsure, 5000), Rating.hard);
    });

    test('확실히 알고 맞히면 풀이 시간에 따라 Easy / Good / Hard', () {
      expect(rate(true, Confidence.sure, 30000), Rating.easy);
      expect(rate(true, Confidence.sure, 39600), Rating.easy); // 정확히 60%
      expect(rate(true, Confidence.sure, 39601), Rating.good);
      expect(rate(true, Confidence.sure, 132000), Rating.good); // 정확히 200%
      expect(rate(true, Confidence.sure, 132001), Rating.hard);
    });

    test('시간을 신뢰할 수 없으면 시간 보정을 하지 않는다', () {
      expect(rate(true, Confidence.sure, 0), Rating.good);
      expect(rate(true, Confidence.sure, 11 * 60 * 1000), Rating.good);
    });
  });

  group('RetentionPolicy', () {
    const policy = RetentionPolicy();

    test('시험이 가까울수록 목표 유지율이 높아진다', () {
      expect(policy.desiredRetention(null), 0.90);
      expect(policy.desiredRetention(200), 0.90);
      expect(policy.desiredRetention(61), 0.90);
      expect(policy.desiredRetention(60), 0.92);
      expect(policy.desiredRetention(22), 0.92);
      expect(policy.desiredRetention(21), 0.94);
      expect(policy.desiredRetention(0), 0.94);
    });

    test('시험일이 지났으면 기본값으로 돌아간다', () {
      expect(policy.desiredRetention(-1), 0.90);
    });
  });

  group('AttemptOutcome', () {
    test('확실히 알고 맞힌 경우만 학습 완료로 본다', () {
      expect(
        AttemptOutcome.of(correct: true, confidence: Confidence.sure),
        AttemptOutcome.solid,
      );
      expect(
        AttemptOutcome.of(correct: true, confidence: Confidence.unsure),
        AttemptOutcome.shaky,
      );
      expect(
        AttemptOutcome.of(correct: true, confidence: Confidence.guess),
        AttemptOutcome.luckyGuess,
      );
      expect(
        AttemptOutcome.of(correct: false, confidence: Confidence.sure),
        AttemptOutcome.misconception,
      );
      expect(
        AttemptOutcome.of(correct: false, confidence: Confidence.guess),
        AttemptOutcome.wrong,
      );
      expect(
        AttemptOutcome.values.where((o) => o.countsAsLearned),
        [AttemptOutcome.solid],
      );
    });
  });

  group('ReviewEngine', () {
    const engine = ReviewEngine();

    test('처음 푼 문항: 확실히 맞히면 2일 뒤 복습', () {
      final out = engine.review(null, _input());
      expect(out.rating, Rating.good);
      expect(out.retrievabilityBefore, isNull);
      expect(out.elapsedDays, 0);
      expect(out.scheduledDays, 2);
      expect(out.state.dueDay, 20002);
      expect(out.state.lastReviewDay, 20000);
      expect(out.state.reps, 1);
      expect(out.state.lapses, 0);
      expect(out.state.wrongCount, 0);
      expect(out.state.consecutiveCorrect, 1);
    });

    test('처음 푼 문항: 틀리면 다음 날 복습', () {
      final out = engine.review(null, _input(correct: false));
      expect(out.rating, Rating.again);
      expect(out.scheduledDays, 1);
      expect(out.state.wrongCount, 1);
      expect(out.state.consecutiveCorrect, 0);
      expect(out.state.lapses, 0, reason: '외운 적 없는 문항은 망각으로 세지 않는다');
    });

    test('찍어서 맞히면 정답 수는 늘지만 일정은 오답처럼 잡힌다', () {
      final guess = engine.review(null, _input(confidence: Confidence.guess));
      final wrong = engine.review(null, _input(correct: false));
      expect(guess.rating, Rating.again);
      expect(guess.scheduledDays, wrong.scheduledDays);
      expect(guess.state.stability, wrong.state.stability);
      expect(guess.state.wrongCount, 0);
      expect(guess.state.consecutiveCorrect, 1);
    });

    test('연속으로 맞히면 복습 간격이 점점 벌어진다', () {
      var out = engine.review(null, _input());
      final intervals = <int>[out.scheduledDays];
      for (var i = 0; i < 4; i++) {
        out = engine.review(out.state, _input(today: out.state.dueDay));
        intervals.add(out.scheduledDays);
      }
      for (var i = 1; i < intervals.length; i++) {
        expect(intervals[i], greaterThan(intervals[i - 1]));
      }
      expect(out.state.reps, 5);
      expect(out.state.consecutiveCorrect, 5);
    });

    test('외웠던 문항을 틀리면 망각 횟수가 늘고 간격이 줄어든다', () {
      var out = engine.review(null, _input());
      out = engine.review(out.state, _input(today: out.state.dueDay));
      final before = out.scheduledDays;
      out = engine.review(
        out.state,
        _input(today: out.state.dueDay, correct: false),
      );
      expect(out.state.lapses, 1);
      expect(out.state.wrongCount, 1);
      expect(out.state.consecutiveCorrect, 0);
      expect(out.scheduledDays, lessThan(before));
      expect(out.retrievabilityBefore, closeTo(0.9, 0.02));

      // 연달아 또 틀려도 망각 횟수는 한 번만 센다.
      out = engine.review(
        out.state,
        _input(today: out.state.dueDay, correct: false),
      );
      expect(out.state.lapses, 1);
      expect(out.state.wrongCount, 2);
    });

    test('시험이 임박하면 같은 풀이라도 복습 간격이 짧아진다', () {
      var far = engine.review(null, _input(daysToExam: 200));
      var near = engine.review(null, _input(daysToExam: 10));
      for (var i = 0; i < 3; i++) {
        far = engine.review(
          far.state,
          _input(today: far.state.dueDay, daysToExam: 200),
        );
        near = engine.review(
          near.state,
          _input(today: near.state.dueDay, daysToExam: 10),
        );
      }
      expect(far.desiredRetention, 0.90);
      expect(near.desiredRetention, 0.94);
      expect(near.scheduledDays, lessThan(far.scheduledDays));
    });

    test('같은 날 다시 풀어도 복습일은 내일 이후로 잡힌다', () {
      final first = engine.review(null, _input(correct: false));
      final second = engine.review(first.state, _input());
      expect(second.elapsedDays, 0);
      expect(second.state.dueDay, greaterThan(20000));
      expect(second.state.reps, 2);
    });

    test('기기 시계가 과거로 돌아가도 경과일은 음수가 되지 않는다', () {
      final first = engine.review(null, _input(today: 20010));
      final second = engine.review(first.state, _input(today: 20005));
      expect(second.elapsedDays, 0);
    });

    test('같은 입력이면 결과가 항상 같다 (재현성)', () {
      ReviewOutcome run() {
        ReviewOutcome? out;
        final script = [
          (true, Confidence.sure, 30000, 0),
          (true, Confidence.unsure, 80000, 2),
          (false, Confidence.sure, 40000, 9),
          (true, Confidence.guess, 20000, 1),
          (true, Confidence.sure, 60000, 1),
          (true, Confidence.sure, 20000, 3),
        ];
        var day = 20000;
        for (final (correct, confidence, ms, gap) in script) {
          day += gap;
          out = engine.review(
            out?.state,
            _input(
              correct: correct,
              confidence: confidence,
              elapsedMs: ms,
              today: day,
              daysToExam: 20300 - day,
            ),
          );
        }
        return out!;
      }

      final a = run();
      final b = run();
      expect(a.state.stability, b.state.stability);
      expect(a.state.difficulty, b.state.difficulty);
      expect(a.state.dueDay, b.state.dueDay);
      expect(a.scheduledDays, b.scheduledDays);
      expect(a.state.lapses, 1);
      expect(a.state.wrongCount, 1);
    });

    test('추정 기억 확률은 시간이 지날수록 떨어지고 예정일에 목표 근처가 된다', () {
      final out = engine.review(null, _input());
      final s = out.state;
      expect(engine.retrievability(s, s.lastReviewDay), 1.0);
      expect(engine.retrievability(s, s.dueDay), closeTo(0.9, 0.03));
      expect(
        engine.retrievability(s, s.dueDay + 30),
        lessThan(engine.retrievability(s, s.dueDay)),
      );
    });

    test('간격은 상한을 넘지 않는다', () {
      const fsrs = Fsrs(maximumInterval: 30);
      expect(fsrs.nextInterval(stability: 500, desiredRetention: 0.9), 30);
      expect(fsrs.nextInterval(stability: 0.01, desiredRetention: 0.9), 1);
    });
  });
}
