import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pass_orbit/core/clock.dart';
import 'package:pass_orbit/core/widgets/prose.dart';
import 'package:pass_orbit/data/db/database.dart';
import 'package:pass_orbit/data/models.dart';
import 'package:pass_orbit/domain/models.dart';

import '../support/app_harness.dart';
import '../support/test_env.dart';

void main() {
  group('온보딩', () {
    testWidgets('목표를 입력하면 계획을 보여 주고 홈으로 들어간다', (tester) async {
      final env = await pumpApp(tester, withGoal: false);

      expect(find.text('당신의 공부를\n합격의 궤도로.'), findsOneWidget);
      await tester.tapKey('onboarding-next');

      // 시험을 고르기 전에는 다음으로 갈 수 없다.
      expect(find.text('어떤 시험을 준비하나요?'), findsOneWidget);
      await tester.tapKey('onboarding-next');
      expect(find.text('어떤 시험을 준비하나요?'), findsOneWidget);
      await tester.tapKey('exam-type-national-9-general-admin');
      await tester.tapKey('onboarding-next');

      expect(find.text('시험일은 언제인가요?'), findsOneWidget);
      await tester.tapKey('exam-session-2027');
      await tester.tapKey('onboarding-next');

      // 문항이 없는 과목(국어)은 고를 수 없다.
      expect(find.text(keepAll('준비 중')), findsOneWidget);
      await tester.tapKey('subject-korean');
      await tester.tapKey('onboarding-next');
      expect(find.text('어떤 과목을 학습할까요?'), findsOneWidget);
      await tester.tapKey('subject-admin-law');
      await tester.tapKey('subject-public-admin');
      await tester.tapKey('onboarding-next');

      await tester.tapKey('minutes-30');
      await tester.tapKey('onboarding-next');
      await tester.tapKey('level-intermediate');
      await tester.tapKey('onboarding-next');

      // 30분 ÷ 85초 = 21문제이지만 남은 새 문제가 20개뿐이다.
      expect(find.text('학습 계획이 준비됐어요'), findsOneWidget);
      expect(find.text('20문제'), findsOneWidget);
      expect(find.text('D-114'), findsOneWidget);
      await tester.tapKey('onboarding-next');

      expect(find.byKey(const Key('today-card')), findsOneWidget);
      final goal = (await env.goals.get())!;
      expect(goal.examTypeId, 'exam-national');
      expect(goal.examDay, StudyCalendar.epochDay(DateTime(2027, 3, 27)));
      expect(goal.subjectIds, ['sub-law', 'sub-pa']);
      expect(goal.dailyMinutes, 30);
      expect(goal.level, StudyLevel.intermediate);
    });

    testWidgets('이전 단계로 돌아가도 입력한 내용이 남아 있다', (tester) async {
      await pumpApp(tester, withGoal: false);
      await tester.tapKey('onboarding-next');
      await tester.tapKey('exam-type-local-9-general-admin');
      await tester.tapKey('onboarding-next');
      await tester.tapKey('exam-day-undecided');
      await tester.tapKey('onboarding-back');

      expect(find.text('어떤 시험을 준비하나요?'), findsOneWidget);
      await tester.tapKey('onboarding-next');
      // 시험을 바꾸지 않았으므로 시험일 선택이 유지되어 바로 다음으로 갈 수 있다.
      await tester.tapKey('onboarding-next');
      expect(find.text('어떤 과목을 학습할까요?'), findsOneWidget);
    });
  });

  group('홈', () {
    testWidgets('D-DAY, 오늘의 학습량, 샘플 안내를 보여 준다', (tester) async {
      await pumpApp(tester);

      expect(find.byKey(const Key('sample-banner')), findsOneWidget);
      expect(find.text('D-114'), findsOneWidget);
      // 30분 ÷ 100초 = 18문제, 복습할 것이 없으므로 모두 새 문제.
      expect(find.text('/ 18'), findsOneWidget);
      expect(find.text('학습 시작 · 18문제'), findsOneWidget);
    });

    testWidgets('"오늘은 가볍게"를 누르면 분량이 절반으로 줄고 되돌릴 수 있다', (tester) async {
      final env = await pumpApp(tester);

      await tester.tapKey('replan-button');
      expect(find.text('학습 시작 · 9문제'), findsOneWidget);
      expect((await env.plans.today()).intensity, PlanIntensity.light);

      await tester.tapKey('replan-button');
      expect(find.text('학습 시작 · 18문제'), findsOneWidget);
    });
  });

  group('문제풀이', () {
    testWidgets('오늘의 학습: 풀이·채점·확신도 기록 후 결과와 홈 진행률에 반영된다', (tester) async {
      final env = await pumpApp(tester, dailyMinutes: 10);
      // 10분 ÷ 100초 = 6문제.
      final queue = await env.plans.todayQueue();
      expect(queue, hasLength(6));

      await tester.tapKey('start-today-button');
      expect(find.text('1 / 6'), findsOneWidget);

      // 답을 고르기 전에는 확신도 버튼이 동작하지 않는다.
      await tester.tapKey('confidence-sure');
      expect(find.byKey(const Key('next-button')), findsNothing);

      // 1번: 확실히 알고 정답.
      await tester.answerCurrent(env, queue[0], correct: true);
      expect(find.text('정답이에요'), findsOneWidget);
      expect(find.text('해설'), findsOneWidget);
      expect(find.text('검수 전 샘플 해설'), findsOneWidget);
      await tester.tapKey('next-button');

      // 2번: 찍어서 정답 → 학습 완료로 치지 않는다.
      await tester.answerCurrent(
        env,
        queue[1],
        correct: true,
        confidenceKey: 'confidence-guess',
      );
      expect(find.text('맞혔지만 아직 학습 완료는 아니에요'), findsOneWidget);
      await tester.tapKey('next-button');

      // 3번: 확실하다고 했지만 오답.
      await tester.answerCurrent(env, queue[2], correct: false);
      expect(find.text('오답이에요'), findsOneWidget);
      await tester.tapKey('next-button');

      // 4번: 전혀 모름(선지를 고르지 않음).
      await tester.tapKey('confidence-noIdea');
      expect(find.text('오답이에요'), findsOneWidget);
      await tester.tapKey('next-button');

      // 5~6번: 헷갈리지만 정답.
      for (final id in queue.sublist(4)) {
        await tester.answerCurrent(
          env,
          id,
          correct: true,
          confidenceKey: 'confidence-unsure',
        );
        await tester.tapKey('next-button');
      }

      // 결과 화면.
      expect(find.text('6문제 중 4문제 정답'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);
      expect(find.text('다시 풀기 3'), findsOneWidget);
      await tester.tapKey('done-button');

      // 홈: 오늘 목표 완료.
      expect(find.byKey(const Key('go-practice-button')), findsOneWidget);
      expect(find.text('/ 6'), findsOneWidget);

      // 기록 검증.
      final attempts = await env.db.select(env.db.questionAttempts).get();
      expect(attempts, hasLength(6));
      expect(attempts.where((a) => a.isCorrect), hasLength(4));
      expect(
        attempts.singleWhere((a) => a.questionId == queue[3]).selectedIdx,
        isNull,
      );
      // 찍어서 맞힌 문항과 틀린 문항은 내일 다시 나온다.
      final items = {
        for (final r in await env.db.select(env.db.reviewItems).get())
          r.itemId: r,
      };
      expect(items[queue[1]]!.dueDay, env.today + 1);
      expect(items[queue[2]]!.dueDay, env.today + 1);
      expect(items[queue[0]]!.dueDay, greaterThan(env.today + 1));
      final session = (await env.db.select(env.db.studySessions).get()).single;
      expect(session.answeredCount, 6);
      expect(session.correctCount, 4);
      expect(session.endedAt, isNotNull);
    });

    testWidgets('중간에 나가면 확인을 받고, 푼 문제는 기록에 남는다', (tester) async {
      final env = await pumpApp(tester, dailyMinutes: 10);
      final queue = await env.plans.todayQueue();

      await tester.tapKey('start-today-button');
      await tester.answerCurrent(env, queue[0], correct: true);
      await tester.tapKey('next-button');

      await tester.tap(find.byTooltip('그만하기'));
      await tester.pumpAndSettle();
      expect(find.text('풀이를 그만할까요?'), findsOneWidget);
      await tester.tap(find.text('계속 풀기'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 6'), findsOneWidget);

      await tester.tap(find.byTooltip('그만하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('그만하기'));
      await tester.pumpAndSettle();

      // 결과 화면에 푼 1문제만 나온다.
      expect(find.text('1문제 중 1문제 정답'), findsOneWidget);
      await tester.tapKey('done-button');
      expect(find.text('이어서 학습 · 5문제'), findsOneWidget);
    });

    testWidgets('단원을 골라 범위·문항 수를 정해 풀 수 있다', (tester) async {
      final env = await pumpApp(tester);
      await tester.openTab('문제풀이');

      await tester.tapKey('subject-sub-law');
      await tester.tapKey('chapter-sub-law-ch2');
      // 단원에 5문제뿐이므로 10문제를 골라도 5문제.
      expect(find.text('5문제 풀기'), findsOneWidget);
      await tester.tapKey('practice-start-button');

      expect(find.text('1 / 5'), findsOneWidget);
      expect(find.textContaining('admin-law 단원 2'), findsOneWidget);
      await tester.answerCurrent(env, 'sub-law-q06', correct: true);
      expect(find.text('정답이에요'), findsOneWidget);
    });

    testWidgets('북마크와 오류 신고가 저장된다', (tester) async {
      final env = await pumpApp(tester, dailyMinutes: 10);
      final queue = await env.plans.todayQueue();
      await tester.tapKey('start-today-button');

      await tester.tapKey('bookmark-button');
      expect(await env.study.isBookmarked(queue[0]), isTrue);

      await tester.tap(find.byTooltip('오류 신고'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('해설 오류'));
      await tester.enterText(find.byType(TextField), '해설의 조문 번호가 달라요');
      await tester.tap(find.text('신고하기'));
      await tester.pumpAndSettle();

      final report = (await env.db.select(env.db.contentReports).get()).single;
      expect(report.questionId, queue[0]);
      expect(report.reportType, 'explanation');
      expect(report.message, '해설의 조문 번호가 달라요');
    });
  });

  group('복습', () {
    testWidgets('복습일이 된 문제를 풀면 복습 수가 줄어든다', (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await env.solve('sub-law-q01', correct: false);
      await env.solve('sub-law-q02', confidence: Confidence.guess);
      await env.solve('sub-law-q03');
      env.clock.advance(const Duration(days: 1));

      await pumpApp(tester, env: env);
      await tester.openTab('복습');

      // 틀린 문제와 찍어서 맞힌 문제만 다음 날 복습 대상이다.
      expect(find.byKey(const Key('due-count')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('due-count'))).data, '2');

      await tester.tapKey('start-review-button');
      expect(find.text('1 / 2'), findsOneWidget);
      await tester.answerCurrent(env, 'sub-law-q01', correct: true);
      await tester.tapKey('next-button');
      await tester.answerCurrent(env, 'sub-law-q02', correct: true);
      await tester.tapKey('next-button');
      await tester.tapKey('done-button');

      expect(tester.widget<Text>(find.byKey(const Key('due-count'))).data, '0');
    });

    testWidgets('오답노트: 틀린 문제를 모아 보고 다시 풀어 해결하면 목록에서 빠진다', (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await env.solve('sub-law-q01', correct: false);
      await env.solve('sub-pa-q01', correct: false);

      await pumpApp(tester, env: env);
      await tester.openTab('복습');
      await tester.tapKey('review-list-wrong');

      expect(find.byKey(const Key('question-row-sub-law-q01')), findsOneWidget);
      expect(find.byKey(const Key('question-row-sub-pa-q01')), findsOneWidget);

      // 한 문제를 열어 해설을 보고 다시 푼다.
      await tester.tapKey('question-row-sub-law-q01');
      expect(find.text('문제 다시 보기'), findsOneWidget);
      expect(find.text('풀이 기록'), findsOneWidget);
      await tester.tapKey('solve-again-button');
      await tester.answerCurrent(env, 'sub-law-q01', correct: true);
      await tester.tapKey('next-button');
      await tester.tapKey('done-button');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 확실히 맞힌 문제는 기본 목록에서 빠지고, 필터를 켜면 다시 보인다.
      expect(find.byKey(const Key('question-row-sub-law-q01')), findsNothing);
      expect(find.byKey(const Key('question-row-sub-pa-q01')), findsOneWidget);
      await tester.tapKey('show-resolved-chip');
      expect(find.byKey(const Key('question-row-sub-law-q01')), findsOneWidget);
    });

    testWidgets('기록이 없으면 빈 상태를 보여 준다', (tester) async {
      await pumpApp(tester);
      await tester.openTab('복습');
      expect(find.text('앞으로 7일 안에 예정된 복습이 없어요.'), findsOneWidget);
      await tester.tapKey('review-list-bookmarks');
      expect(find.text('북마크한 문제가 없어요'), findsOneWidget);
    });
  });

  group('학습분석', () {
    testWidgets('학습률·정답률·기억 유지도를 따로 보여 주고 합격 확률은 표시하지 않는다', (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      // 행정법 10문제 중 4문제 풀이: 정답 3(그중 1개는 찍음), 오답 1.
      await env.solve('sub-law-q01');
      await env.solve('sub-law-q02');
      await env.solve('sub-law-q03', confidence: Confidence.guess);
      await env.solve('sub-law-q04', correct: false);

      await pumpApp(tester, env: env);
      await tester.openTab('학습분석');

      final card = find.byKey(const Key('subject-stats-sub-law'));
      expect(card, findsOneWidget);
      Finder inCard(String text) =>
          find.descendant(of: card, matching: find.text(text));
      expect(inCard('학습률'), findsOneWidget);
      expect(inCard('40%'), findsOneWidget);
      expect(inCard('정답률'), findsOneWidget);
      expect(inCard('75%'), findsOneWidget);
      expect(inCard('추정 기억 유지도'), findsOneWidget);
      // 찍어서 맞힌 문제는 "확실히 알고 맞힌 문제"에 들어가지 않는다.
      expect(inCard('확실히 알고 맞힌 문제 2 / 10'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const Key('no-pass-probability-notice')),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.textContaining(keepAll('합격 가능성 예측은 제공하지 않아요.')),
        findsOneWidget,
      );
      expect(find.textContaining(keepAll('찍어서 맞힌 풀이가 1번')), findsOneWidget);
    });

    testWidgets('기록이 없으면 빈 상태를 보여 준다', (tester) async {
      await pumpApp(tester);
      await tester.openTab('학습분석');
      expect(find.text('아직 분석할 기록이 없어요'), findsOneWidget);
    });
  });

  group('마이페이지', () {
    testWidgets('서버 설정이 없으면 기기 저장 모드임을 알린다', (tester) async {
      await pumpApp(tester);
      await tester.openTab('마이페이지');
      expect(find.text('기기 저장 모드'), findsOneWidget);
    });

    testWidgets('학습 목표를 바꾸면 오늘 학습량이 다시 계산된다', (tester) async {
      final env = await pumpApp(tester);
      await tester.openTab('마이페이지');
      await tester.tapKey('goal-card');
      await tester.tapKey('minutes-60');
      await tester.tapKey('goal-save-button');

      expect((await env.goals.get())!.dailyMinutes, 60);
      await tester.openTab('홈');
      // 60분 ÷ 100초 = 36문제이지만 등록된 문제가 20개뿐이다.
      expect(find.text('학습 시작 · 20문제'), findsOneWidget);
    });

    testWidgets('테마와 글자 크기 설정이 저장된다', (tester) async {
      final env = await pumpApp(tester);
      await tester.openTab('마이페이지');

      await tester.ensureVisible(find.text('다크'));
      await tester.pump(); // 스크롤한 위치가 반영된 뒤에 누른다.
      await tester.tap(find.text('다크'));
      await tester.pumpAndSettle();
      expect(await env.db.getSetting(SettingKeys.themeMode), 'dark');
      expect(
        Theme.of(tester.element(find.text('마이페이지').first)).brightness,
        Brightness.dark,
      );

      await tester.ensureVisible(find.text('크게'));
      await tester.pump(); // 스크롤한 위치가 반영된 뒤에 누른다.
      await tester.tap(find.text('크게'));
      await tester.pumpAndSettle();
      expect(await env.db.getSetting(SettingKeys.textScale), '1.15');
    });

    testWidgets('학습 기록 초기화는 확인을 거친 뒤 기록을 지운다', (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      await env.solve('sub-law-q01');
      await pumpApp(tester, env: env);
      await tester.openTab('마이페이지');

      await tester.tapKey('reset-button');
      expect(find.text('학습 기록을 모두 지울까요?'), findsOneWidget);
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(await env.db.select(env.db.questionAttempts).get(), hasLength(1));

      await tester.tapKey('reset-button');
      await tester.tapKey('confirm-action');
      expect(await env.db.select(env.db.questionAttempts).get(), isEmpty);
      expect(await env.db.select(env.db.reviewItems).get(), isEmpty);
      // 목표는 남는다.
      expect(await env.goals.get(), isA<StudyGoal>());
    });

    testWidgets('이용권 화면은 시범 운영 안내와 예정 가격을 보여 준다', (tester) async {
      await pumpApp(tester);
      await tester.openTab('마이페이지');
      await tester.tapKey('menu-plan');
      expect(find.byKey(const Key('open-access-notice')), findsOneWidget);
      expect(find.text('9,900원'), findsOneWidget);
      expect(find.text('49,000원'), findsOneWidget);
      expect(find.text('79,000원'), findsOneWidget);
    });
  });
}
