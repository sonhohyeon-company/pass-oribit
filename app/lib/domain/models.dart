/// 도메인 공통 열거형. DB에는 [code] 정수/문자열로 저장한다.
library;

/// 문제를 풀 때 사용자가 스스로 밝히는 확신도.
enum Confidence {
  /// 정확하게 알고 있음
  sure(1, '확실해요', '정확하게 알고 있음'),

  /// 헷갈리지만 정답 선택
  unsure(2, '헷갈려요', '헷갈리지만 골랐음'),

  /// 찍어서 선택
  guess(3, '찍었어요', '찍어서 골랐음'),

  /// 전혀 모름
  noIdea(4, '모르겠어요', '전혀 모름');

  const Confidence(this.code, this.label, this.description);
  final int code;
  final String label;
  final String description;

  static Confidence fromCode(int code) =>
      values.firstWhere((c) => c.code == code, orElse: () => Confidence.noIdea);
}

/// FSRS 평가 등급 (1~4). py-fsrs 의 Rating 과 동일한 값.
enum Rating {
  again(1),
  hard(2),
  good(3),
  easy(4);

  const Rating(this.code);
  final int code;

  static Rating fromCode(int code) =>
      values.firstWhere((r) => r.code == code, orElse: () => Rating.again);
}

/// 현재 학습 수준 (온보딩 입력).
enum StudyLevel {
  beginner('beginner', '입문', '이론 강의를 듣기 시작했어요', 120),
  basic('basic', '기본', '기본 이론을 1회독 했어요', 100),
  intermediate('intermediate', '기출 회독 중', '기출문제를 반복하고 있어요', 85),
  advanced('advanced', '마무리', '실전 감각을 다듬는 단계예요', 70);

  const StudyLevel(
    this.code,
    this.label,
    this.description,
    this.defaultSecondsPerQuestion,
  );
  final String code;
  final String label;
  final String description;

  /// 실제 풀이 데이터가 쌓이기 전까지 쓰는, 해설 확인을 포함한 문항당 소요 시간 가정(초).
  final int defaultSecondsPerQuestion;

  static StudyLevel fromCode(String? code) =>
      values.firstWhere((l) => l.code == code, orElse: () => StudyLevel.basic);
}

/// 문제풀이 세션의 종류.
enum SessionMode {
  today('today', '오늘의 학습'),
  subject('subject', '과목별 풀이'),
  chapter('chapter', '단원별 풀이'),
  year('year', '연도별 풀이'),
  random('random', '랜덤 풀이'),
  wrongOnly('wrong', '오답 다시 풀기'),
  bookmarks('bookmark', '북마크 풀이'),
  review('review', '복습');

  const SessionMode(this.code, this.label);
  final String code;
  final String label;
}

/// 오늘 학습량 강도. `light` 는 사용자가 "오늘은 가볍게"를 선택한 경우.
enum PlanIntensity {
  normal('normal'),
  light('light');

  const PlanIntensity(this.code);
  final String code;

  static PlanIntensity fromCode(String? code) => values.firstWhere(
    (i) => i.code == code,
    orElse: () => PlanIntensity.normal,
  );
}

/// 한 번의 풀이가 기억 관점에서 어떤 결과였는지.
enum AttemptOutcome {
  /// 확실히 알고 맞힘
  solid,

  /// 헷갈렸지만 맞힘
  shaky,

  /// 찍거나 모르는 상태로 맞힘 → 학습 완료로 보지 않는다
  luckyGuess,

  /// 확실하다고 했는데 틀림 (오개념)
  misconception,

  /// 그 밖의 오답
  wrong;

  static AttemptOutcome of({
    required bool correct,
    required Confidence confidence,
  }) {
    if (correct) {
      return switch (confidence) {
        Confidence.sure => AttemptOutcome.solid,
        Confidence.unsure => AttemptOutcome.shaky,
        Confidence.guess || Confidence.noIdea => AttemptOutcome.luckyGuess,
      };
    }
    return confidence == Confidence.sure
        ? AttemptOutcome.misconception
        : AttemptOutcome.wrong;
  }

  /// "완전히 학습한 문제"로 인정되는 풀이인지.
  bool get countsAsLearned => this == AttemptOutcome.solid;
}
