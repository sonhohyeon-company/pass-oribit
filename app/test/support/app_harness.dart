import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pass_orbit/app.dart';
import 'package:pass_orbit/data/auth/auth_repository.dart';
import 'package:pass_orbit/data/sync/remote_store.dart';
import 'package:pass_orbit/providers.dart';

import 'test_bundle.dart';
import 'test_env.dart';

/// 휴대폰 크기(360×780 dp)로 화면을 맞춘다. [size] 를 주면 그 크기(dp)로 맞춘다.
void usePhoneScreen(
  WidgetTester tester, {
  double pixelRatio = 3,
  Size size = const Size(360, 780),
}) {
  tester.view.devicePixelRatio = pixelRatio;
  tester.view.physicalSize = size * pixelRatio;
  addTearDown(tester.view.reset);
}

/// 인메모리 DB·고정 시계로 앱 전체를 띄운다.
Future<TestEnv> pumpApp(
  WidgetTester tester, {
  bool withGoal = true,
  int questionsPerChapter = 5,
  int dailyMinutes = 30,
  AuthRepository? auth,
  RemoteStore? remote,
  UiSettings uiSettings = const UiSettings(themeMode: ThemeMode.light),
  TestEnv? env,
  Map<String, dynamic>? bundle,
  Size screen = const Size(360, 780),
}) async {
  usePhoneScreen(tester, size: screen);
  final e =
      env ??
      await TestEnv.create(
        withGoal: withGoal,
        questionsPerChapter: questionsPerChapter,
        dailyMinutes: dailyMinutes,
      );
  if (env == null) addTearDown(e.dispose);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(e.db),
        clockProvider.overrideWithValue(e.clock),
        idGeneratorProvider.overrideWithValue(e.nextId),
        contentBundleLoaderProvider.overrideWithValue(
          () async =>
              bundle ??
              buildTestBundle(questionsPerChapter: questionsPerChapter),
        ),
        initialUiSettingsProvider.overrideWithValue(uiSettings),
        if (auth != null) authRepositoryProvider.overrideWithValue(auth),
        if (remote != null) remoteStoreProvider.overrideWithValue(remote),
      ],
      child: const PassOrbitApp(),
    ),
  );
  await tester.pumpAndSettle();
  return e;
}

extension AppTester on WidgetTester {
  /// 키로 찾아 화면에 보이게 스크롤한 뒤 누른다.
  Future<void> tapKey(String key) async {
    final finder = find.byKey(Key(key));
    if (finder.evaluate().isEmpty) {
      // 목록 아래쪽이라 아직 만들어지지 않은 항목은 스크롤해서 찾는다.
      await scrollUntilVisible(
        finder,
        240,
        scrollable: find.byType(Scrollable).last,
      );
    }
    // 이미 보이는 항목까지 스크롤하면 목록이 불필요하게 움직이므로, 가려진 경우에만 맞춘다.
    if (finder.hitTestable().evaluate().isEmpty) {
      await ensureVisible(finder);
      await pumpAndSettle();
    }
    await tap(finder);
    await pumpAndSettle();
  }

  /// 하단 탭을 누른다.
  Future<void> openTab(String label) async {
    await tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await pumpAndSettle();
  }

  /// 지금 화면의 문항을 [correct] 여부와 [confidenceKey] 로 푼다.
  Future<void> answerCurrent(
    TestEnv env,
    String questionId, {
    required bool correct,
    String confidenceKey = 'confidence-sure',
  }) async {
    final answer = await env.answerOf(questionId);
    await tapKey('choice-${correct ? answer : answer % 4 + 1}');
    await tapKey(confidenceKey);
  }
}
