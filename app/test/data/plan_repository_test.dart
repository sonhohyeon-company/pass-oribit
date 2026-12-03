import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/data/models.dart';
import 'package:pass_orbit/data/repositories/plan_repository.dart';
import 'package:pass_orbit/domain/models.dart';

import '../support/test_env.dart';

void main() {
  late TestEnv env;

  // 하루 30분, 기본 수준(문항당 100초) → 하루 처리량 18문항.
  setUp(() async => env = await TestEnv.create());
  tearDown(() => env.dispose());

  group('오늘의 학습', () {
    test('첫날은 전부 신규 문항이고 과목을 번갈아 단원 순서대로 낸다', () async {
      final plan = await env.plans.today();
      expect(plan.capacity, 18);
      expect(plan.reviewTarget, 0);
      expect(plan.newTarget, 18);
      expect(plan.remaining, 18);
      expect(plan.isComplete, isFalse);
      expect(plan.progress, 0);
      expect(plan.unseenTotal, 20);
      expect(plan.estimatedRemainingMinutes, 30);

      final queue = await env.plans.todayQueue();
      expect(queue.length, 18);
      expect(queue.take(4), [
        'sub-law-q01',
        'sub-pa-q01',
        'sub-law-q02',
        'sub-pa-q02',
      ]);
      expect(queue.last, 'sub-pa-q09');
    });

    test('풀수록 진도가 올라가고 푼 문항은 대기열에서 빠진다', () async {
      await env.plans.today();
      for (final id in ['sub-law-q01', 'sub-pa-q01', 'sub-law-q02']) {
        await env.solve(id);
      }
      final plan = await env.plans.today();
      expect(plan.newTarget, 18, reason: '하루 목표는 중간에 바뀌지 않는다');
      expect(plan.newDone, 3);
      expect(plan.remainingNew, 15);
      expect(plan.totalDone, 3);
      expect(plan.progress, closeTo(3 / 18, 1e-9));

      final queue = await env.plans.todayQueue();
      expect(queue.length, 15);
      expect(queue.take(2), ['sub-law-q03', 'sub-pa-q02']);
      expect(queue, isNot(contains('sub-law-q01')));
    });

    test('같은 문항을 하루에 여러 번 풀어도 진도는 한 번만 센다', () async {
      await env.plans.today();
      await env.solve('sub-law-q01', correct: false);
      await env.solve('sub-law-q01');
      expect((await env.plans.today()).newDone, 1);
    });

    test('다음 날에는 복습이 먼저 오고, 기억이 약한 문항부터 낸다', () async {
      await env.solve('sub-law-q01'); // 확실히 정답 → 2일 뒤
      await env.solve('sub-pa-q01', correct: false); // 오답 → 내일
      await env.solve('sub-law-q02', confidence: Confidence.guess); // 찍음 → 내일
      await env.solve('sub-pa-q02', confidence: Confidence.unsure); // 헷갈림 → 내일

      env.clock.advance(const Duration(days: 1));
      final plan = await env.plans.today();
      expect(plan.dueTotal, 3);
      expect(plan.reviewTarget, 3);
      expect(plan.newTarget, 15);
      expect(plan.deferredReviews, 0);

      final queue = await env.plans.todayQueue();
      expect(queue.length, 18);
      expect(queue.take(3), ['sub-law-q02', 'sub-pa-q01', 'sub-pa-q02']);
      expect(queue[3], 'sub-law-q03');
      expect(queue[4], 'sub-pa-q03');
    });

    test('복습을 끝내면 복습 진도가 올라간다', () async {
      await env.solve('sub-pa-q01', correct: false);
      env.clock.advance(const Duration(days: 1));
      await env.plans.today();
      await env.solve('sub-pa-q01');

      final plan = await env.plans.today();
      expect(plan.reviewDone, 1);
      expect(plan.remainingReview, 0);
      expect(plan.reviewTarget, 1);
      expect(await env.plans.todayQueue(), isNot(contains('sub-pa-q01')));
    });

    test('오늘 분량을 다 풀면 완료 상태가 된다', () async {
      final queue = await env.plans.todayQueue();
      for (final id in queue) {
        await env.solve(id);
      }
      final plan = await env.plans.today();
      expect(plan.isComplete, isTrue);
      expect(plan.progress, 1);
      expect(await env.plans.todayQueue(), isEmpty);
    });

    test('며칠 쉬어 복습이 밀리면 복습 위주로 다시 배분하고 나머지는 미룬다', () async {
      final big = await TestEnv.create(questionsPerChapter: 30); // 120문항
      final ids = await big.plans.practiceQueue(
        const PracticeFilter(subjectIds: ['sub-law', 'sub-pa']),
      );
      for (final id in ids.take(60)) {
        await big.solve(id, correct: false);
      }
      big.clock.advance(const Duration(days: 5));

      final plan = await big.plans.today();
      expect(plan.dueTotal, 60);
      // 풀이 기록이 쌓여 문항당 65초(50초 × 1.3)로 추정 → 하루 27문항.
      expect(plan.secondsPerQuestion, 65);
      expect(plan.capacity, 27);
      expect(plan.reviewTarget, 24, reason: '처리량의 90%');
      expect(plan.newTarget, 3);
      expect(plan.deferredReviews, 36);
      expect((await big.plans.todayQueue()).length, 27);
      await big.dispose();
    });

    test('"가볍게"로 다시 계획하면 남은 분량이 줄어든다', () async {
      await env.plans.today();
      await env.solve('sub-law-q01');
      final light = await env.plans.replan(intensity: PlanIntensity.light);
      expect(light.intensity, PlanIntensity.light);
      expect(light.capacity, 9);
      expect(light.newDone, 1);
      expect(light.newTarget, 9, reason: '이미 푼 1문항 + 남은 8문항');
      expect(light.remainingNew, 8);

      final again = await env.plans.today();
      expect(again.newTarget, 9, reason: '다시 계획한 값이 유지된다');

      final normal = await env.plans.replan(intensity: PlanIntensity.normal);
      expect(normal.newTarget, 18);
    });

    test('목표를 바꾸면 오늘 계획을 다시 계산한다', () async {
      expect((await env.plans.today()).newTarget, 18);
      final goal = (await env.goals.get())!;
      await env.goals.save(goal.copyWith(dailyMinutes: 60));
      final plan = await env.plans.today();
      expect(plan.capacity, 36);
      expect(plan.newTarget, 20, reason: '남은 신규 문항이 20개뿐');
    });

    test('선택에서 뺀 과목은 신규·복습 어디에도 나오지 않는다', () async {
      await env.solve('sub-pa-q01', correct: false);
      final goal = (await env.goals.get())!;
      await env.goals.save(goal.copyWith(subjectIds: ['sub-law']));
      env.clock.advance(const Duration(days: 1));

      final plan = await env.plans.today();
      expect(plan.dueTotal, 0);
      expect(plan.unseenTotal, 10);
      final queue = await env.plans.todayQueue();
      expect(queue.every((id) => id.startsWith('sub-law')), isTrue);
    });

    test('1회독에 필요한 하루 분량을 알려준다', () async {
      final plan = await env.plans.today();
      // 114일 남음 → 마무리 21일 제외 93일 동안 20문항 → 하루 1문항
      expect(plan.requiredNewPerDay, 1);
      expect(plan.behindPace, isFalse);
    });

    test('목표가 없으면 계획을 만들 수 없다', () async {
      final fresh = await TestEnv.create(withGoal: false);
      await expectLater(fresh.plans.today(), throwsStateError);
      await fresh.dispose();
    });

    test('요금제 복습 상한이 있으면 그 이상 배정하지 않는다', () async {
      for (final id in [
        'sub-law-q01',
        'sub-law-q02',
        'sub-law-q03',
        'sub-law-q04',
      ]) {
        await env.solve(id, correct: false);
      }
      env.clock.advance(const Duration(days: 1));
      final limited = PlanRepository(
        db: env.db,
        clock: env.clock,
        goals: env.goals,
        maxReviewsPerDay: 2,
      );
      final plan = await limited.today();
      expect(plan.dueTotal, 4);
      expect(plan.reviewTarget, 2);
      expect(plan.deferredReviews, 2);
      expect((await limited.todayQueue()).take(2), [
        'sub-law-q01',
        'sub-law-q02',
      ]);
    });
  });

  group('문항당 소요 시간 추정', () {
    test('기록이 적으면 학습 수준별 기본값을 쓴다', () async {
      expect(await env.plans.secondsPerQuestion(StudyLevel.beginner), 120);
      expect(await env.plans.secondsPerQuestion(StudyLevel.advanced), 70);
    });

    test('기록이 쌓이면 실제 풀이 시간의 중앙값으로 추정한다', () async {
      final big = await TestEnv.create(questionsPerChapter: 10);
      final ids = await big.plans.practiceQueue(
        const PracticeFilter(subjectIds: ['sub-law', 'sub-pa']),
      );
      for (final id in ids.take(30)) {
        await big.solve(id, elapsedMs: 40000);
      }
      // 40초 × 1.3 = 52초
      expect(await big.plans.secondsPerQuestion(StudyLevel.beginner), 52);
      await big.dispose();
    });
  });

  group('문제풀이 대기열', () {
    const both = ['sub-law', 'sub-pa'];

    test('과목·단원·출처로 거른다', () async {
      expect(
        (await env.plans.practiceQueue(const PracticeFilter(subjectIds: both)))
            .length,
        20,
      );
      final law = await env.plans.practiceQueue(
        const PracticeFilter(subjectIds: ['sub-law']),
      );
      expect(law.length, 10);
      expect(law.first, 'sub-law-q01');

      final chapter = await env.plans.practiceQueue(
        const PracticeFilter(subjectIds: ['sub-law'], chapterId: 'sub-law-ch2'),
      );
      expect(chapter, [
        'sub-law-q06',
        'sub-law-q07',
        'sub-law-q08',
        'sub-law-q09',
        'sub-law-q10',
      ]);

      expect(
        (await env.plans.practiceQueue(
          const PracticeFilter(subjectIds: both, sourceId: 'src-sample'),
        )).length,
        20,
      );
      expect(
        await env.plans.practiceQueue(
          const PracticeFilter(subjectIds: both, sourceId: 'none'),
        ),
        isEmpty,
      );
      expect(
        await env.plans.practiceQueue(const PracticeFilter(subjectIds: [])),
        isEmpty,
      );
    });

    test('안 푼 문제만 / 틀린 문제만', () async {
      await env.solve('sub-law-q01');
      await env.solve('sub-law-q02', correct: false);

      final unseen = await env.plans.practiceQueue(
        const PracticeFilter(
          subjectIds: ['sub-law'],
          scope: PracticeScope.unseen,
        ),
      );
      expect(unseen.length, 8);
      expect(unseen, isNot(contains('sub-law-q01')));

      final wrong = await env.plans.practiceQueue(
        const PracticeFilter(subjectIds: both, scope: PracticeScope.wrong),
      );
      expect(wrong, ['sub-law-q02']);
    });

    test('랜덤 순서는 시드가 같으면 같고, 개수 제한을 지킨다', () async {
      Future<List<String>> shuffled(int seed) => env.plans.practiceQueue(
        PracticeFilter(subjectIds: both, shuffle: true, seed: seed, limit: 10),
      );
      final a = await shuffled(7);
      final b = await shuffled(7);
      final c = await shuffled(8);
      expect(a, b);
      expect(a, isNot(c));
      expect(a.length, 10);
      expect(a.toSet().length, 10);
    });

    test('오답은 확실히 알고 맞혀야 해결된 것으로 본다', () async {
      await env.solve('sub-law-q01', correct: false);
      await env.solve('sub-pa-q01', correct: false);
      expect((await env.plans.unresolvedWrongIds(both)).length, 2);

      env.clock.advance(const Duration(days: 1));
      await env.solve('sub-law-q01', confidence: Confidence.guess);
      expect(
        await env.plans.unresolvedWrongIds(both),
        contains('sub-law-q01'),
        reason: '찍어서 맞힌 것은 해결이 아니다',
      );

      env.clock.advance(const Duration(days: 1));
      await env.solve('sub-law-q01');
      expect(await env.plans.unresolvedWrongIds(both), ['sub-pa-q01']);
      expect(await env.plans.unresolvedWrongIds(both, limit: 0), isEmpty);
    });
  });
}
