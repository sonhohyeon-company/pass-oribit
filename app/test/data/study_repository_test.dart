import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/core/clock.dart';
import 'package:pass_orbit/data/content/content_importer.dart';
import 'package:pass_orbit/data/db/database.dart';
import 'package:pass_orbit/data/repositories/goal_repository.dart';
import 'package:pass_orbit/domain/models.dart';

import '../support/test_bundle.dart';
import '../support/test_env.dart';

void main() {
  late TestEnv env;

  setUp(() async => env = await TestEnv.create());
  tearDown(() => env.dispose());

  group('콘텐츠 가져오기', () {
    test('번들의 모든 표를 채운다', () async {
      expect((await env.content.examTypes()).length, 2);
      expect((await env.content.subjects()).map((s) => s.name), [
        '행정법총론',
        '행정학개론',
      ]);
      expect((await env.content.subjects(activeOnly: false)).length, 3);
      expect((await env.content.chapters('sub-law')).length, 2);

      final info = await env.content.contentInfo();
      expect(info.version, 'test-1');
      expect(info.containsSample, isTrue);
      expect(info.questionCount, 20);

      final q = (await env.content.question('sub-law-q01'))!;
      expect(q.choices.map((c) => c.idx), [1, 2, 3, 4]);
      expect(q.explanation!.reviewStatus, 'unreviewed');
      expect(q.question.isSample, isTrue);
      expect(q.source.sourceType, 'sample');
      expect(q.sourceLine, '2026 · 행정법총론 · admin-law 단원 1');

      final version = (await env.content.examVersions()).single;
      expect(version.totalQuestions, 100);
      expect(version.targetMsPerQuestion, 66000);
      expect(
        (await env.content.examSessions('exam-national'))
            .single
            .writtenExamDate,
        '2027-03-27',
      );
    });

    test('같은 버전은 다시 가져오지 않는다', () async {
      final result = await ContentImporter(env.db)
          .importBundle(buildTestBundle());
      expect(result.imported, isFalse);
    });

    test('새 번들에서 빠진 문항은 비활성화하고 풀이 기록은 지키며, 바뀐 내용은 갱신한다', () async {
      await env.solve('sub-law-q10');
      final bundle = buildTestBundle(version: 'test-2');
      final questions = (bundle['questions'] as List)
          .cast<Map<String, dynamic>>();
      questions.removeWhere((q) => q['id'] == 'sub-law-q10');
      final first = questions.firstWhere((q) => q['id'] == 'sub-law-q01');
      first['stem'] = '수정된 문항';
      (first['choices'] as List).removeLast();

      final result = await ContentImporter(env.db).importBundle(bundle);
      expect(result.imported, isTrue);
      expect((await env.content.contentInfo()).questionCount, 19);

      final removed = (await env.content.question('sub-law-q10'))!;
      expect(removed.question.isActive, isFalse);
      expect(removed.choices.length, 4, reason: '비활성 문항의 선지는 이력 조회를 위해 남긴다');
      expect((await env.study.history('sub-law-q10')).length, 1);
      expect(await env.study.reviewItem('sub-law-q10'), isNotNull);

      final updated = (await env.content.question('sub-law-q01'))!;
      expect(updated.question.stem, '수정된 문항');
      expect(updated.choices.length, 3);
      expect(updated.question.choiceCount, 3);
    });

    test('지원하지 않는 형식은 거부한다', () async {
      final bundle = buildTestBundle()..['schema_version'] = 2;
      expect(
        () => ContentImporter(env.db).importBundle(bundle),
        throwsFormatException,
      );
    });
  });

  group('풀이 기록', () {
    test('처음 푼 문항을 확실히 맞히면 2일 뒤 복습으로 잡힌다', () async {
      final result = await env.solve('sub-law-q01');
      expect(result.isCorrect, isTrue);
      expect(result.rating, Rating.good);
      expect(result.outcome, AttemptOutcome.solid);
      expect(result.wasFirstAttempt, isTrue);
      expect(result.scheduledDays, 2);
      expect(result.dueDay, env.today + 2);

      final item = (await env.study.reviewItem('sub-law-q01'))!;
      expect(item.dueDay, env.today + 2);
      expect(item.reps, 1);
      expect(item.wrongCount, 0);
      expect(item.consecutiveCorrect, 1);
      expect(item.lastCorrect, isTrue);
      expect(item.lastConfidence, Confidence.sure.code);
      expect(item.dirty, isTrue);

      final attempt = (await env.study.history('sub-law-q01')).single;
      expect(attempt.isCorrect, isTrue);
      expect(attempt.wasFirstAttempt, isTrue);
      expect(attempt.wasDue, isFalse);
      expect(attempt.studyDay, env.today);
      expect(attempt.rating, Rating.good.code);

      final log = (await env.db.select(env.db.reviewLogs).get()).single;
      expect(log.attemptId, attempt.id);
      expect(log.stabilityBefore, isNull);
      expect(log.retrievabilityBefore, isNull);
      expect(log.stabilityAfter, item.stability);
      expect(log.scheduledDays, 2);
      expect(log.desiredRetention, 0.90);
    });

    test('틀리면 다음 날 복습으로 잡히고 오답 횟수가 늘어난다', () async {
      final result = await env.solve('sub-law-q01', correct: false);
      expect(result.isCorrect, isFalse);
      expect(result.rating, Rating.again);
      expect(result.outcome, AttemptOutcome.misconception);
      expect(result.dueDay, env.today + 1);
      expect((await env.study.reviewItem('sub-law-q01'))!.wrongCount, 1);
    });

    test('"모르겠어요"로 넘기면 선택 없이 오답 처리된다', () async {
      final result = await env.study.recordAttempt(
        questionId: 'sub-law-q01',
        selectedIdx: null,
        confidence: Confidence.noIdea,
        elapsedMs: 3000,
      );
      expect(result.isCorrect, isFalse);
      expect(result.outcome, AttemptOutcome.wrong);
      final attempt = (await env.study.history('sub-law-q01')).single;
      expect(attempt.selectedIdx, isNull);
    });

    test('찍어서 맞힌 문제는 정답으로 기록하되 학습 완료로 치지 않는다', () async {
      final result = await env.solve(
        'sub-law-q01',
        confidence: Confidence.guess,
      );
      expect(result.isCorrect, isTrue);
      expect(result.outcome, AttemptOutcome.luckyGuess);
      expect(result.outcome.countsAsLearned, isFalse);
      expect(result.rating, Rating.again);
      expect(result.dueDay, env.today + 1);
      final item = (await env.study.reviewItem('sub-law-q01'))!;
      expect(item.wrongCount, 0);
      expect(item.lastCorrect, isTrue);
    });

    test('예정일에 다시 풀면 복습으로 기록되고 간격이 늘어난다', () async {
      await env.solve('sub-law-q01');
      env.clock.advance(const Duration(days: 2));
      final second = await env.solve('sub-law-q01');
      expect(second.wasFirstAttempt, isFalse);
      expect(second.scheduledDays, greaterThan(2));

      final history = await env.study.history('sub-law-q01');
      expect(history.length, 2);
      expect(history.first.wasDue, isTrue, reason: '최근 풀이가 먼저 온다');
      expect(history.last.wasDue, isFalse);

      final logs = await env.db.select(env.db.reviewLogs).get();
      final log = logs.firstWhere((l) => l.attemptId == history.first.id);
      expect(log.elapsedDays, 2);
      expect(log.stabilityBefore, closeTo(2.3065, 1e-9));
      expect(log.retrievabilityBefore, closeTo(0.9095, 1e-3));
    });

    test('예정일 전에 미리 풀면 복습 진도로 세지 않는다', () async {
      await env.solve('sub-law-q01');
      env.clock.advance(const Duration(days: 1));
      await env.solve('sub-law-q01');
      expect((await env.study.history('sub-law-q01')).first.wasDue, isFalse);
    });

    test('세션 집계가 풀이마다 갱신된다', () async {
      final sessionId = await env.study.startSession(
        mode: SessionMode.subject,
        title: '행정법총론',
        questionCount: 3,
      );
      await env.solve('sub-law-q01', sessionId: sessionId, elapsedMs: 10000);
      await env.solve(
        'sub-law-q02',
        sessionId: sessionId,
        correct: false,
        elapsedMs: 20000,
      );
      await env.study.finishSession(sessionId);

      final session = (await env.db.select(env.db.studySessions).get()).single;
      expect(session.answeredCount, 2);
      expect(session.correctCount, 1);
      expect(session.totalElapsedMs, 30000);
      expect(session.endedAt, isNotNull);
      expect(session.mode, 'subject');
    });

    test('비정상적으로 긴 풀이 시간은 상한으로 잘라 기록한다', () async {
      final result = await env.solve('sub-law-q01', elapsedMs: 5 * 3600 * 1000);
      expect(result.elapsedMs, 30 * 60 * 1000);
      expect(result.rating, Rating.good, reason: '신뢰할 수 없는 시간은 등급에 반영하지 않는다');
    });

    test('잘못된 입력은 거부하고 아무것도 기록하지 않는다', () async {
      await expectLater(
        env.study.recordAttempt(
          questionId: 'no-such',
          selectedIdx: 1,
          confidence: Confidence.sure,
          elapsedMs: 1,
        ),
        throwsArgumentError,
      );
      await expectLater(
        env.study.recordAttempt(
          questionId: 'sub-law-q01',
          selectedIdx: 5,
          confidence: Confidence.sure,
          elapsedMs: 1,
        ),
        throwsArgumentError,
      );
      expect(await env.db.select(env.db.questionAttempts).get(), isEmpty);
      expect(await env.db.select(env.db.reviewItems).get(), isEmpty);
    });

    test('시험이 임박하면 목표 유지율이 올라간다', () async {
      final goal = (await env.goals.get())!;
      await env.goals.save(goal.copyWith(examDay: env.today + 10));
      await env.solve('sub-law-q01');
      final log = (await env.db.select(env.db.reviewLogs).get()).single;
      expect(log.desiredRetention, 0.94);
    });

    test('같은 풀이 순서는 언제나 같은 복습 일정을 만든다 (재현성)', () async {
      Future<List<String>> run() async {
        final e = await TestEnv.create();
        final script = [
          ('sub-law-q01', true, Confidence.sure, 30000, 0),
          ('sub-pa-q01', false, Confidence.unsure, 70000, 0),
          ('sub-law-q02', true, Confidence.guess, 15000, 0),
          ('sub-pa-q01', true, Confidence.unsure, 60000, 1),
          ('sub-law-q01', true, Confidence.sure, 80000, 1),
          ('sub-law-q02', false, Confidence.sure, 50000, 3),
          ('sub-law-q02', true, Confidence.sure, 20000, 0),
          ('sub-pa-q01', true, Confidence.sure, 45000, 6),
        ];
        for (final (id, correct, confidence, ms, gapDays) in script) {
          e.clock.advance(Duration(days: gapDays));
          await e.solve(
            id,
            correct: correct,
            confidence: confidence,
            elapsedMs: ms,
          );
        }
        final items = await e.db.select(e.db.reviewItems).get();
        final logs = await e.db.select(e.db.reviewLogs).get();
        await e.dispose();
        return [
          for (final i in items) i.toJson().toString(),
          for (final l in logs) l.toJson().toString(),
        ];
      }

      final a = await run();
      final b = await run();
      expect(a, b);
      expect(a.length, 3 + 8);
    });
  });

  group('북마크·신고·초기화', () {
    test('북마크를 켜고 끌 수 있다', () async {
      expect(await env.study.isBookmarked('sub-law-q01'), isFalse);
      expect(await env.study.toggleBookmark('sub-law-q01'), isTrue);
      expect(await env.study.isBookmarked('sub-law-q01'), isTrue);
      expect(await env.plans.bookmarkedIds(), ['sub-law-q01']);

      expect(await env.study.toggleBookmark('sub-law-q01'), isFalse);
      expect(await env.study.isBookmarked('sub-law-q01'), isFalse);
      expect(await env.plans.bookmarkedIds(), isEmpty);
      final row = (await env.db.select(env.db.bookmarks).get()).single;
      expect(row.isDeleted, isTrue, reason: '동기화를 위해 행은 남긴다');

      expect(await env.study.toggleBookmark('sub-law-q01'), isTrue);
    });

    test('오류 신고를 저장하고 입력을 검증한다', () async {
      await env.study.reportContent(
        questionId: 'sub-law-q01',
        reportType: 'wrong_answer',
        message: '  정답이 2번 같습니다.  ',
      );
      final report = (await env.db.select(env.db.contentReports).get()).single;
      expect(report.message, '정답이 2번 같습니다.');
      expect(report.dirty, isTrue);

      expect(
        () => env.study.reportContent(
          questionId: 'sub-law-q01',
          reportType: 'nope',
          message: '',
        ),
        throwsArgumentError,
      );
      expect(
        () => env.study.reportContent(
          questionId: 'sub-law-q01',
          reportType: 'other',
          message: 'x' * 1001,
        ),
        throwsArgumentError,
      );
    });

    test('학습 기록 초기화는 목표와 콘텐츠를 남긴다', () async {
      await env.solve('sub-law-q01');
      await env.study.toggleBookmark('sub-law-q02');
      await env.plans.today();
      await env.study.resetLearningData();

      expect(await env.db.select(env.db.questionAttempts).get(), isEmpty);
      expect(await env.db.select(env.db.reviewItems).get(), isEmpty);
      expect(await env.db.select(env.db.reviewLogs).get(), isEmpty);
      expect(await env.db.select(env.db.bookmarks).get(), isEmpty);
      expect(await env.goals.get(), isNotNull);
      expect((await env.content.contentInfo()).questionCount, 20);
    });
  });

  group('학습 목표', () {
    test('저장한 목표를 그대로 읽는다', () async {
      final goal = (await env.goals.get())!;
      expect(goal.examTypeId, 'exam-national');
      expect(goal.subjectIds, ['sub-law', 'sub-pa']);
      expect(goal.dailyMinutes, 30);
      expect(goal.level, StudyLevel.basic);
      expect(goal.examDay, StudyCalendar.epochDay(DateTime(2027, 3, 27)));
      expect(goal.onboardedAt, isNotNull);
    });

    test('수정해도 온보딩 시각은 유지된다', () async {
      final before = (await env.goals.get())!;
      env.clock.advance(const Duration(days: 3));
      await env.goals.save(before.copyWith(dailyMinutes: 90));
      final after = (await env.goals.get())!;
      expect(after.dailyMinutes, 90);
      expect(after.onboardedAt, before.onboardedAt);
    });

    test('잘못된 목표는 저장하지 않는다', () async {
      final goal = (await env.goals.get())!;
      expect(
        () => GoalRepository.validate(goal.copyWith(subjectIds: [])),
        throwsArgumentError,
      );
      expect(
        () => GoalRepository.validate(goal.copyWith(dailyMinutes: 5)),
        throwsArgumentError,
      );
      expect(
        () => GoalRepository.validate(goal.copyWith(targetScore: 101)),
        throwsArgumentError,
      );
      expect(
        () => GoalRepository.validate(goal.copyWith(examTypeId: '')),
        throwsArgumentError,
      );
    });

    test('설정 값을 저장하고 지울 수 있다', () async {
      await env.db.setSetting(SettingKeys.themeMode, 'dark');
      expect(await env.db.getSetting(SettingKeys.themeMode), 'dark');
      await env.db.setSetting(SettingKeys.themeMode, 'light');
      expect(await env.db.getSetting(SettingKeys.themeMode), 'light');
      await env.db.removeSetting(SettingKeys.themeMode);
      expect(await env.db.getSetting(SettingKeys.themeMode), isNull);
    });
  });
}
