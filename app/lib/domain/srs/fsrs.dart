import 'dart:math' as math;

import '../models.dart';

/// FSRS-6 기억 모델의 순수 Dart 구현.
///
/// 공식 참조 구현인 py-fsrs 6.3.4 (open-spaced-repetition) 의 수식을 그대로 옮겼고,
/// `test/domain/fsrs_reference_test.dart` 에서 py-fsrs 가 생성한 기준 벡터와 교차 검증한다.
///
/// 플래시카드 앱과 달리 분 단위 학습 단계(learning steps)는 쓰지 않는다.
/// 모든 간격은 "학습일(study day)" 단위의 정수이며, 무작위 퍼징(fuzz)이 없어
/// 같은 입력이면 항상 같은 결과가 나온다.
class Fsrs {
  /// [parameters] 는 FSRS-6 형식의 가중치 21개여야 한다.
  const Fsrs({this.parameters = defaultParameters, this.maximumInterval = 365});

  /// FSRS-6 기본 파라미터 (py-fsrs 6.3.4 `DEFAULT_PARAMETERS`).
  static const List<double> defaultParameters = [
    0.212, 1.2931, 2.3065, 8.2956, 6.4133, 0.8334, 3.0194, 0.001, 1.8722, //
    0.1666, 0.796, 1.4835, 0.0614, 0.2629, 1.6483, 0.6014, 1.8729, 0.5425, //
    0.0912, 0.0658, 0.1542,
  ];

  static const double stabilityMin = 0.001;
  static const double minDifficulty = 1.0;
  static const double maxDifficulty = 10.0;

  final List<double> parameters;

  /// 복습 간격 상한(일).
  final int maximumInterval;

  double get _decay => -parameters[20];
  double get _factor => math.pow(0.9, 1 / _decay).toDouble() - 1;

  /// 마지막 복습 후 [elapsedDays] 일이 지났을 때 기억하고 있을 확률(추정).
  double retrievability({required int elapsedDays, required double stability}) {
    final days = math.max(0, elapsedDays);
    return math.pow(1 + _factor * days / stability, _decay).toDouble();
  }

  /// 처음 푼 문항의 초기 상태.
  MemoryState initial(Rating rating) => MemoryState(
    stability: _initialStability(rating),
    difficulty: _initialDifficulty(rating, clamp: true),
  );

  /// 기존 상태 [state] 에서 [elapsedDays] 일 뒤 [rating] 으로 복습했을 때의 다음 상태.
  MemoryState next(
    MemoryState state,
    Rating rating, {
    required int elapsedDays,
  }) {
    final double stability;
    if (elapsedDays < 1) {
      stability = _shortTermStability(state.stability, rating);
    } else {
      stability = _nextStability(
        difficulty: state.difficulty,
        stability: state.stability,
        retrievability: retrievability(
          elapsedDays: elapsedDays,
          stability: state.stability,
        ),
        rating: rating,
      );
    }
    return MemoryState(
      stability: stability,
      difficulty: _nextDifficulty(state.difficulty, rating),
    );
  }

  /// 기억 확률이 [desiredRetention] 까지 떨어지는 데 걸리는 일수(최소 1일).
  int nextInterval({
    required double stability,
    required double desiredRetention,
  }) {
    assert(desiredRetention > 0 && desiredRetention < 1);
    final raw =
        (stability / _factor) * (math.pow(desiredRetention, 1 / _decay) - 1);
    return _roundHalfEven(raw).clamp(1, maximumInterval);
  }

  double _clampStability(double s) => math.max(s, stabilityMin);

  double _clampDifficulty(double d) =>
      math.min(math.max(d, minDifficulty), maxDifficulty);

  double _initialStability(Rating rating) =>
      _clampStability(parameters[rating.code - 1]);

  double _initialDifficulty(Rating rating, {required bool clamp}) {
    final d = parameters[4] - math.exp(parameters[5] * (rating.code - 1)) + 1;
    return clamp ? _clampDifficulty(d) : d;
  }

  double _shortTermStability(double stability, Rating rating) {
    var increase =
        math.exp(parameters[17] * (rating.code - 3 + parameters[18])) *
        math.pow(stability, -parameters[19]);
    if (rating != Rating.again) {
      increase = math.max(increase, 1.0);
    }
    return _clampStability(stability * increase);
  }

  double _nextDifficulty(double difficulty, Rating rating) {
    final easyTarget = _initialDifficulty(Rating.easy, clamp: false);
    final delta = -(parameters[6] * (rating.code - 3));
    final damped = difficulty + (10.0 - difficulty) * delta / 9.0;
    final reverted = parameters[7] * easyTarget + (1 - parameters[7]) * damped;
    return _clampDifficulty(reverted);
  }

  double _nextStability({
    required double difficulty,
    required double stability,
    required double retrievability,
    required Rating rating,
  }) {
    final next = rating == Rating.again
        ? _forgetStability(difficulty, stability, retrievability)
        : _recallStability(difficulty, stability, retrievability, rating);
    return _clampStability(next);
  }

  double _forgetStability(double difficulty, double stability, double r) {
    final longTerm =
        parameters[11] *
        math.pow(difficulty, -parameters[12]) *
        (math.pow(stability + 1, parameters[13]) - 1) *
        math.exp((1 - r) * parameters[14]);
    final shortTerm = stability / math.exp(parameters[17] * parameters[18]);
    return math.min(longTerm, shortTerm);
  }

  double _recallStability(
    double difficulty,
    double stability,
    double r,
    Rating rating,
  ) {
    final hardPenalty = rating == Rating.hard ? parameters[15] : 1.0;
    final easyBonus = rating == Rating.easy ? parameters[16] : 1.0;
    return stability *
        (1 +
            math.exp(parameters[8]) *
                (11 - difficulty) *
                math.pow(stability, -parameters[9]) *
                (math.exp((1 - r) * parameters[10]) - 1) *
                hardPenalty *
                easyBonus);
  }

  /// Python `round()` 과 같은 은행가 반올림(절반은 짝수 쪽으로).
  static int _roundHalfEven(double value) {
    final floor = value.floorToDouble();
    final diff = value - floor;
    if (diff > 0.5) return floor.toInt() + 1;
    if (diff < 0.5) return floor.toInt();
    return floor.toInt().isEven ? floor.toInt() : floor.toInt() + 1;
  }
}

/// FSRS 기억 상태: 안정도(일)와 난이도(1~10).
class MemoryState {
  const MemoryState({required this.stability, required this.difficulty});

  /// 기억 확률이 90%로 떨어지기까지 걸리는 일수.
  final double stability;

  /// 문항의 체감 난이도 (1 쉬움 ~ 10 어려움).
  final double difficulty;

  @override
  bool operator ==(Object other) =>
      other is MemoryState &&
      other.stability == stability &&
      other.difficulty == difficulty;

  @override
  int get hashCode => Object.hash(stability, difficulty);

  @override
  String toString() => 'MemoryState(S=$stability, D=$difficulty)';
}
