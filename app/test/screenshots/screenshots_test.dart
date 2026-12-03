@Tags(['screenshots'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pass_orbit/core/clock.dart';
import 'package:pass_orbit/data/models.dart';
import 'package:pass_orbit/domain/models.dart';
import 'package:pass_orbit/providers.dart';

import '../support/app_harness.dart';
import '../support/test_env.dart';

/// 앱에 실제로 들어가는 샘플 번들로 주요 화면을 그려 `docs/screenshots/` 에 저장한다.
///
/// 실행: `flutter test --run-skipped --tags screenshots --update-goldens test/screenshots`
void main() {
  final bundle = jsonDecode(
    File('assets/content/bundle.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final subjectIds = [
    for (final s in bundle['subjects'] as List)
      if ((s as Map)['is_active'] == true) s['id'] as String,
  ];
  final examTypeId =
      ((bundle['exam_types'] as List).first as Map)['id'] as String;
  final questionIds = [
    for (final q in bundle['questions'] as List) (q as Map)['id'] as String,
  ];

  Future<TestEnv> createEnv({
    bool withGoal = true,
    bool withHistory = false,
  }) async {
    final env = await TestEnv.create(withGoal: false, bundle: bundle);
    addTearDown(env.dispose);
    if (withGoal) {
      await env.goals.save(
        StudyGoal(
          examTypeId: examTypeId,
          examDay: StudyCalendar.epochDay(DateTime(2027, 3, 27)),
          subjectIds: subjectIds,
          dailyMinutes: 30,
          targetScore: 85,
          level: StudyLevel.basic,
        ),
      );
    }
    if (withHistory) {
      // 6일 동안 하루 4~5문제씩 다양한 결과로 푼 기록을 만든다.
      env.clock.advance(const Duration(days: -6));
      var i = 0;
      for (var day = 0; day < 6; day++) {
        for (var n = 0; n < (day.isEven ? 5 : 4); n++, i++) {
          final id = questionIds[(i * 7) % questionIds.length];
          await env.solve(
            id,
            correct: i % 4 != 3,
            confidence: switch (i % 5) {
              0 || 1 || 3 => Confidence.sure,
              2 => Confidence.unsure,
              _ => Confidence.guess,
            },
            elapsedMs: 40000 + (i % 6) * 9000,
          );
        }
        env.clock.advance(const Duration(days: 1));
      }
    }
    return env;
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../../docs/screenshots/$name.png'),
    );
  }

  Future<void> launch(
    WidgetTester tester,
    TestEnv env, {
    ThemeMode theme = ThemeMode.light,
  }) async {
    await pumpApp(
      tester,
      env: env,
      bundle: bundle,
      uiSettings: UiSettings(themeMode: theme),
    );
    // 선명한 캡처를 위해 2배 밀도로 그린다.
    usePhoneScreen(tester, pixelRatio: 2);
    await tester.pumpAndSettle();
  }

  testWidgets('온보딩', (tester) async {
    final env = await createEnv(withGoal: false);
    await launch(tester, env);
    await shot(tester, '01_onboarding_welcome');

    await tester.tapKey('onboarding-next');
    await tester.tapKey('exam-type-national-9-general-admin');
    await tester.tapKey('onboarding-next');
    await tester.tapKey('exam-session-2027');
    await shot(tester, '02_onboarding_exam_day');

    await tester.tapKey('onboarding-next');
    await tester.tapKey('subject-admin-law');
    await tester.tapKey('subject-public-admin');
    await tester.tapKey('onboarding-next');
    await tester.tapKey('onboarding-next');
    await tester.tapKey('onboarding-next');
    await shot(tester, '03_onboarding_plan');
  });

  testWidgets('홈·문제풀이', (tester) async {
    final env = await createEnv(withHistory: true);
    await launch(tester, env);
    await shot(tester, '04_home');

    final queue = await env.plans.todayQueue();
    await tester.tapKey('start-today-button');
    final answer = await env.answerOf(queue.first);
    await tester.tapKey('choice-$answer');
    await shot(tester, '05_question');

    await tester.tapKey('choice-${answer % 4 + 1}');
    await tester.tapKey('confidence-sure');
    await shot(tester, '06_graded_wrong');

    await tester.tapKey('next-button');
    await tester.answerCurrent(
      env,
      queue[1],
      correct: true,
      confidenceKey: 'confidence-guess',
    );
    await shot(tester, '07_graded_lucky_guess');
    await tester.tapKey('next-button');
    await tester.answerCurrent(env, queue[2], correct: true);
    await tester.tapKey('next-button');

    await tester.tap(find.byTooltip('그만하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('그만하기'));
    await shot(tester, '08_result');
  });

  testWidgets('탭 화면', (tester) async {
    final env = await createEnv(withHistory: true);
    await launch(tester, env);

    await tester.openTab('문제풀이');
    await shot(tester, '09_practice');
    await tester.openTab('복습');
    await shot(tester, '10_review');
    await tester.tapKey('review-list-wrong');
    await shot(tester, '11_wrong_notes');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.openTab('학습분석');
    await shot(tester, '12_analytics');
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -620));
    await shot(tester, '13_analytics_detail');
    await tester.openTab('마이페이지');
    await shot(tester, '14_mypage');
  });

  testWidgets('다크 모드', (tester) async {
    final env = await createEnv(withHistory: true);
    await launch(tester, env, theme: ThemeMode.dark);
    await shot(tester, '15_home_dark');

    final queue = await env.plans.todayQueue();
    await tester.tapKey('start-today-button');
    await tester.answerCurrent(env, queue.first, correct: true);
    await shot(tester, '16_graded_dark');
  });
}
