import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/domain/models.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;
  const both = ['sub-law', 'sub-pa'];

  setUp(() async => env = await TestEnv.create());
  tearDown(() => env.dispose());

  group('홈 요약', () {
    test('기록이 없으면 모두 0이고 최근 7일은 빈 날로 채운다', () async {
      final s = await env.stats.homeSummary();
      expect(s.streakDays, 0);
      expect(s.todayAttempts, 0);
      expect(s.totalAttempts, 0);
      expect(s.recentDays.length, 7);
      expect(s.recentDays.last.studyDay, env.today);
      expect(s.recentDays.first.studyDay, env.today - 6);
      expect(s.recentDays.every((d) => d.attemptCount == 0), isTrue);
    });

    test('오늘 푼 양과 정답 수, 학습 시간을 집계한다', () async {
      await env.solve('sub-law-q01', elapsedMs: 60000);
      await env.solve('sub-law-q02', correct: false, elapsedMs: 30000);
      final s = await env.stats.homeSummary();
      expect(s.todayAttempts, 2);
      expect(s.todayCorrect, 1);
      expect(s.todayElapsedMs, 90000);
      expect(s.recentDays.last.minutes, 2);
      expect(s.streakDays, 1);
    });

    test('연속 학습일은 하루라도 거르면 끊긴다', () async {
      await env.solve('sub-law-q01');
      env.clock.advance(const Duration(days: 1));
      await env.solve('sub-law-q02');
      env.clock.advance(const Duration(days: 1));
      await env.solve('sub-law-q03');
      expect((await env.stats.homeSummary()).streakDays, 3);

      // 다음 날 아직 안 풀었어도 어제까지의 기록은 이어진 것으로 보여 준다.
      env.clock.advance(const Duration(days: 1));
      expect((await env.stats.homeSummary()).streakDays, 3);

      // 하루를 통째로 거르면 끊긴다.
      env.clock.advance(const Duration(days: 1));
      expect((await env.stats.homeSummary()).streakDays, 0);
      await env.solve('sub-law-q04');
      expect((await env.stats.homeSummary()).streakDays, 1);
    });

    test('자정을 넘겨 새벽에 푼 것은 전날 학습으로 센다', () async {
      env.clock.current = DateTime(2026, 12, 4, 1, 30);
      await env.solve('sub-law-q01');
      env.clock.current = DateTime(2026, 12, 4, 9);
      final s = await env.stats.homeSummary();
      expect(s.todayAttempts, 0);
      expect(s.recentDays[5].attemptCount, 1);
      expect(s.streakDays, 1);
    });
  });

  group('과목·단원 통계', () {
    test('학습률, 정답률, 학습 완료 수, 추정 기억 유지도를 구분해서 계산한다', () async {
      await env.solve('sub-law-q01'); // 확실히 정답
      await env.solve('sub-law-q02', confidence: Confidence.guess); // 찍어서 정답
      await env.solve('sub-law-q03', correct: false); // 오답
      await env.solve('sub-law-q03', correct: false); // 같은 문항 또 오답

      final stats = await env.stats.subjectStats(both);
      expect(stats.map((s) => s.subject.name), ['행정법총론', '행정학개론']);

      final law = stats.first;
      expect(law.totalQuestions, 10);
      expect(law.attemptedQuestions, 3);
      expect(law.coverage, closeTo(0.3, 1e-9));
      expect(law.attemptCount, 4);
      expect(law.correctCount, 2);
      expect(law.accuracy, closeTo(0.5, 1e-9));
      expect(law.learnedQuestions, 1, reason: '찍어서 맞힌 것은 학습 완료가 아니다');
      expect(law.averageRetention, closeTo(1.0, 1e-9), reason: '방금 풀었으므로');

      final pa = stats.last;
      expect(pa.attemptedQuestions, 0);
      expect(pa.accuracy, isNull);
      expect(pa.averageRetention, isNull);
    });

    test('추정 기억 유지도는 시간이 지나면 떨어진다', () async {
      await env.solve('sub-law-q01');
      env.clock.advance(const Duration(days: 30));
      final law = (await env.stats.subjectStats(both)).first;
      expect(law.averageRetention, lessThan(0.9));
      expect(law.averageRetention, greaterThan(0.3));
    });

    test('단원별로 풀이 수와 정답 수를 나눈다', () async {
      await env.solve('sub-law-q01');
      await env.solve('sub-law-q06', correct: false);
      await env.solve('sub-law-q07', correct: false);

      final chapters = await env.stats.chapterStats(both);
      expect(chapters.length, 4);
      final ch1 = chapters.firstWhere((c) => c.chapterId == 'sub-law-ch1');
      final ch2 = chapters.firstWhere((c) => c.chapterId == 'sub-law-ch2');
      expect(ch1.totalQuestions, 5);
      expect(ch1.attemptedQuestions, 1);
      expect(ch1.accuracy, 1.0);
      expect(ch2.attemptCount, 2);
      expect(ch2.accuracy, 0.0);
      expect(ch2.coverage, closeTo(0.4, 1e-9));
      expect(
        chapters.firstWhere((c) => c.chapterId == 'sub-pa-ch1').accuracy,
        isNull,
      );
    });

    test('확신도별 정오답 분포와 평균 풀이 시간', () async {
      await env.solve('sub-law-q01', elapsedMs: 20000);
      await env.solve('sub-law-q02', correct: false, elapsedMs: 40000);
      await env.solve(
        'sub-law-q03',
        confidence: Confidence.guess,
        elapsedMs: 60000,
      );

      final breakdown = await env.stats.confidenceBreakdown();
      expect(breakdown.length, 4);
      final sure = breakdown.firstWhere((b) => b.confidence == Confidence.sure);
      expect((sure.correct, sure.wrong, sure.total), (1, 1, 2));
      final guess = breakdown.firstWhere(
        (b) => b.confidence == Confidence.guess,
      );
      expect((guess.correct, guess.wrong), (1, 0));
      expect(
        breakdown.firstWhere((b) => b.confidence == Confidence.noIdea).total,
        0,
      );
      expect(await env.stats.averageElapsedMs(), 40000);
    });

    test('풀이가 없으면 평균 풀이 시간은 없다', () async {
      expect(await env.stats.averageElapsedMs(), isNull);
    });
  });

  group('복습 현황과 목록', () {
    test('오늘 복습, 예정, 미해결 오답, 불안정한 정답을 센다', () async {
      await env.solve('sub-law-q01'); // 2일 뒤
      await env.solve('sub-law-q02', correct: false); // 내일
      await env.solve('sub-pa-q01', confidence: Confidence.unsure); // 내일
      await env.study.toggleBookmark('sub-pa-q05');

      var overview = await env.stats.reviewOverview(both);
      expect(overview.dueToday, 0);
      expect(overview.trackedItems, 3);
      expect(overview.wrongUnresolved, 1);
      expect(overview.unstableCorrect, 1);
      expect(overview.bookmarks, 1);
      expect(overview.forecast.length, 7);
      expect(overview.forecast[0], (env.today + 1, 2));
      expect(overview.forecast[1], (env.today + 2, 1));
      expect(overview.forecast[2].$2, 0);

      env.clock.advance(const Duration(days: 1));
      overview = await env.stats.reviewOverview(both);
      expect(overview.dueToday, 2);

      expect((await env.stats.reviewOverview(const [])).dueToday, 0);
    });

    test('오답노트는 틀린 적 있는 문항을 최근 순으로 보여 준다', () async {
      await env.solve('sub-law-q01', correct: false);
      env.clock.advance(const Duration(minutes: 1));
      await env.solve('sub-pa-q02', correct: false);
      env.clock.advance(const Duration(days: 1));
      await env.solve('sub-law-q01'); // 확실히 맞혀 해결

      final all = await env.stats.wrongNotes(both);
      expect(all.map((e) => e.questionId), ['sub-law-q01', 'sub-pa-q02']);
      expect(all.first.isResolved, isTrue);
      expect(all.first.wrongCount, 1);
      expect(all.first.reps, 2);
      expect(all.first.subjectName, '행정법총론');
      expect(all.first.isSample, isTrue);
      expect(all.last.isResolved, isFalse);
      expect(all.last.lastConfidence, Confidence.sure);

      final open = await env.stats.wrongNotes(both, unresolvedOnly: true);
      expect(open.map((e) => e.questionId), ['sub-pa-q02']);
      expect(await env.stats.wrongNotes(const []), isEmpty);
    });

    test('찍었거나 헷갈린 정답은 따로 모아 준다', () async {
      await env.solve('sub-law-q01');
      await env.solve('sub-law-q02', confidence: Confidence.guess);
      await env.solve('sub-law-q03', confidence: Confidence.unsure);
      final list = await env.stats.unstableCorrect(both);
      expect(list.map((e) => e.questionId).toSet(), {
        'sub-law-q02',
        'sub-law-q03',
      });
    });

    test('북마크 목록은 풀지 않은 문항도 포함한다', () async {
      await env.study.toggleBookmark('sub-pa-q05');
      env.clock.advance(const Duration(minutes: 1));
      await env.study.toggleBookmark('sub-law-q01');
      await env.solve('sub-law-q01', correct: false);

      final list = await env.stats.bookmarked();
      expect(list.map((e) => e.questionId), ['sub-law-q01', 'sub-pa-q05']);
      expect(list.first.isBookmarked, isTrue);
      expect(list.first.wrongCount, 1);
      expect(list.last.reps, 0);
      expect(list.last.lastCorrect, isNull);
      expect(list.last.dueDay, isNull);
    });
  });
}
