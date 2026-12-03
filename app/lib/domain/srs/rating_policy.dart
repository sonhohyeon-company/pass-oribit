import '../models.dart';

/// (정답 여부, 확신도, 풀이 시간) → FSRS 등급 변환 규칙.
///
/// 핵심 원칙: **찍어서 맞힌 문제는 학습한 것으로 치지 않는다.**
///
/// | 결과 | 확신도 | 등급 |
/// |---|---|---|
/// | 오답 | 무엇이든 | Again |
/// | 정답 | 찍음 / 전혀 모름 | Again |
/// | 정답 | 헷갈림 | Hard |
/// | 정답 | 확실 + 매우 느림 | Hard |
/// | 정답 | 확실 | Good |
/// | 정답 | 확실 + 빠름 | Easy |
class RatingPolicy {
  const RatingPolicy({
    this.fastRatio = 0.6,
    this.slowRatio = 2.0,
    this.maxTrustedMs = 10 * 60 * 1000,
  });

  /// 목표 시간의 이 비율 이하로 풀면 "빠름".
  final double fastRatio;

  /// 목표 시간의 이 비율을 넘기면 "매우 느림".
  final double slowRatio;

  /// 이보다 긴 풀이 시간은 자리를 비운 것으로 보고 시간 보정을 하지 않는다.
  final int maxTrustedMs;

  /// [targetMs] 는 시험 구성에서 계산한 문항당 목표 시간(밀리초).
  Rating rate({
    required bool correct,
    required Confidence confidence,
    required int elapsedMs,
    required int targetMs,
  }) {
    if (!correct) return Rating.again;
    switch (confidence) {
      case Confidence.guess:
      case Confidence.noIdea:
        return Rating.again;
      case Confidence.unsure:
        return Rating.hard;
      case Confidence.sure:
        final timeIsTrusted =
            elapsedMs > 0 && elapsedMs <= maxTrustedMs && targetMs > 0;
        if (!timeIsTrusted) return Rating.good;
        if (elapsedMs <= targetMs * fastRatio) return Rating.easy;
        if (elapsedMs > targetMs * slowRatio) return Rating.hard;
        return Rating.good;
    }
  }
}
