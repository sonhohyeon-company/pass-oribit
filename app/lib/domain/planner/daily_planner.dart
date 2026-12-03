import 'dart:math' as math;

import '../models.dart';

/// 오늘의 학습량을 정하는 데 필요한 입력.
class PlanInput {
  const PlanInput({
    required this.dailyMinutes,
    required this.secondsPerQuestion,
    required this.dueCount,
    required this.unseenCount,
    required this.daysToExam,
    this.intensity = PlanIntensity.normal,
    this.doneToday = 0,
    this.maxReviewsPerDay,
  });

  /// 사용자가 설정한 하루 학습 가능 시간(분).
  final int dailyMinutes;

  /// 해설 확인을 포함한 문항당 예상 소요 시간(초).
  final int secondsPerQuestion;

  /// 오늘까지 복습 예정인 항목 수(밀린 복습 포함).
  final int dueCount;

  /// 선택 과목에서 아직 한 번도 풀지 않은 문항 수.
  final int unseenCount;

  /// 시험일까지 남은 일수. 미설정이면 null.
  final int? daysToExam;

  final PlanIntensity intensity;

  /// 오늘 이미 푼 문항 수. 하루 중간에 계획을 다시 짤 때 남은 분량만 배정하기 위해 쓴다.
  final int doneToday;

  /// 요금제에 따른 하루 맞춤 복습 상한. null 이면 제한 없음.
  final int? maxReviewsPerDay;
}

/// 하루치 학습 계획.
class DailyPlan {
  const DailyPlan({
    required this.capacity,
    required this.reviewTarget,
    required this.newTarget,
    required this.deferredReviews,
    required this.requiredNewPerDay,
    required this.secondsPerQuestion,
  });

  /// 오늘 소화할 수 있는 총 문항 수.
  final int capacity;

  /// (이미 푼 것을 빼고) 앞으로 복습할 문항 수.
  final int reviewTarget;

  /// (이미 푼 것을 빼고) 앞으로 새로 풀 문항 수.
  final int newTarget;

  /// 오늘 계획에 넣지 못해 다음 날로 넘어가는 복습 수.
  final int deferredReviews;

  /// 시험 전 마무리 기간 전에 1회독을 끝내려면 하루에 풀어야 하는 신규 문항 수.
  /// 시험일이 없거나 남은 신규 문항이 없으면 null.
  final int? requiredNewPerDay;

  final int secondsPerQuestion;

  int get total => reviewTarget + newTarget;

  int get estimatedMinutes => (total * secondsPerQuestion / 60).ceil();

  /// 지금 학습 시간으로는 시험 전에 1회독을 마치기 어려운 상태인지.
  bool get behindPace =>
      requiredNewPerDay != null && requiredNewPerDay! > newTarget;
}

/// 학습 가능 시간·밀린 복습·시험일을 바탕으로 하루 학습량을 정한다. 순수 함수.
class DailyPlanner {
  const DailyPlanner({
    this.minCapacity = 5,
    this.maxCapacity = 300,
    this.reviewShare = 0.7,
    this.backlogReviewShare = 0.9,
    this.lightFactor = 0.5,
    this.maxFinalWindowDays = 21,
  });

  final int minCapacity;
  final int maxCapacity;

  /// 평소 복습에 배정하는 최대 비율. 나머지는 신규 문항에 쓴다.
  final double reviewShare;

  /// 복습이 하루 처리량의 2배 넘게 밀렸을 때의 복습 비율.
  final double backlogReviewShare;

  /// "가볍게" 강도일 때 처리량 배수.
  final double lightFactor;

  /// 시험 직전 마무리 복습 기간의 최대 길이(일).
  final int maxFinalWindowDays;

  DailyPlan plan(PlanInput input) {
    assert(input.dailyMinutes > 0);
    assert(input.secondsPerQuestion > 0);

    final raw = (input.dailyMinutes * 60) ~/ input.secondsPerQuestion;
    var capacity = raw.clamp(minCapacity, maxCapacity);
    if (input.intensity == PlanIntensity.light) {
      capacity = math.max(minCapacity, (capacity * lightFactor).ceil());
    }

    final available = math.max(0, capacity - input.doneToday);
    final backlogHeavy = input.dueCount > capacity * 2;
    final share = backlogHeavy ? backlogReviewShare : reviewShare;
    var reviewTarget = math.min(input.dueCount, (available * share).floor());
    final cap = input.maxReviewsPerDay;
    if (cap != null) reviewTarget = math.min(reviewTarget, cap);

    final newTarget = math.min(input.unseenCount, available - reviewTarget);

    return DailyPlan(
      capacity: capacity,
      reviewTarget: reviewTarget,
      newTarget: newTarget,
      deferredReviews: input.dueCount - reviewTarget,
      requiredNewPerDay: _requiredNewPerDay(input),
      secondsPerQuestion: input.secondsPerQuestion,
    );
  }

  int? _requiredNewPerDay(PlanInput input) {
    final days = input.daysToExam;
    if (days == null || days <= 0 || input.unseenCount <= 0) return null;
    final finalWindow = math.min(maxFinalWindowDays, days ~/ 4);
    final firstPassDays = math.max(1, days - finalWindow);
    return (input.unseenCount / firstPassDays).ceil();
  }
}
