import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pass_orbit/core/widgets/prose.dart';
import 'package:pass_orbit/data/sync/sync_service.dart';

import '../support/app_harness.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_remote_store.dart';
import '../support/test_env.dart';

/// 서버가 설정된 빌드의 흐름: 회원가입·로그인 → 자동 동기화 → 계정 전환.
/// 인증과 서버 저장소는 메모리 안의 가짜 구현으로 바꿔 끼운다.
void main() {
  late FakeRemoteStore remote;
  late FakeAuthRepository auth;

  setUp(() {
    remote = FakeRemoteStore();
    auth = FakeAuthRepository(onUser: (user) => remote.signedInAs = user?.id);
  });

  Future<TestEnv> pump(WidgetTester tester, {TestEnv? env}) =>
      pumpApp(tester, auth: auth, remote: remote, env: env);

  Future<void> openAuth(WidgetTester tester) async {
    await tester.openTab('마이페이지');
    await tester.tapKey('sign-in-button');
  }

  Future<void> fillAndSubmit(
    WidgetTester tester, {
    required String email,
    required String password,
    String? confirm,
  }) async {
    await tester.enterText(find.byKey(const Key('auth-email')), email);
    await tester.enterText(find.byKey(const Key('auth-password')), password);
    if (confirm != null) {
      await tester.enterText(
        find.byKey(const Key('auth-password-confirm')),
        confirm,
      );
    }
    await tester.tapKey('auth-submit');
  }

  testWidgets('로그인 전에는 로그인 안내가 보이고 기록은 기기에만 있다', (tester) async {
    final env = await pump(tester);
    await env.solve('sub-law-q01');

    await tester.openTab('마이페이지');

    expect(find.byKey(const Key('account-signed-out-card')), findsOneWidget);
    expect(find.byKey(const Key('account-local-card')), findsNothing);
    expect(remote.upserts, isEmpty);
    expect(remote.fetches, isEmpty);
  });

  testWidgets('회원가입하면 바로 로그인되고, 그동안 쌓은 기록이 서버에 올라간다', (tester) async {
    final env = await pump(tester);
    await env.solve('sub-law-q01');
    await env.solve('sub-law-q02', correct: false);

    await openAuth(tester);
    await tester.tapKey('auth-toggle');
    expect(find.text('회원가입'), findsOneWidget);
    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'correct-horse',
      confirm: 'correct-horse',
    );

    final userId = auth.currentUser!.id;
    expect(find.byKey(const Key('account-signed-in-card')), findsOneWidget);
    expect(find.text('learner@example.test'), findsOneWidget);
    expect(find.textContaining('마지막 동기화'), findsOneWidget);
    expect(remote.rowsOf('user_goals', userId), hasLength(1));
    expect(remote.rowsOf('question_attempts', userId), hasLength(2));
    expect(remote.rowsOf('review_items', userId), hasLength(2));
  });

  testWidgets('입력값이 잘못되면 가입하지 않고 이유를 알려 준다', (tester) async {
    await pump(tester);
    await openAuth(tester);
    await tester.tapKey('auth-toggle');

    await fillAndSubmit(
      tester,
      email: 'not-an-email',
      password: 'short',
      confirm: 'different',
    );

    expect(find.text('이메일 형식이 올바르지 않아요.'), findsOneWidget);
    expect(find.text('비밀번호는 8자 이상이어야 해요.'), findsOneWidget);
    expect(find.text('비밀번호가 서로 달라요.'), findsOneWidget);
    expect(auth.currentUser, isNull);
    expect(remote.upserts, isEmpty);
  });

  testWidgets('비밀번호가 틀리면 안내하고, 맞게 넣으면 로그인된다', (tester) async {
    auth.addAccount('learner@example.test', 'correct-horse', id: 'user-a');
    await pump(tester);
    await openAuth(tester);

    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'wrong-password',
    );
    expect(find.text(keepAll('이메일 또는 비밀번호가 올바르지 않아요.')), findsOneWidget);
    expect(auth.currentUser, isNull);

    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'correct-horse',
    );
    expect(auth.currentUser!.id, 'user-a');
    expect(find.byKey(const Key('account-signed-in-card')), findsOneWidget);
  });

  testWidgets('이미 가입된 이메일로 가입하면 안내한다', (tester) async {
    auth.addAccount('learner@example.test', 'correct-horse', id: 'user-a');
    await pump(tester);
    await openAuth(tester);
    await tester.tapKey('auth-toggle');

    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'another-pass',
      confirm: 'another-pass',
    );

    expect(find.text(keepAll('이미 가입된 이메일이에요. 로그인해 주세요.')), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('메일 인증이 필요한 서버에서는 가입 뒤 인증 안내를 보여 준다', (tester) async {
    auth = FakeAuthRepository(
      requireEmailConfirmation: true,
      onUser: (user) => remote.signedInAs = user?.id,
    );
    await pump(tester);
    await openAuth(tester);
    await tester.tapKey('auth-toggle');

    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'correct-horse',
      confirm: 'correct-horse',
    );

    expect(
      find.text(keepAll('인증 메일을 보냈어요. 메일의 링크를 누른 뒤 로그인해 주세요.')),
      findsOneWidget,
    );
    expect(auth.currentUser, isNull);
    // 로그인 화면으로 돌아와 있다.
    expect(find.byKey(const Key('auth-password-confirm')), findsNothing);
  });

  testWidgets('비밀번호 재설정 메일을 요청할 수 있다', (tester) async {
    await pump(tester);
    await openAuth(tester);

    await tester.tap(find.text('비밀번호를 잊었어요'));
    await tester.pumpAndSettle();
    expect(find.text(keepAll('비밀번호를 재설정할 이메일을 먼저 입력해 주세요.')), findsOneWidget);
    expect(auth.passwordResets, isEmpty);

    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'learner@example.test',
    );
    await tester.tap(find.text('비밀번호를 잊었어요'));
    await tester.pumpAndSettle();

    expect(auth.passwordResets, ['learner@example.test']);
    expect(find.text(keepAll('비밀번호 재설정 메일을 보냈어요.')), findsOneWidget);
  });

  testWidgets('로그인된 상태로 앱을 켜면 다른 기기의 기록을 자동으로 받아 온다', (tester) async {
    auth.addAccount('learner@example.test', 'correct-horse', id: 'user-a');

    // 같은 계정으로 다른 기기에서 두 문제를 풀어 두었다.
    final other = await TestEnv.create(idPrefix: 'other');
    addTearDown(other.dispose);
    await other.solve('sub-law-q01');
    await other.solve('sub-law-q02', correct: false);
    remote.signedInAs = 'user-a';
    await SyncService(
      db: other.db,
      remote: remote,
      clock: other.clock,
    ).sync('user-a');

    auth.restoreSession('learner@example.test');
    final env = await pump(tester);

    // 마이페이지를 열지 않아도 홈에 바로 반영된다.
    expect((await env.stats.homeSummary()).totalAttempts, 2);
    expect(await env.study.reviewItem('sub-law-q01'), isNotNull);
    expect(find.byKey(const Key('today-card')), findsOneWidget);
    expect(
      (await env.plans.today()).reviewDone + (await env.plans.today()).newDone,
      2,
    );
  });

  testWidgets('문제를 풀고 세션을 끝내면 자동으로 동기화된다', (tester) async {
    auth.addAccount('learner@example.test', 'correct-horse', id: 'user-a');
    await pump(tester);
    await openAuth(tester);
    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'correct-horse',
    );
    expect(remote.rowsOf('question_attempts', 'user-a'), isEmpty);

    await tester.openTab('문제풀이');
    await tester.tapKey('quick-random');
    // 첫 문항만 풀고 그만한다.
    await tester.tapKey('choice-1');
    await tester.tapKey('confidence-sure');
    await tester.tap(find.byTooltip('그만하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('그만하기'));
    await tester.pumpAndSettle();
    await tester.tapKey('done-button');

    expect(remote.rowsOf('question_attempts', 'user-a'), hasLength(1));
    expect(remote.rowsOf('review_logs', 'user-a'), hasLength(1));
    expect(remote.rowsOf('study_sessions', 'user-a'), hasLength(1));
  });

  testWidgets('동기화에 실패하면 알려 주고, 다시 시도하면 올라간다', (tester) async {
    auth.addAccount('learner@example.test', 'correct-horse', id: 'user-a');
    final env = await pump(tester);
    await env.solve('sub-law-q01');
    remote.failingUpserts.add('question_attempts');

    await openAuth(tester);
    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'correct-horse',
    );

    expect(find.textContaining('동기화 실패'), findsOneWidget);
    expect(find.textContaining('올릴 변경'), findsOneWidget);
    expect(remote.rowsOf('question_attempts', 'user-a'), isEmpty);

    remote.failingUpserts.clear();
    await tester.tapKey('sync-now-button');

    expect(find.textContaining('마지막 동기화'), findsOneWidget);
    expect(find.textContaining('올릴 변경'), findsNothing);
    expect(remote.rowsOf('question_attempts', 'user-a'), hasLength(1));
  });

  testWidgets('로그아웃해도 기기의 기록은 남는다', (tester) async {
    auth.addAccount('learner@example.test', 'correct-horse', id: 'user-a');
    final env = await pump(tester);
    await env.solve('sub-law-q01');
    await openAuth(tester);
    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'correct-horse',
    );

    await tester.tapKey('sign-out-button');
    await tester.tapKey('confirm-action');

    expect(auth.currentUser, isNull);
    expect(find.byKey(const Key('account-signed-out-card')), findsOneWidget);
    expect((await env.stats.homeSummary()).totalAttempts, 1);
    expect(await env.goals.get(), isNotNull);
  });

  testWidgets('다른 계정으로 로그인하면 동기화를 멈추고, 기기 기록을 지운 뒤 그 계정의 기록을 불러온다', (
    tester,
  ) async {
    auth
      ..addAccount('first@example.test', 'correct-horse', id: 'user-a')
      ..addAccount('second@example.test', 'battery-staple', id: 'user-b');

    // 두 번째 계정은 다른 기기에서 이미 공부해 두었다.
    final other = await TestEnv.create(idPrefix: 'other', dailyMinutes: 90);
    addTearDown(other.dispose);
    await other.solve('sub-pa-q01');
    await other.solve('sub-pa-q02');
    remote.signedInAs = 'user-b';
    await SyncService(
      db: other.db,
      remote: remote,
      clock: other.clock,
    ).sync('user-b');
    remote.signedInAs = null;

    final env = await pump(tester);
    await env.solve('sub-law-q01');
    await openAuth(tester);
    await fillAndSubmit(
      tester,
      email: 'first@example.test',
      password: 'correct-horse',
    );
    await tester.tapKey('sign-out-button');
    await tester.tapKey('confirm-action');

    await tester.tapKey('sign-in-button');
    await fillAndSubmit(
      tester,
      email: 'second@example.test',
      password: 'battery-staple',
    );

    // 기록이 섞이지 않도록 멈춘다.
    expect(find.textContaining('동기화 중지됨'), findsOneWidget);
    expect(find.byKey(const Key('replace-local-button')), findsOneWidget);
    expect(remote.rowsOf('question_attempts', 'user-b'), hasLength(2));
    expect((await env.stats.homeSummary()).totalAttempts, 1);

    await tester.tapKey('replace-local-button');
    await tester.tapKey('confirm-action');

    expect(find.byKey(const Key('replace-local-button')), findsNothing);
    expect(find.textContaining('마지막 동기화'), findsOneWidget);
    expect((await env.stats.homeSummary()).totalAttempts, 2);
    expect((await env.goals.get())!.dailyMinutes, 90);
    expect(await env.study.reviewItem('sub-law-q01'), isNull);
    expect(await env.study.reviewItem('sub-pa-q01'), isNotNull);
    // 첫 번째 계정의 기록은 서버에 그대로 있다.
    expect(remote.rowsOf('question_attempts', 'user-a'), hasLength(1));
    expect(remote.rowsOf('question_attempts', 'user-b'), hasLength(2));
  });

  testWidgets('계정과 연결된 기기에서는 학습 기록 초기화를 막는다', (tester) async {
    auth.addAccount('learner@example.test', 'correct-horse', id: 'user-a');
    final env = await pump(tester);
    await env.solve('sub-law-q01');
    await openAuth(tester);
    await fillAndSubmit(
      tester,
      email: 'learner@example.test',
      password: 'correct-horse',
    );

    final reset = find.byKey(const Key('reset-button'));
    await tester.scrollUntilVisible(
      reset,
      240,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(reset, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('confirm-action')), findsNothing);
    expect((await env.stats.homeSummary()).totalAttempts, 1);
  });
}
