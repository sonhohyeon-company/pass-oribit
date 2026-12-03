import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../domain/models.dart';
import '../../domain/srs/fsrs.dart';
import '../db/database.dart';
import '../models.dart';

/// 학습 통계·목록 조회 저장소. 모든 값은 실제 풀이 기록에서 계산한다.
class StatsRepository {
  StatsRepository(this._db, this._clock, {this.fsrs = const Fsrs()});

  final AppDatabase _db;
  final Clock _clock;
  final Fsrs fsrs;

  int get _today => StudyCalendar.studyDay(_clock.now());

  Future<HomeSummary> homeSummary() async {
    final today = _today;
    final recent = await dailyActivity(days: 7);
    final todayRow = recent.last;
    final total = await _db
        .customSelect('SELECT COUNT(*) AS c FROM question_attempts')
        .getSingle();
    return HomeSummary(
      streakDays: await _streak(today),
      todayAttempts: todayRow.attemptCount,
      todayCorrect: todayRow.correctCount,
      todayElapsedMs: todayRow.elapsedMs,
      recentDays: recent,
      totalAttempts: total.read<int>('c'),
    );
  }

  /// 최근 [days] 학습일의 활동(오래된 날부터, 빈 날은 0으로 채움).
  Future<List<DailyActivity>> dailyActivity({required int days}) async {
    final today = _today;
    final from = today - days + 1;
    final rows = await _db
        .customSelect(
          'SELECT study_day AS d, COUNT(*) AS n, '
          'SUM(CASE WHEN is_correct = 1 THEN 1 ELSE 0 END) AS ok, '
          'SUM(elapsed_ms) AS ms '
          'FROM question_attempts WHERE study_day >= ? AND study_day <= ? '
          'GROUP BY study_day',
          variables: [Variable<int>(from), Variable<int>(today)],
        )
        .get();
    final byDay = {
      for (final r in rows)
        r.read<int>('d'): DailyActivity(
          studyDay: r.read<int>('d'),
          attemptCount: r.read<int>('n'),
          correctCount: r.read<int>('ok'),
          elapsedMs: r.read<int>('ms'),
        ),
    };
    return [
      for (var d = from; d <= today; d++)
        byDay[d] ??
            DailyActivity(
              studyDay: d,
              attemptCount: 0,
              correctCount: 0,
              elapsedMs: 0,
            ),
    ];
  }

  Future<List<SubjectStats>> subjectStats(List<String> subjectIds) async {
    if (subjectIds.isEmpty) return const [];
    final today = _today;
    final subjects =
        await (_db.select(_db.subjects)
              ..where((t) => t.id.isIn(subjectIds))
              ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
            .get();

    final out = <SubjectStats>[];
    for (final s in subjects) {
      final totals = await _db
          .customSelect(
            'SELECT COUNT(q.id) AS total, COUNT(r.item_id) AS attempted, '
            'SUM(CASE WHEN r.last_correct = 1 AND r.last_confidence = 1 '
            'THEN 1 ELSE 0 END) AS learned '
            'FROM questions q '
            "LEFT JOIN review_items r ON r.item_type = 'question' AND r.item_id = q.id "
            'WHERE q.is_active = 1 AND q.subject_id = ?',
            variables: [Variable<String>(s.id)],
          )
          .getSingle();
      final attempts = await _db
          .customSelect(
            'SELECT COUNT(*) AS n, '
            'SUM(CASE WHEN a.is_correct = 1 THEN 1 ELSE 0 END) AS ok '
            'FROM question_attempts a JOIN questions q ON q.id = a.question_id '
            'WHERE q.subject_id = ?',
            variables: [Variable<String>(s.id)],
          )
          .getSingle();
      final items = await _db
          .customSelect(
            'SELECT r.stability AS s, r.last_review_day AS d FROM review_items r '
            'JOIN questions q ON q.id = r.item_id '
            "WHERE r.item_type = 'question' AND q.is_active = 1 AND q.subject_id = ?",
            variables: [Variable<String>(s.id)],
          )
          .get();
      double? retention;
      if (items.isNotEmpty) {
        var sum = 0.0;
        for (final r in items) {
          sum += fsrs.retrievability(
            elapsedDays: today - r.read<int>('d'),
            stability: r.read<double>('s'),
          );
        }
        retention = sum / items.length;
      }
      out.add(
        SubjectStats(
          subject: s,
          totalQuestions: totals.read<int>('total'),
          attemptedQuestions: totals.read<int>('attempted'),
          learnedQuestions: totals.readNullable<int>('learned') ?? 0,
          attemptCount: attempts.read<int>('n'),
          correctCount: attempts.readNullable<int>('ok') ?? 0,
          averageRetention: retention,
        ),
      );
    }
    return out;
  }

  /// 단원별 통계(과목·단원 순서대로).
  Future<List<ChapterStats>> chapterStats(List<String> subjectIds) async {
    if (subjectIds.isEmpty) return const [];
    final marks = List.filled(subjectIds.length, '?').join(',');
    final rows = await _db
        .customSelect(
          'SELECT c.id AS id, c.name AS name, s.id AS sid, s.name AS sname, '
          '(SELECT COUNT(*) FROM questions q '
          ' WHERE q.chapter_id = c.id AND q.is_active = 1) AS total, '
          '(SELECT COUNT(*) FROM questions q '
          " JOIN review_items r ON r.item_type = 'question' AND r.item_id = q.id "
          ' WHERE q.chapter_id = c.id AND q.is_active = 1) AS attempted, '
          '(SELECT COUNT(*) FROM question_attempts a '
          ' JOIN questions q ON q.id = a.question_id '
          ' WHERE q.chapter_id = c.id) AS n, '
          '(SELECT COUNT(*) FROM question_attempts a '
          ' JOIN questions q ON q.id = a.question_id '
          ' WHERE q.chapter_id = c.id AND a.is_correct = 1) AS ok '
          'FROM chapters c JOIN subjects s ON s.id = c.subject_id '
          'WHERE c.subject_id IN ($marks) '
          'ORDER BY s.sort_order, c.sort_order',
          variables: [for (final id in subjectIds) Variable<String>(id)],
        )
        .get();
    return [
      for (final r in rows)
        ChapterStats(
          chapterId: r.read<String>('id'),
          chapterName: r.read<String>('name'),
          subjectId: r.read<String>('sid'),
          subjectName: r.read<String>('sname'),
          totalQuestions: r.read<int>('total'),
          attemptedQuestions: r.read<int>('attempted'),
          attemptCount: r.read<int>('n'),
          correctCount: r.read<int>('ok'),
        ),
    ];
  }

  Future<List<ConfidenceBreakdown>> confidenceBreakdown() async {
    final rows = await _db
        .customSelect(
          'SELECT confidence AS c, '
          'SUM(CASE WHEN is_correct = 1 THEN 1 ELSE 0 END) AS ok, '
          'SUM(CASE WHEN is_correct = 0 THEN 1 ELSE 0 END) AS bad '
          'FROM question_attempts GROUP BY confidence',
        )
        .get();
    final byCode = {
      for (final r in rows)
        r.read<int>('c'): (r.read<int>('ok'), r.read<int>('bad')),
    };
    return [
      for (final c in Confidence.values)
        ConfidenceBreakdown(
          confidence: c,
          correct: byCode[c.code]?.$1 ?? 0,
          wrong: byCode[c.code]?.$2 ?? 0,
        ),
    ];
  }

  /// 평균 풀이 시간(밀리초). 자리를 비운 것으로 보이는 풀이는 뺀다.
  Future<int?> averageElapsedMs() async {
    final row = await _db
        .customSelect(
          'SELECT AVG(elapsed_ms) AS avg FROM question_attempts '
          'WHERE elapsed_ms > 0 AND elapsed_ms <= 600000',
        )
        .getSingle();
    return row.readNullable<double>('avg')?.round();
  }

  Future<ReviewOverview> reviewOverview(List<String> subjectIds) async {
    final today = _today;
    if (subjectIds.isEmpty) {
      return const ReviewOverview(
        dueToday: 0,
        forecast: [],
        wrongUnresolved: 0,
        unstableCorrect: 0,
        bookmarks: 0,
        trackedItems: 0,
      );
    }
    final marks = List.filled(subjectIds.length, '?').join(',');
    final vars = [for (final id in subjectIds) Variable<String>(id)];
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS tracked, '
          'SUM(CASE WHEN r.due_day <= ? THEN 1 ELSE 0 END) AS due, '
          'SUM(CASE WHEN r.wrong_count > 0 AND NOT (r.last_correct = 1 '
          'AND r.last_confidence = 1) THEN 1 ELSE 0 END) AS wrong, '
          'SUM(CASE WHEN r.last_correct = 1 AND r.last_confidence > 1 '
          'THEN 1 ELSE 0 END) AS unstable '
          'FROM review_items r JOIN questions q ON q.id = r.item_id '
          "WHERE r.item_type = 'question' AND q.is_active = 1 "
          'AND q.subject_id IN ($marks)',
          variables: [Variable<int>(today), ...vars],
        )
        .getSingle();
    final upcoming = await _db
        .customSelect(
          'SELECT r.due_day AS d, COUNT(*) AS n '
          'FROM review_items r JOIN questions q ON q.id = r.item_id '
          "WHERE r.item_type = 'question' AND q.is_active = 1 "
          'AND q.subject_id IN ($marks) AND r.due_day > ? AND r.due_day <= ? '
          'GROUP BY r.due_day',
          variables: [...vars, Variable<int>(today), Variable<int>(today + 7)],
        )
        .get();
    final byDay = {
      for (final r in upcoming) r.read<int>('d'): r.read<int>('n'),
    };
    final bookmarks = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM bookmarks b '
          'JOIN questions q ON q.id = b.question_id '
          'WHERE b.is_deleted = 0 AND q.is_active = 1',
        )
        .getSingle();
    return ReviewOverview(
      dueToday: row.readNullable<int>('due') ?? 0,
      forecast: [
        for (var d = today + 1; d <= today + 7; d++) (d, byDay[d] ?? 0),
      ],
      wrongUnresolved: row.readNullable<int>('wrong') ?? 0,
      unstableCorrect: row.readNullable<int>('unstable') ?? 0,
      bookmarks: bookmarks.read<int>('c'),
      trackedItems: row.read<int>('tracked'),
    );
  }

  /// 오답노트: 한 번이라도 틀린 문항. [unresolvedOnly] 면 아직 해결 못 한 것만.
  Future<List<QuestionListItem>> wrongNotes(
    List<String> subjectIds, {
    bool unresolvedOnly = false,
  }) => _questionList(
    subjectIds,
    where:
        'r.wrong_count > 0'
        '${unresolvedOnly ? ' AND NOT (r.last_correct = 1 AND r.last_confidence = 1)' : ''}',
    orderBy: 'r.last_reviewed_at DESC, q.id',
  );

  /// 맞혔지만 찍었거나 헷갈린 문항(불안정한 정답).
  Future<List<QuestionListItem>> unstableCorrect(List<String> subjectIds) =>
      _questionList(
        subjectIds,
        where: 'r.last_correct = 1 AND r.last_confidence > 1',
        orderBy: 'r.last_reviewed_at DESC, q.id',
      );

  Future<List<QuestionListItem>> bookmarked() => _questionList(
    null,
    where: 'b.question_id IS NOT NULL',
    orderBy: 'b.created_at DESC, q.id',
  );

  // ── 내부 ──

  Future<List<QuestionListItem>> _questionList(
    List<String>? subjectIds, {
    required String where,
    required String orderBy,
  }) async {
    if (subjectIds != null && subjectIds.isEmpty) return const [];
    final subjectFilter = subjectIds == null
        ? ''
        : ' AND q.subject_id IN (${List.filled(subjectIds.length, '?').join(',')})';
    final rows = await _db
        .customSelect(
          'SELECT q.id AS id, q.stem AS stem, q.year AS year, '
          'q.is_sample AS sample, s.name AS sname, c.name AS cname, '
          'r.wrong_count AS wrong, r.reps AS reps, r.last_correct AS ok, '
          'r.last_confidence AS conf, r.due_day AS due, '
          'r.last_review_day AS last, '
          'CASE WHEN b.question_id IS NULL THEN 0 ELSE 1 END AS marked '
          'FROM questions q '
          'JOIN subjects s ON s.id = q.subject_id '
          'LEFT JOIN chapters c ON c.id = q.chapter_id '
          "LEFT JOIN review_items r ON r.item_type = 'question' AND r.item_id = q.id "
          'LEFT JOIN bookmarks b ON b.question_id = q.id AND b.is_deleted = 0 '
          'WHERE q.is_active = 1 AND $where$subjectFilter '
          'ORDER BY $orderBy',
          variables: [
            if (subjectIds != null)
              for (final id in subjectIds) Variable<String>(id),
          ],
        )
        .get();
    return [
      for (final r in rows)
        QuestionListItem(
          questionId: r.read<String>('id'),
          stem: r.read<String>('stem'),
          subjectName: r.read<String>('sname'),
          chapterName: r.readNullable<String>('cname'),
          year: r.read<int>('year'),
          isSample: r.read<bool>('sample'),
          wrongCount: r.readNullable<int>('wrong') ?? 0,
          reps: r.readNullable<int>('reps') ?? 0,
          lastCorrect: r.readNullable<bool>('ok'),
          lastConfidence: switch (r.readNullable<int>('conf')) {
            final int code => Confidence.fromCode(code),
            null => null,
          },
          dueDay: r.readNullable<int>('due'),
          lastReviewDay: r.readNullable<int>('last'),
          isBookmarked: r.read<bool>('marked'),
        ),
    ];
  }

  /// 오늘(아직 안 했으면 어제)까지 이어진 연속 학습일 수.
  Future<int> _streak(int today) async {
    final rows = await _db
        .customSelect(
          'SELECT DISTINCT study_day AS d FROM question_attempts '
          'WHERE study_day <= ? ORDER BY study_day DESC LIMIT 400',
          variables: [Variable<int>(today)],
        )
        .get();
    final days = [for (final r in rows) r.read<int>('d')];
    if (days.isEmpty || days.first < today - 1) return 0;
    var streak = 1;
    for (var i = 1; i < days.length; i++) {
      if (days[i] == days[i - 1] - 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
}
