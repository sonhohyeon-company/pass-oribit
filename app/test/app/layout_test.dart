import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pass_orbit/domain/models.dart';
import 'package:pass_orbit/providers.dart';

import '../support/app_harness.dart';
import '../support/test_env.dart';

/// 화면 크기와 글자 크기를 바꿔 가며 주요 화면을 모두 열어 본다.
///
/// 글자가 영역을 넘치면(overflow) Flutter 가 오류를 내고 테스트가 실패하므로,
/// 작은 휴대폰·큰 글자·태블릿에서도 화면이 깨지지 않는지 확인할 수 있다.
void main() {
  const cases = <(String, Size, double)>[
    ('작은 휴대폰 (320×640)', Size(320, 640), 1.0),
    ('휴대폰 + 아주 큰 글자 (360×780, 1.3배)', Size(360, 780), 1.3),
    ('작은 휴대폰 + 아주 큰 글자 (320×640, 1.3배)', Size(320, 640), 1.3),
    ('태블릿 세로 (800×1280)', Size(800, 1280), 1.0),
    ('태블릿 가로 (1280×800)', Size(1280, 800), 1.15),
  ];

  /// 며칠 치 학습 기록을 만들어 화면에 숫자·목록·그래프가 채워지게 한다.
  Future<TestEnv> envWithHistory() async {
    final env = await TestEnv.create();
    final session = await env.study.startSession(
      mode: SessionMode.today,
      title: '오늘의 학습',
      questionCount: 4,
    );
    await env.solve('sub-law-q01', sessionId: session);
    await env.solve('sub-law-q02', correct: false, sessionId: session);
    await env.solve(
      'sub-pa-q01',
      confidence: Confidence.guess,
      sessionId: session,
    );
    await env.solve(
      'sub-pa-q02',
      confidence: Confidence.unsure,
      sessionId: session,
    );
    await env.study.finishSession(session);
    await env.study.toggleBookmark('sub-law-q02');
    // 다음 날: 복습할 문항이 생긴다.
    env.clock.advance(const Duration(days: 1));
    return env;
  }

  for (final (name, size, textScale) in cases) {
    testWidgets('$name: 주요 화면이 넘치지 않는다', (tester) async {
      final env = await envWithHistory();
      addTearDown(env.dispose);
      await pumpApp(
        tester,
        env: env,
        screen: size,
        uiSettings: UiSettings(
          themeMode: ThemeMode.light,
          textScale: textScale,
        ),
      );

      // 홈 → 오늘의 학습: 문제, 채점 결과, 다음 문제, 결과 화면.
      expect(find.byKey(const Key('today-card')), findsOneWidget);
      await tester.tapKey('start-today-button');
      final queue = await env.plans.todayQueue();
      await tester.answerCurrent(env, queue.first, correct: false);
      await tester.tapKey('next-button');
      await tester.tap(find.byTooltip('그만하기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('그만하기'));
      await tester.pumpAndSettle();
      await tester.tapKey('done-button');

      await tester.openTab('문제풀이');
      await tester.tapKey('subject-sub-law');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.openTab('복습');
      expect(find.byKey(const Key('due-card')), findsOneWidget);
      await tester.tapKey('review-list-wrong');
      await tester.tapKey('question-row-sub-law-q02');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.openTab('학습분석');
      await tester.scrollUntilVisible(
        find.byKey(const Key('no-pass-probability-notice')),
        300,
        scrollable: find.byType(Scrollable).last,
      );

      await tester.openTab('마이페이지');
      await tester.tapKey('goal-card');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tapKey('menu-plan');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tapKey('menu-content');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    });
  }

  for (final (name, size, textScale) in cases) {
    testWidgets('$name: 온보딩이 넘치지 않는다', (tester) async {
      await pumpApp(
        tester,
        withGoal: false,
        screen: size,
        uiSettings: UiSettings(
          themeMode: ThemeMode.light,
          textScale: textScale,
        ),
      );

      // 환영 → 시험 → 시험일 → 과목 → 시간 → 수준 → 계획 미리보기 → 홈.
      await tester.tapKey('onboarding-next');
      await tester.tapKey('exam-type-national-9-general-admin');
      await tester.tapKey('onboarding-next');
      await tester.tapKey('exam-session-2027');
      await tester.tapKey('onboarding-next');
      await tester.tapKey('subject-admin-law');
      await tester.tapKey('subject-public-admin');
      await tester.tapKey('onboarding-next');
      await tester.tapKey('minutes-120');
      await tester.tapKey('onboarding-next');
      await tester.tapKey('level-beginner');
      await tester.tapKey('onboarding-next');
      expect(find.text('학습 계획이 준비됐어요'), findsOneWidget);
      await tester.tapKey('onboarding-next');
      expect(find.byKey(const Key('today-card')), findsOneWidget);
    });
  }
}
