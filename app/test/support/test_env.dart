import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:pass_orbit/core/clock.dart';
import 'package:pass_orbit/data/content/content_importer.dart';
import 'package:pass_orbit/data/db/database.dart';
import 'package:pass_orbit/data/models.dart';
import 'package:pass_orbit/data/repositories/content_repository.dart';
import 'package:pass_orbit/data/repositories/goal_repository.dart';
import 'package:pass_orbit/data/repositories/plan_repository.dart';
import 'package:pass_orbit/data/repositories/stats_repository.dart';
import 'package:pass_orbit/data/repositories/study_repository.dart';
import 'package:pass_orbit/domain/models.dart';

import 'test_bundle.dart';

/// 인메모리 DB와 고정 시계로 구성한 테스트 환경.
class TestEnv {
  TestEnv._(this.db, this.clock, this.idPrefix) {
    content = ContentRepository(db);
    goals = GoalRepository(db, clock);
    study = StudyRepository(
      db: db,
      clock: clock,
      newId: nextId,
      goals: goals,
      content: content,
    );
    plans = PlanRepository(db: db, clock: clock, goals: goals);
    stats = StatsRepository(db, clock);
  }

  /// 2026-12-03(목) 오전 10시에서 시작한다.
  static Future<TestEnv> create({
    int questionsPerChapter = 5,
    bool withGoal = true,
    int dailyMinutes = 30,
    StudyLevel level = StudyLevel.basic,
    Map<String, dynamic>? bundle,
    String idPrefix = 'id',
  }) async {
    // 테스트마다 별도의 인메모리 DB를 쓰므로 다중 인스턴스 경고는 끈다.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final env = TestEnv._(
      AppDatabase(NativeDatabase.memory()),
      FixedClock(DateTime(2026, 12, 3, 10)),
      idPrefix,
    );
    await ContentImporter(env.db).importBundle(
      bundle ?? buildTestBundle(questionsPerChapter: questionsPerChapter),
    );
    if (withGoal) {
      await env.goals.save(
        StudyGoal(
          examTypeId: 'exam-national',
          examDay: StudyCalendar.epochDay(DateTime(2027, 3, 27)),
          subjectIds: const ['sub-law', 'sub-pa'],
          dailyMinutes: dailyMinutes,
          targetScore: 85,
          level: level,
        ),
      );
    }
    return env;
  }

  final AppDatabase db;
  final FixedClock clock;
  late final ContentRepository content;
  late final GoalRepository goals;
  late final StudyRepository study;
  late final PlanRepository plans;
  late final StatsRepository stats;

  /// 기기마다 다른 id 가 나오도록 붙이는 접두어(여러 기기를 흉내 낼 때 쓴다).
  final String idPrefix;

  int _seq = 0;
  String nextId() => '$idPrefix-${(++_seq).toString().padLeft(5, '0')}';

  int get today => StudyCalendar.studyDay(clock.now());

  /// 문항의 정답 번호.
  Future<int> answerOf(String questionId) async =>
      (await content.question(questionId))!.question.answerIdx;

  /// 정답 또는 오답으로 한 문항을 푼다.
  Future<AttemptResult> solve(
    String questionId, {
    bool correct = true,
    Confidence confidence = Confidence.sure,
    int elapsedMs = 50000,
    String? sessionId,
  }) async {
    final answer = await answerOf(questionId);
    return study.recordAttempt(
      questionId: questionId,
      selectedIdx: correct ? answer : answer % 4 + 1,
      confidence: confidence,
      elapsedMs: elapsedMs,
      sessionId: sessionId,
    );
  }

  Future<void> dispose() => db.close();
}
