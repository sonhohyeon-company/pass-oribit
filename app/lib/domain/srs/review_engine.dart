import '../models.dart';
import 'fsrs.dart';
import 'rating_policy.dart';
import 'retention_policy.dart';

/// 한 학습 항목(문항 또는 OX 선지)의 복습 상태.
class ReviewState {
  const ReviewState({
    required this.stability,
    required this.difficulty,
    required this.dueDay,
    required this.lastReviewDay,
    required this.reps,
    required this.lapses,
    required this.wrongCount,
    required this.consecutiveCorrect,
    required this.lastRating,
  });

  final double stability;
  final double difficulty;

  /// 다음 복습 예정 학습일(epoch day).
  final int dueDay;

  /// 마지막으로 푼 학습일(epoch day).
  final int lastReviewDay;

  /// 누적 풀이 횟수.
  final int reps;

  /// 한 번 이상 맞힌 뒤 다시 Again 이 된 횟수(망각 횟수).
  final int lapses;

  /// 누적 오답 횟수.
  final int wrongCount;

  /// 연속 정답 횟수(찍어서 맞힌 것도 정답으로 센다. 숙련 판정에는 쓰지 않는다).
  final int consecutiveCorrect;

  final Rating lastRating;

  MemoryState get memory =>
      MemoryState(stability: stability, difficulty: difficulty);
}

/// [ReviewEngine.review] 의 입력.
class ReviewInput {
  const ReviewInput({
    required this.correct,
    required this.confidence,
    required this.elapsedMs,
    required this.targetMs,
    required this.today,
    required this.daysToExam,
  });

  final bool correct;
  final Confidence confidence;

  /// 문제 풀이에 걸린 시간(밀리초).
  final int elapsedMs;

  /// 문항당 목표 시간(밀리초).
  final int targetMs;

  /// 풀이 시점의 학습일(epoch day).
  final int today;

  /// 시험일까지 남은 일수. 미설정이면 null.
  final int? daysToExam;
}

/// [ReviewEngine.review] 의 결과. 복습 로그에 그대로 남겨 재현할 수 있게 한다.
class ReviewOutcome {
  const ReviewOutcome({
    required this.state,
    required this.rating,
    required this.elapsedDays,
    required this.scheduledDays,
    required this.retrievabilityBefore,
    required this.desiredRetention,
  });

  final ReviewState state;
  final Rating rating;
  final int elapsedDays;
  final int scheduledDays;

  /// 풀기 직전의 추정 기억 확률. 처음 푼 항목이면 null.
  final double? retrievabilityBefore;

  final double desiredRetention;
}

/// 풀이 결과 → 다음 복습 일정을 계산하는 순수 함수 묶음.
///
/// 외부 상태(시계, 난수, DB)에 의존하지 않으므로 같은 입력이면 항상 같은 출력이 나온다.
class ReviewEngine {
  const ReviewEngine({
    this.fsrs = const Fsrs(),
    this.ratingPolicy = const RatingPolicy(),
    this.retentionPolicy = const RetentionPolicy(),
  });

  final Fsrs fsrs;
  final RatingPolicy ratingPolicy;
  final RetentionPolicy retentionPolicy;

  ReviewOutcome review(ReviewState? previous, ReviewInput input) {
    final rating = ratingPolicy.rate(
      correct: input.correct,
      confidence: input.confidence,
      elapsedMs: input.elapsedMs,
      targetMs: input.targetMs,
    );
    final desiredRetention = retentionPolicy.desiredRetention(input.daysToExam);

    final int elapsedDays;
    final double? retrievabilityBefore;
    final MemoryState memory;
    if (previous == null) {
      elapsedDays = 0;
      retrievabilityBefore = null;
      memory = fsrs.initial(rating);
    } else {
      elapsedDays = input.today - previous.lastReviewDay < 0
          ? 0
          : input.today - previous.lastReviewDay;
      retrievabilityBefore = fsrs.retrievability(
        elapsedDays: elapsedDays,
        stability: previous.stability,
      );
      memory = fsrs.next(previous.memory, rating, elapsedDays: elapsedDays);
    }

    final scheduledDays = fsrs.nextInterval(
      stability: memory.stability,
      desiredRetention: desiredRetention,
    );

    final hadRecall = previous != null && previous.lastRating != Rating.again;
    return ReviewOutcome(
      rating: rating,
      elapsedDays: elapsedDays,
      scheduledDays: scheduledDays,
      retrievabilityBefore: retrievabilityBefore,
      desiredRetention: desiredRetention,
      state: ReviewState(
        stability: memory.stability,
        difficulty: memory.difficulty,
        dueDay: input.today + scheduledDays,
        lastReviewDay: input.today,
        reps: (previous?.reps ?? 0) + 1,
        lapses:
            (previous?.lapses ?? 0) +
            (rating == Rating.again && hadRecall ? 1 : 0),
        wrongCount: (previous?.wrongCount ?? 0) + (input.correct ? 0 : 1),
        consecutiveCorrect: input.correct
            ? (previous?.consecutiveCorrect ?? 0) + 1
            : 0,
        lastRating: rating,
      ),
    );
  }

  /// [today] 기준 추정 기억 확률.
  double retrievability(ReviewState state, int today) => fsrs.retrievability(
    elapsedDays: today - state.lastReviewDay,
    stability: state.stability,
  );
}
