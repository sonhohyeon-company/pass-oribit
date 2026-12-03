/// 시험일까지 남은 기간에 따라 목표 기억 유지율을 정한다.
///
/// 시험이 가까울수록 목표 유지율을 높여 복습 간격을 줄인다(막판 회독 강화).
/// 이 값은 "복습 일정을 얼마나 촘촘히 잡을지"에 대한 정책 값이며,
/// 합격 가능성 같은 통계 지표가 아니다.
class RetentionPolicy {
  const RetentionPolicy({
    this.base = 0.90,
    this.approaching = 0.92,
    this.finalStretch = 0.94,
    this.approachingDays = 60,
    this.finalStretchDays = 21,
  });

  final double base;
  final double approaching;
  final double finalStretch;

  /// 시험까지 이 일수 이하로 남으면 [approaching] 을 적용한다.
  final int approachingDays;

  /// 시험까지 이 일수 이하로 남으면 [finalStretch] 를 적용한다.
  final int finalStretchDays;

  /// [daysToExam] 이 null(시험일 미설정)이거나 이미 지난 경우 [base].
  double desiredRetention(int? daysToExam) {
    if (daysToExam == null || daysToExam < 0) return base;
    if (daysToExam <= finalStretchDays) return finalStretch;
    if (daysToExam <= approachingDays) return approaching;
    return base;
  }
}
