import 'dart:convert';

import '../domain/models.dart';
import '../domain/planner/daily_planner.dart';
import 'db/database.dart';

/// 문제 화면에 필요한 문항 전체 정보.
class QuestionDetail {
  const QuestionDetail({
    required this.question,
    required this.choices,
    required this.explanation,
    required this.subject,
    required this.chapter,
    required this.source,
  });

  final Question question;
  final List<QuestionChoice> choices;
  final Explanation? explanation;
  final Subject subject;
  final Chapter? chapter;
  final Source source;

  String get id => question.id;

  /// "2026 · 행정법총론 · 행정행위" 형태의 출처 줄.
  String get sourceLine => [
    '${question.year}',
    subject.name,
    if (chapter != null) chapter!.name,
  ].join(' · ');
}

/// 한 번의 풀이를 기록한 결과.
class AttemptResult {
  const AttemptResult({
    required this.attemptId,
    required this.isCorrect,
    required this.confidence,
    required this.rating,
    required this.outcome,
    required this.scheduledDays,
    required this.dueDay,
    required this.wasFirstAttempt,
    required this.elapsedMs,
  });

  final String attemptId;
  final bool isCorrect;
  final Confidence confidence;
  final Rating rating;
  final AttemptOutcome outcome;

  /// 다음 복습까지 남은 일수.
  final int scheduledDays;
  final int dueDay;
  final bool wasFirstAttempt;
  final int elapsedMs;
}

/// 사용자의 학습 목표(온보딩에서 입력).
class StudyGoal {
  const StudyGoal({
    required this.examTypeId,
    required this.examDay,
    required this.subjectIds,
    required this.dailyMinutes,
    required this.targetScore,
    required this.level,
    this.onboardedAt,
  });

  factory StudyGoal.fromRow(UserGoal row) => StudyGoal(
    examTypeId: row.examTypeId,
    examDay: row.examDay,
    subjectIds: (jsonDecode(row.subjectIdsJson) as List).cast<String>(),
    dailyMinutes: row.dailyMinutes,
    targetScore: row.targetScore,
    level: StudyLevel.fromCode(row.level),
    onboardedAt: row.onboardedAt,
  );

  final String examTypeId;

  /// 응시 예정 시험일(epoch day). 아직 정하지 않았으면 null.
  final int? examDay;
  final List<String> subjectIds;
  final int dailyMinutes;
  final int targetScore;
  final StudyLevel level;
  final int? onboardedAt;

  StudyGoal copyWith({
    String? examTypeId,
    int? examDay,
    bool clearExamDay = false,
    List<String>? subjectIds,
    int? dailyMinutes,
    int? targetScore,
    StudyLevel? level,
  }) => StudyGoal(
    examTypeId: examTypeId ?? this.examTypeId,
    examDay: clearExamDay ? null : (examDay ?? this.examDay),
    subjectIds: subjectIds ?? this.subjectIds,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    targetScore: targetScore ?? this.targetScore,
    level: level ?? this.level,
    onboardedAt: onboardedAt,
  );
}

/// 오늘의 학습 현황: 목표와 진행 상황.
class TodayPlan {
  const TodayPlan({
    required this.studyDay,
    required this.reviewTarget,
    required this.newTarget,
    required this.reviewDone,
    required this.newDone,
    required this.remainingReview,
    required this.remainingNew,
    required this.dueTotal,
    required this.unseenTotal,
    required this.deferredReviews,
    required this.requiredNewPerDay,
    required this.secondsPerQuestion,
    required this.intensity,
    required this.capacity,
  });

  final int studyDay;

  /// 오늘 하루 목표(이미 푼 것 포함).
  final int reviewTarget;
  final int newTarget;

  /// 오늘 이미 끝낸 수.
  final int reviewDone;
  final int newDone;

  /// 지금 풀 수 있는 남은 수.
  final int remainingReview;
  final int remainingNew;

  /// 오늘까지 복습 예정인 전체 항목 수(목표 밖의 밀린 복습 포함).
  final int dueTotal;

  /// 선택 과목에서 아직 풀지 않은 문항 수.
  final int unseenTotal;

  /// 오늘 목표에 넣지 못하고 다음 날로 넘긴 복습 수.
  final int deferredReviews;
  final int? requiredNewPerDay;
  final int secondsPerQuestion;
  final PlanIntensity intensity;
  final int capacity;

  int get totalTarget => reviewTarget + newTarget;

  int get totalDone =>
      (reviewDone > reviewTarget ? reviewTarget : reviewDone) +
      (newDone > newTarget ? newTarget : newDone);

  int get remaining => remainingReview + remainingNew;

  bool get isComplete => remaining == 0;

  double get progress => totalTarget == 0 ? 1 : totalDone / totalTarget;

  int get estimatedRemainingMinutes =>
      (remaining * secondsPerQuestion / 60).ceil();

  bool get behindPace =>
      requiredNewPerDay != null && requiredNewPerDay! > newTarget;

  /// [DailyPlan] 과 진행 상황으로부터 만든다. 테스트·미리보기용.
  static TodayPlan fromPlan(
    DailyPlan plan, {
    required int studyDay,
    PlanIntensity intensity = PlanIntensity.normal,
  }) => TodayPlan(
    studyDay: studyDay,
    reviewTarget: plan.reviewTarget,
    newTarget: plan.newTarget,
    reviewDone: 0,
    newDone: 0,
    remainingReview: plan.reviewTarget,
    remainingNew: plan.newTarget,
    dueTotal: plan.reviewTarget + plan.deferredReviews,
    unseenTotal: plan.newTarget,
    deferredReviews: plan.deferredReviews,
    requiredNewPerDay: plan.requiredNewPerDay,
    secondsPerQuestion: plan.secondsPerQuestion,
    intensity: intensity,
    capacity: plan.capacity,
  );
}

/// 문제풀이 범위.
enum PracticeScope {
  all('전체'),
  unseen('안 푼 문제'),
  wrong('틀린 문제');

  const PracticeScope(this.label);
  final String label;
}

/// 직접 고르는 문제풀이의 조건.
class PracticeFilter {
  const PracticeFilter({
    required this.subjectIds,
    this.chapterId,
    this.sourceId,
    this.scope = PracticeScope.all,
    this.shuffle = false,
    this.limit,
    this.seed = 0,
  });

  final List<String> subjectIds;
  final String? chapterId;
  final String? sourceId;
  final PracticeScope scope;
  final bool shuffle;
  final int? limit;

  /// 랜덤 순서의 시드. 같은 시드면 같은 순서가 나온다.
  final int seed;
}

/// 과목별 학습 통계.
class SubjectStats {
  const SubjectStats({
    required this.subject,
    required this.totalQuestions,
    required this.attemptedQuestions,
    required this.learnedQuestions,
    required this.attemptCount,
    required this.correctCount,
    required this.averageRetention,
  });

  final Subject subject;
  final int totalQuestions;

  /// 한 번 이상 풀어 본 문항 수.
  final int attemptedQuestions;

  /// 가장 최근 풀이에서 "확실히 알고" 맞힌 문항 수.
  final int learnedQuestions;
  final int attemptCount;
  final int correctCount;

  /// 풀어 본 문항들의 오늘 기준 추정 기억 유지도 평균. 풀어 본 문항이 없으면 null.
  final double? averageRetention;

  /// 학습률: 풀어 본 문항 / 전체 문항.
  double get coverage =>
      totalQuestions == 0 ? 0 : attemptedQuestions / totalQuestions;

  /// 정답률: 맞힌 풀이 / 전체 풀이. 풀이가 없으면 null.
  double? get accuracy =>
      attemptCount == 0 ? null : correctCount / attemptCount;
}

/// 단원별 학습 통계.
class ChapterStats {
  const ChapterStats({
    required this.chapterId,
    required this.chapterName,
    required this.subjectId,
    required this.subjectName,
    required this.totalQuestions,
    required this.attemptedQuestions,
    required this.attemptCount,
    required this.correctCount,
  });

  final String chapterId;
  final String chapterName;
  final String subjectId;
  final String subjectName;
  final int totalQuestions;
  final int attemptedQuestions;
  final int attemptCount;
  final int correctCount;

  double get coverage =>
      totalQuestions == 0 ? 0 : attemptedQuestions / totalQuestions;

  double? get accuracy =>
      attemptCount == 0 ? null : correctCount / attemptCount;
}

/// 하루 학습량.
class DailyActivity {
  const DailyActivity({
    required this.studyDay,
    required this.attemptCount,
    required this.correctCount,
    required this.elapsedMs,
  });

  final int studyDay;
  final int attemptCount;
  final int correctCount;
  final int elapsedMs;

  int get minutes => (elapsedMs / 60000).round();
}

/// 확신도별 정오답 분포.
class ConfidenceBreakdown {
  const ConfidenceBreakdown({
    required this.confidence,
    required this.correct,
    required this.wrong,
  });

  final Confidence confidence;
  final int correct;
  final int wrong;

  int get total => correct + wrong;
}

/// 홈 화면 요약.
class HomeSummary {
  const HomeSummary({
    required this.streakDays,
    required this.todayAttempts,
    required this.todayCorrect,
    required this.todayElapsedMs,
    required this.recentDays,
    required this.totalAttempts,
  });

  /// 오늘(또는 어제)까지 이어진 연속 학습일.
  final int streakDays;
  final int todayAttempts;
  final int todayCorrect;
  final int todayElapsedMs;

  /// 최근 7 학습일의 활동(빈 날 포함, 오래된 날부터).
  final List<DailyActivity> recentDays;
  final int totalAttempts;
}

/// 오답노트·북마크 목록의 한 줄.
class QuestionListItem {
  const QuestionListItem({
    required this.questionId,
    required this.stem,
    required this.subjectName,
    required this.chapterName,
    required this.year,
    required this.isSample,
    required this.wrongCount,
    required this.reps,
    required this.lastCorrect,
    required this.lastConfidence,
    required this.dueDay,
    required this.lastReviewDay,
    required this.isBookmarked,
  });

  final String questionId;
  final String stem;
  final String subjectName;
  final String? chapterName;
  final int year;
  final bool isSample;
  final int wrongCount;
  final int reps;
  final bool? lastCorrect;
  final Confidence? lastConfidence;
  final int? dueDay;
  final int? lastReviewDay;
  final bool isBookmarked;

  /// 가장 최근 풀이에서 확실히 알고 맞혔는지.
  bool get isResolved =>
      lastCorrect == true && lastConfidence == Confidence.sure;
}

/// 복습 탭 요약.
class ReviewOverview {
  const ReviewOverview({
    required this.dueToday,
    required this.forecast,
    required this.wrongUnresolved,
    required this.unstableCorrect,
    required this.bookmarks,
    required this.trackedItems,
  });

  final int dueToday;

  /// 내일부터 7일간 날짜별 복습 예정 수. `(epochDay, count)`.
  final List<(int, int)> forecast;

  /// 아직 해결하지 못한 오답 수.
  final int wrongUnresolved;

  /// 맞혔지만 찍었거나 헷갈린 문항 수.
  final int unstableCorrect;
  final int bookmarks;

  /// 복습 일정이 잡힌 전체 문항 수.
  final int trackedItems;
}
