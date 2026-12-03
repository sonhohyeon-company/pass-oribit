import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../domain/models.dart';
import '../../domain/planner/daily_planner.dart';
import '../db/database.dart';
import '../models.dart';
import 'goal_repository.dart';

/// 오늘의 학습 계획과 문제 대기열을 만든다.
///
/// 대기열 순서는 DB 상태만으로 결정된다(무작위 없음). 같은 상태면 같은 순서가 나온다.
class PlanRepository {
  PlanRepository({
    required this._db,
    required this._clock,
    required this._goals,
    this._planner = const DailyPlanner(),
    this.maxReviewsPerDay,
  });

  /// 실제 풀이 시간으로 문항당 소요 시간을 추정하기 시작하는 최소 풀이 수.
  static const minAttemptsForPace = 30;

  /// 해설을 읽는 시간을 감안해 풀이 시간에 곱하는 값.
  static const explanationOverhead = 1.3;

  final AppDatabase _db;
  final Clock _clock;
  final GoalRepository _goals;
  final DailyPlanner _planner;

  /// 요금제에 따른 하루 맞춤 복습 상한(null = 무제한).
  final int? maxReviewsPerDay;

  int get _today => StudyCalendar.studyDay(_clock.now());

  /// 오늘의 학습 현황. 오늘 계획이 아직 없으면 만들어 저장한다.
  Future<TodayPlan> today() async {
    final goal = await _requireGoal();
    final day = _today;
    var row = await _planRow(day);
    row ??= await _writePlan(day, goal, PlanIntensity.normal);
    return _toTodayPlan(row, goal);
  }

  /// 지금 상태(밀린 복습, 이미 푼 양)를 기준으로 오늘 남은 분량을 다시 계산한다.
  Future<TodayPlan> replan({required PlanIntensity intensity}) async {
    final goal = await _requireGoal();
    final row = await _writePlan(_today, goal, intensity);
    return _toTodayPlan(row, goal);
  }

  /// 오늘의 학습 대기열: 복습 → 신규 순.
  Future<List<String>> todayQueue() async {
    final goal = await _requireGoal();
    final plan = await today();
    return [
      ...await dueQuestionIds(goal.subjectIds, limit: plan.remainingReview),
      ...await newQuestionIds(goal.subjectIds, limit: plan.remainingNew),
    ];
  }

  /// 복습 예정일이 된 문항. 가장 오래 밀린 것, 기억이 약한 것부터.
  Future<List<String>> dueQuestionIds(
    List<String> subjectIds, {
    required int limit,
  }) async {
    if (subjectIds.isEmpty || limit <= 0) return const [];
    final rows = await _db
        .customSelect(
          'SELECT r.item_id AS id FROM review_items r '
          'JOIN questions q ON q.id = r.item_id '
          "WHERE r.item_type = 'question' AND r.due_day <= ? "
          'AND q.is_active = 1 AND q.subject_id IN (${_marks(subjectIds)}) '
          'ORDER BY r.due_day ASC, r.stability ASC, r.item_id ASC LIMIT ?',
          variables: [
            Variable<int>(_today),
            ..._vars(subjectIds),
            Variable<int>(limit),
          ],
        )
        .get();
    return [for (final r in rows) r.read<String>('id')];
  }

  /// 아직 풀지 않은 문항. 과목을 번갈아 가며, 과목 안에서는 단원 순서대로.
  Future<List<String>> newQuestionIds(
    List<String> subjectIds, {
    required int limit,
  }) async {
    if (subjectIds.isEmpty || limit <= 0) return const [];
    final subjects =
        await (_db.select(_db.subjects)
              ..where((t) => t.id.isIn(subjectIds))
              ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
            .get();
    final perSubject = <List<String>>[];
    for (final s in subjects) {
      final rows = await _db
          .customSelect(
            'SELECT q.id AS id FROM questions q '
            'LEFT JOIN chapters c ON c.id = q.chapter_id '
            "LEFT JOIN review_items r ON r.item_type = 'question' AND r.item_id = q.id "
            'WHERE r.item_id IS NULL AND q.is_active = 1 AND q.subject_id = ? '
            'ORDER BY COALESCE(c.sort_order, 9999), q.year DESC, q.number, q.id '
            'LIMIT ?',
            variables: [Variable<String>(s.id), Variable<int>(limit)],
          )
          .get();
      perSubject.add([for (final r in rows) r.read<String>('id')]);
    }
    return _roundRobin(perSubject, limit);
  }

  /// 조건에 맞는 문제풀이 대기열.
  Future<List<String>> practiceQueue(PracticeFilter filter) async {
    if (filter.subjectIds.isEmpty) return const [];
    final where = <String>[
      'q.is_active = 1',
      'q.subject_id IN (${_marks(filter.subjectIds)})',
    ];
    final vars = <Variable<Object>>[..._vars(filter.subjectIds)];
    if (filter.chapterId != null) {
      where.add('q.chapter_id = ?');
      vars.add(Variable<String>(filter.chapterId!));
    }
    if (filter.sourceId != null) {
      where.add('q.source_id = ?');
      vars.add(Variable<String>(filter.sourceId!));
    }
    switch (filter.scope) {
      case PracticeScope.all:
        break;
      case PracticeScope.unseen:
        where.add('r.item_id IS NULL');
      case PracticeScope.wrong:
        where.add('r.wrong_count > 0');
    }
    final rows = await _db
        .customSelect(
          'SELECT q.id AS id FROM questions q '
          'JOIN subjects s ON s.id = q.subject_id '
          'LEFT JOIN chapters c ON c.id = q.chapter_id '
          "LEFT JOIN review_items r ON r.item_type = 'question' AND r.item_id = q.id "
          'WHERE ${where.join(' AND ')} '
          'ORDER BY s.sort_order, COALESCE(c.sort_order, 9999), q.year DESC, q.number, q.id',
          variables: vars,
        )
        .get();
    final ids = [for (final r in rows) r.read<String>('id')];
    if (filter.shuffle) ids.shuffle(math.Random(filter.seed));
    final limit = filter.limit;
    return limit == null || limit >= ids.length ? ids : ids.sublist(0, limit);
  }

  /// 아직 해결하지 못한 오답(가장 최근 풀이에서 확실히 맞히지 못한 문항).
  Future<List<String>> unresolvedWrongIds(
    List<String> subjectIds, {
    int? limit,
  }) async {
    if (subjectIds.isEmpty) return const [];
    final rows = await _db
        .customSelect(
          'SELECT r.item_id AS id FROM review_items r '
          'JOIN questions q ON q.id = r.item_id '
          "WHERE r.item_type = 'question' AND r.wrong_count > 0 "
          'AND NOT (r.last_correct = 1 AND r.last_confidence = 1) '
          'AND q.is_active = 1 AND q.subject_id IN (${_marks(subjectIds)}) '
          'ORDER BY r.last_reviewed_at DESC, r.item_id',
          variables: _vars(subjectIds),
        )
        .get();
    final ids = [for (final r in rows) r.read<String>('id')];
    return limit == null || limit >= ids.length ? ids : ids.sublist(0, limit);
  }

  Future<List<String>> bookmarkedIds() async {
    final rows = await _db
        .customSelect(
          'SELECT b.question_id AS id FROM bookmarks b '
          'JOIN questions q ON q.id = b.question_id '
          'WHERE b.is_deleted = 0 AND q.is_active = 1 '
          'ORDER BY b.created_at DESC, b.question_id',
        )
        .get();
    return [for (final r in rows) r.read<String>('id')];
  }

  Future<int> dueCount(List<String> subjectIds, {int? onDay}) async {
    if (subjectIds.isEmpty) return 0;
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM review_items r '
          'JOIN questions q ON q.id = r.item_id '
          "WHERE r.item_type = 'question' AND r.due_day <= ? "
          'AND q.is_active = 1 AND q.subject_id IN (${_marks(subjectIds)})',
          variables: [Variable<int>(onDay ?? _today), ..._vars(subjectIds)],
        )
        .getSingle();
    return row.read<int>('c');
  }

  Future<int> unseenCount(List<String> subjectIds) async {
    if (subjectIds.isEmpty) return 0;
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM questions q '
          "LEFT JOIN review_items r ON r.item_type = 'question' AND r.item_id = q.id "
          'WHERE r.item_id IS NULL AND q.is_active = 1 '
          'AND q.subject_id IN (${_marks(subjectIds)})',
          variables: _vars(subjectIds),
        )
        .getSingle();
    return row.read<int>('c');
  }

  /// 해설 확인을 포함한 문항당 예상 소요 시간(초).
  ///
  /// 풀이 기록이 충분하면 최근 풀이 시간의 중앙값으로, 아니면 학습 수준별 기본값으로.
  Future<int> secondsPerQuestion(StudyLevel level) async {
    final rows = await _db
        .customSelect(
          'SELECT elapsed_ms AS ms FROM question_attempts '
          'WHERE elapsed_ms > 0 AND elapsed_ms <= 600000 '
          'ORDER BY attempted_at DESC LIMIT 200',
        )
        .get();
    if (rows.length < minAttemptsForPace) {
      return level.defaultSecondsPerQuestion;
    }
    final values = [for (final r in rows) r.read<int>('ms')]..sort();
    final median = values[values.length ~/ 2];
    return (median * explanationOverhead / 1000).round().clamp(40, 180);
  }

  // ── 내부 ──

  Future<StudyGoal> _requireGoal() async {
    final goal = await _goals.get();
    if (goal == null) {
      throw StateError('학습 목표가 아직 설정되지 않았습니다.');
    }
    return goal;
  }

  Future<DailyPlanRow?> _planRow(int day) => (_db.select(
    _db.dailyPlans,
  )..where((t) => t.studyDay.equals(day))).getSingleOrNull();

  Future<({int review, int fresh})> _doneToday(int day) async {
    final row = await _db
        .customSelect(
          'SELECT '
          'COUNT(DISTINCT CASE WHEN was_due = 1 THEN question_id END) AS review, '
          'COUNT(DISTINCT CASE WHEN was_first_attempt = 1 THEN question_id END) AS fresh '
          'FROM question_attempts WHERE study_day = ?',
          variables: [Variable<int>(day)],
        )
        .getSingle();
    return (review: row.read<int>('review'), fresh: row.read<int>('fresh'));
  }

  Future<DailyPlanRow> _writePlan(
    int day,
    StudyGoal goal,
    PlanIntensity intensity,
  ) async {
    final done = await _doneToday(day);
    final examDay = goal.examDay;
    final plan = _planner.plan(
      PlanInput(
        dailyMinutes: goal.dailyMinutes,
        secondsPerQuestion: await secondsPerQuestion(goal.level),
        dueCount: await dueCount(goal.subjectIds, onDay: day),
        unseenCount: await unseenCount(goal.subjectIds),
        daysToExam: examDay == null
            ? null
            : examDay - StudyCalendar.epochDay(_clock.now()),
        intensity: intensity,
        doneToday: done.review + done.fresh,
        maxReviewsPerDay: maxReviewsPerDay,
      ),
    );
    final now = _clock.now().toUtc().millisecondsSinceEpoch;
    final existing = await _planRow(day);
    final row = DailyPlanRow(
      studyDay: day,
      capacity: plan.capacity,
      // 저장하는 목표는 "오늘 하루 전체" 기준이라 이미 푼 양을 더한다.
      reviewTarget: done.review + plan.reviewTarget,
      newTarget: done.fresh + plan.newTarget,
      deferredReviews: plan.deferredReviews,
      requiredNewPerDay: plan.requiredNewPerDay,
      secondsPerQuestion: plan.secondsPerQuestion,
      intensity: intensity.code,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    await _db.into(_db.dailyPlans).insertOnConflictUpdate(row);
    return row;
  }

  Future<TodayPlan> _toTodayPlan(DailyPlanRow row, StudyGoal goal) async {
    final done = await _doneToday(row.studyDay);
    final due = await dueCount(goal.subjectIds, onDay: row.studyDay);
    final unseen = await unseenCount(goal.subjectIds);
    final remainingReview = math.min(
      math.max(0, row.reviewTarget - done.review),
      due,
    );
    final remainingNew = math.min(
      math.max(0, row.newTarget - done.fresh),
      unseen,
    );
    return TodayPlan(
      studyDay: row.studyDay,
      // 대상 문항이 줄어 더는 채울 수 없는 목표는 실제 가능한 수로 맞춘다.
      reviewTarget: math.min(row.reviewTarget, done.review + remainingReview),
      newTarget: math.min(row.newTarget, done.fresh + remainingNew),
      reviewDone: done.review,
      newDone: done.fresh,
      remainingReview: remainingReview,
      remainingNew: remainingNew,
      dueTotal: due,
      unseenTotal: unseen,
      deferredReviews: math.max(0, due - remainingReview),
      requiredNewPerDay: row.requiredNewPerDay,
      secondsPerQuestion: row.secondsPerQuestion,
      intensity: PlanIntensity.fromCode(row.intensity),
      capacity: row.capacity,
    );
  }

  static String _marks(List<String> ids) =>
      List.filled(ids.length, '?').join(',');

  static List<Variable<Object>> _vars(List<String> ids) => [
    for (final id in ids) Variable<String>(id),
  ];

  static List<String> _roundRobin(List<List<String>> lists, int limit) {
    final out = <String>[];
    var index = 0;
    while (out.length < limit) {
      var added = false;
      for (final list in lists) {
        if (index < list.length && out.length < limit) {
          out.add(list[index]);
          added = true;
        }
      }
      if (!added) break;
      index++;
    }
    return out;
  }
}
