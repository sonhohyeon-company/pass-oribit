/// 요금제 등급.
enum PlanTier {
  free('무료'),
  premium('프리미엄');

  const PlanTier(this.label);
  final String label;
}

/// 요금제에 따른 기능 제한.
///
/// 가격과 제한은 바뀔 수 있으므로 화면 곳곳에 흩어 두지 않고 여기 한 곳에서 관리한다.
/// 실제 결제(RevenueCat)는 MVP 검증 뒤에 붙이며, 그때는 구독 상태를 기기 값이 아니라
/// 서버의 `subscriptions` 표(웹훅으로만 갱신)로 판정한다.
class Entitlement {
  const Entitlement({
    required this.tier,
    required this.maxAdaptiveReviewsPerDay,
    this.isMvpOpenAccess = false,
  });

  /// MVP 검증 기간: 결제 없이 모든 기능을 열어 둔다.
  static const mvpOpenAccess = Entitlement(
    tier: PlanTier.free,
    maxAdaptiveReviewsPerDay: null,
    isMvpOpenAccess: true,
  );

  /// 결제 연동 후 무료 플랜에 적용할 제한.
  static const free = Entitlement(
    tier: PlanTier.free,
    maxAdaptiveReviewsPerDay: 20,
  );

  static const premium = Entitlement(
    tier: PlanTier.premium,
    maxAdaptiveReviewsPerDay: null,
  );

  final PlanTier tier;

  /// 하루 맞춤 복습 상한. null 이면 무제한.
  final int? maxAdaptiveReviewsPerDay;

  final bool isMvpOpenAccess;
}

/// 구독 상품(제안 가격). 스토어 상품 구성 전까지는 안내 화면에만 쓴다.
class PlanOffer {
  const PlanOffer({
    required this.id,
    required this.name,
    required this.priceKrw,
    required this.months,
  });

  final String id;
  final String name;
  final int priceKrw;
  final int months;

  /// 한 달로 환산한 가격(원).
  int get monthlyPriceKrw => (priceKrw / months).round();

  static const offers = [
    PlanOffer(id: 'monthly', name: '월간', priceKrw: 9900, months: 1),
    PlanOffer(id: 'semiannual', name: '6개월', priceKrw: 49000, months: 6),
    PlanOffer(id: 'annual', name: '연간', priceKrw: 79000, months: 12),
  ];
}

/// 요금제 비교표의 한 줄.
class PlanFeature {
  const PlanFeature(
    this.name, {
    required this.free,
    required this.premium,
    this.available = true,
  });

  final String name;
  final String free;
  final String premium;

  /// 아직 앱에 구현되지 않은 기능이면 false (화면에 "준비 중"으로 표시).
  final bool available;

  static const features = [
    PlanFeature('기출문제 풀이·채점', free: '제공', premium: '제공'),
    PlanFeature('오답노트·북마크', free: '제공', premium: '제공'),
    PlanFeature('기본 학습 통계', free: '제공', premium: '제공'),
    PlanFeature('맞춤 자동 회독', free: '하루 20문제', premium: '무제한'),
    PlanFeature('선지별 OX 학습', free: '일부', premium: '전체', available: false),
    PlanFeature('취약 개념 분석', free: '–', premium: '제공', available: false),
    PlanFeature('실전 모의고사', free: '–', premium: '제공', available: false),
    PlanFeature('기기 간 동기화', free: '–', premium: '제공'),
  ];
}
