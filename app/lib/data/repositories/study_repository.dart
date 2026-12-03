import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../domain/exam_config.dart';
import '../../domain/models.dart';
import '../../domain/srs/review_engine.dart';
import '../db/database.dart';
import '../models.dart';
import 'content_repository.dart';
import 'goal_repository.dart';

typedef IdGenerator = String Function();

/// 풀이 기록과 복습 상태를 다루는 저장소.
///
/// 한 번의 풀이는 `question_attempts` + `review_logs` + `review_items` 세 테이블에
/// 하나의 트랜잭션으로 기록된다. id 는 기기에서 만들기 때문에 서버에 여러 번 올려도
/// 중복되지 않는다.
class StudyRepository {
  StudyRepository({
    required this._db,
    required this._clock,
    required this._newId,
    required this._goals,
    required this._content,
    this._engine = const ReviewEngine(),
  });

  static const itemTypeQuestion = 'question';

  /// 시험 구성을 알 수 없을 때 쓰는 문항당 목표 시간.
  static const fallbackTargetMs = 60000;

  /// 풀이 시간 기록 상한. 앱을 켜 둔 채 자리를 비운 경우를 걸러낸다.
  static const maxElapsedMs = 30 * 60 * 1000;

  final AppDatabase _db;
  final Clock _clock;
  final IdGenerator _newId;
  final GoalRepository _goals;
  final ContentRepository _content;
  final ReviewEngine _engine;

  ReviewEngine get engine => _engine;

  // ── 세션 ──

  Future<String> startSession({
    required SessionMode mode,
    required String title,
    required int questionCount,
  }) async {
    final id = _newId();
    final now = _nowMs();
    await _db
        .into(_db.studySessions)
        .insert(
          StudySessionsCompanion.insert(
            id: id,
            mode: mode.code,
            title: title,
            startedAt: now,
            questionCount: questionCount,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> finishSession(String sessionId) async {
    final now = _nowMs();
    await (_db.update(
      _db.studySessions,
    )..where((t) => t.id.equals(sessionId))).write(
      StudySessionsCompanion(
        endedAt: Value(now),
        updatedAt: Value(now),
        dirty: const Value(true),
      ),
    );
  }

  // ── 풀이 기록 ──

  /// 풀이 한 건을 채점·기록하고 다음 복습 일정을 갱신한다.
  ///
  /// [selectedIdx] 가 null 이면 "모르겠어요"로 넘긴 것으로 보고 오답 처리한다.
  Future<AttemptResult> recordAttempt({
    required String questionId,
    required int? selectedIdx,
    required Confidence confidence,
    required int elapsedMs,
    String? sessionId,
  }) async {
    final goal = await _goals.get();
    final targetMs = await _targetMs(goal);

    return _db.transaction(() async {
      final question = await (_db.select(
        _db.questions,
      )..where((t) => t.id.equals(questionId))).getSingleOrNull();
      if (question == null) {
        throw ArgumentError.value(questionId, 'questionId', '존재하지 않는 문항입니다.');
      }
      if (selectedIdx != null &&
          (selectedIdx < 1 || selectedIdx > question.choiceCount)) {
        throw ArgumentError.value(
          selectedIdx,
          'selectedIdx',
          '선지 번호가 범위를 벗어났습니다.',
        );
      }

      final now = _clock.now();
      final nowMs = now.toUtc().millisecondsSinceEpoch;
      final today = StudyCalendar.studyDay(now);
      final examDay = goal?.examDay;
      final daysToExam = examDay == null
          ? null
          : examDay - StudyCalendar.epochDay(now);
      final elapsed = elapsedMs.clamp(0, maxElapsedMs);
      final isCorrect =
          selectedIdx != null && selectedIdx == question.answerIdx;

      final existing =
          await (_db.select(_db.reviewItems)..where(
                (t) =>
                    t.itemType.equals(itemTypeQuestion) &
                    t.itemId.equals(questionId),
              ))
              .getSingleOrNull();
      final previous = existing == null ? null : _toState(existing);

      final outcome = _engine.review(
        previous,
        ReviewInput(
          correct: isCorrect,
          confidence: confidence,
          elapsedMs: elapsed,
          targetMs: targetMs,
          today: today,
          daysToExam: daysToExam,
        ),
      );
      final next = outcome.state;
      final attemptId = _newId();

      await _db
          .into(_db.questionAttempts)
          .insert(
            QuestionAttemptsCompanion.insert(
              id: attemptId,
              sessionId: Value(sessionId),
              questionId: questionId,
              selectedIdx: Value(selectedIdx),
              isCorrect: isCorrect,
              confidence: confidence.code,
              elapsedMs: elapsed,
              rating: outcome.rating.code,
              attemptedAt: nowMs,
              studyDay: today,
              wasFirstAttempt: existing == null,
              wasDue: existing != null && existing.dueDay <= today,
            ),
          );

      await _db
          .into(_db.reviewLogs)
          .insert(
            ReviewLogsCompanion.insert(
              id: _newId(),
              itemType: itemTypeQuestion,
              itemId: questionId,
              attemptId: attemptId,
              rating: outcome.rating.code,
              elapsedDays: outcome.elapsedDays,
              scheduledDays: outcome.scheduledDays,
              stabilityBefore: Value(previous?.stability),
              difficultyBefore: Value(previous?.difficulty),
              stabilityAfter: next.stability,
              difficultyAfter: next.difficulty,
              retrievabilityBefore: Value(outcome.retrievabilityBefore),
              desiredRetention: outcome.desiredRetention,
              reviewedAt: nowMs,
              studyDay: today,
            ),
          );

      await _db
          .into(_db.reviewItems)
          .insertOnConflictUpdate(
            ReviewItemsCompanion.insert(
              itemType: itemTypeQuestion,
              itemId: questionId,
              stability: next.stability,
              difficulty: next.difficulty,
              dueDay: next.dueDay,
              lastReviewDay: next.lastReviewDay,
              lastReviewedAt: nowMs,
              reps: next.reps,
              lapses: next.lapses,
              wrongCount: next.wrongCount,
              consecutiveCorrect: next.consecutiveCorrect,
              lastRating: next.lastRating.code,
              lastConfidence: confidence.code,
              lastCorrect: isCorrect,
              updatedAt: nowMs,
              dirty: const Value(true),
            ),
          );

      if (sessionId != null) {
        await _db.customUpdate(
          'UPDATE study_sessions SET answered_count = answered_count + 1, '
          'correct_count = correct_count + ?, '
          'total_elapsed_ms = total_elapsed_ms + ?, updated_at = ?, dirty = 1 '
          'WHERE id = ?',
          variables: [
            Variable<int>(isCorrect ? 1 : 0),
            Variable<int>(elapsed),
            Variable<int>(nowMs),
            Variable<String>(sessionId),
          ],
          updates: {_db.studySessions},
        );
      }

      return AttemptResult(
        attemptId: attemptId,
        isCorrect: isCorrect,
        confidence: confidence,
        rating: outcome.rating,
        outcome: AttemptOutcome.of(correct: isCorrect, confidence: confidence),
        scheduledDays: outcome.scheduledDays,
        dueDay: next.dueDay,
        wasFirstAttempt: existing == null,
        elapsedMs: elapsed,
      );
    });
  }

  /// 한 문항의 풀이 이력(최근 풀이부터).
  Future<List<QuestionAttempt>> history(String questionId, {int limit = 20}) =>
      (_db.select(_db.questionAttempts)
            ..where((t) => t.questionId.equals(questionId))
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.attemptedAt,
                mode: OrderingMode.desc,
              ),
              (t) => OrderingTerm(expression: t.rowId, mode: OrderingMode.desc),
            ])
            ..limit(limit))
          .get();

  Future<ReviewItem?> reviewItem(String questionId) =>
      (_db.select(_db.reviewItems)..where(
            (t) =>
                t.itemType.equals(itemTypeQuestion) &
                t.itemId.equals(questionId),
          ))
          .getSingleOrNull();

  // ── 북마크 ──

  Future<bool> isBookmarked(String questionId) async {
    final row = await (_db.select(
      _db.bookmarks,
    )..where((t) => t.questionId.equals(questionId))).getSingleOrNull();
    return row != null && !row.isDeleted;
  }

  /// 북마크를 켜거나 끄고, 바뀐 뒤의 상태를 돌려준다.
  Future<bool> toggleBookmark(String questionId) async {
    final now = _nowMs();
    return _db.transaction(() async {
      final row = await (_db.select(
        _db.bookmarks,
      )..where((t) => t.questionId.equals(questionId))).getSingleOrNull();
      final nowOn = row == null || row.isDeleted;
      await _db
          .into(_db.bookmarks)
          .insertOnConflictUpdate(
            BookmarksCompanion.insert(
              questionId: questionId,
              createdAt: row?.createdAt ?? now,
              isDeleted: Value(!nowOn),
              updatedAt: now,
              dirty: const Value(true),
            ),
          );
      return nowOn;
    });
  }

  // ── 오류 신고 ──

  static const reportTypes = <String, String>{
    'wrong_answer': '정답이 잘못됨',
    'typo': '오탈자·문장 오류',
    'explanation': '해설 오류',
    'law_changed': '법령 개정으로 내용이 달라짐',
    'other': '기타',
  };

  Future<void> reportContent({
    required String questionId,
    required String reportType,
    required String message,
  }) async {
    if (!reportTypes.containsKey(reportType)) {
      throw ArgumentError.value(reportType, 'reportType', '알 수 없는 신고 유형입니다.');
    }
    final trimmed = message.trim();
    if (trimmed.length > 1000) {
      throw ArgumentError('신고 내용은 1000자 이내로 적어 주세요.');
    }
    await _db
        .into(_db.contentReports)
        .insert(
          ContentReportsCompanion.insert(
            id: _newId(),
            questionId: questionId,
            reportType: reportType,
            message: trimmed,
            createdAt: _nowMs(),
          ),
        );
  }

  // ── 초기화 ──

  /// 풀이 기록·복습 일정·북마크를 모두 지운다(목표 설정과 콘텐츠는 유지).
  Future<void> resetLearningData() => _db.transaction(() async {
    await _db.delete(_db.questionAttempts).go();
    await _db.delete(_db.reviewLogs).go();
    await _db.delete(_db.reviewItems).go();
    await _db.delete(_db.studySessions).go();
    await _db.delete(_db.bookmarks).go();
    await _db.delete(_db.dailyPlans).go();
  });

  // ── 내부 ──

  int _nowMs() => _clock.now().toUtc().millisecondsSinceEpoch;

  /// 목표 시험의 구성에서 문항당 목표 시간을 구한다.
  Future<int> _targetMs(StudyGoal? goal) async {
    if (goal == null) return fallbackTargetMs;
    final examDay = goal.examDay;
    final year = examDay == null
        ? _clock.now().year
        : StudyCalendar.dateOf(examDay).year;
    final version = resolveExamVersion(
      await _content.examVersions(),
      examTypeId: goal.examTypeId,
      year: year,
    );
    return version?.targetMsPerQuestion ?? fallbackTargetMs;
  }

  static ReviewState _toState(ReviewItem row) => ReviewState(
    stability: row.stability,
    difficulty: row.difficulty,
    dueDay: row.dueDay,
    lastReviewDay: row.lastReviewDay,
    reps: row.reps,
    lapses: row.lapses,
    wrongCount: row.wrongCount,
    consecutiveCorrect: row.consecutiveCorrect,
    lastRating: Rating.fromCode(row.lastRating),
  );
}
