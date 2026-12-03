import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/core/clock.dart';
import 'package:pass_orbit/data/sync/sync_service.dart';
import 'package:pass_orbit/domain/models.dart';

import '../support/fake_remote_store.dart';
import '../support/test_env.dart';

const userA = 'user-a';
const userB = 'user-b';
const q1 = 'sub-law-q01';
const q2 = 'sub-law-q02';
const q3 = 'sub-pa-q01';

/// 같은 서버를 쓰는 기기 한 대.
class Device {
  Device(this.env, FakeRemoteStore remote, {int pageSize = 500})
    : sync = SyncService(
        db: env.db,
        remote: remote,
        clock: env.clock,
        pageSize: pageSize,
      );

  final TestEnv env;
  final SyncService sync;

  Future<int> count(String table, {String where = '1 = 1'}) async {
    final row = await env.db
        .customSelect('SELECT COUNT(*) AS c FROM $table WHERE $where')
        .getSingle();
    return row.read<int>('c');
  }
}

void main() {
  late FakeRemoteStore remote;

  Future<Device> device(
    String name, {
    bool withGoal = true,
    int pageSize = 500,
  }) async {
    final env = await TestEnv.create(withGoal: withGoal, idPrefix: name);
    addTearDown(env.dispose);
    return Device(env, remote, pageSize: pageSize);
  }

  /// 세션 하나에서 문항 몇 개를 풀고, 북마크와 신고를 하나씩 남긴다.
  Future<void> study(Device d) async {
    final sessionId = await d.env.study.startSession(
      mode: SessionMode.today,
      title: '오늘의 학습',
      questionCount: 3,
    );
    await d.env.solve(q1, sessionId: sessionId);
    await d.env.solve(
      q2,
      correct: false,
      confidence: Confidence.unsure,
      sessionId: sessionId,
    );
    await d.env.solve(q3, confidence: Confidence.guess, sessionId: sessionId);
    await d.env.study.finishSession(sessionId);
    await d.env.study.toggleBookmark(q2);
    await d.env.study.reportContent(
      questionId: q1,
      reportType: 'typo',
      message: '오탈자가 있어요',
    );
  }

  setUp(() => remote = FakeRemoteStore(signedInAs: userA));

  group('올리기', () {
    test('바뀐 행을 모두 올리고, 다시 동기화하면 올릴 것이 없다', () async {
      final phone = await device('phone');
      await study(phone);
      expect(await phone.sync.pendingCount(), greaterThan(0));

      final first = await phone.sync.sync(userA);

      // 목표 1 + 세션 1 + 풀이 3 + 복습 상태 3 + 복습 로그 3 + 북마크 1 + 신고 1
      expect(first.pushed, 13);
      expect(await phone.sync.pendingCount(), 0);
      expect(remote.rowsOf('user_goals', userA), hasLength(1));
      expect(remote.rowsOf('study_sessions', userA), hasLength(1));
      expect(remote.rowsOf('question_attempts', userA), hasLength(3));
      expect(remote.rowsOf('review_items', userA), hasLength(3));
      expect(remote.rowsOf('review_logs', userA), hasLength(3));
      expect(remote.rowsOf('bookmarks', userA), hasLength(1));
      expect(remote.rowsOf('content_reports', userA), hasLength(1));

      final second = await phone.sync.sync(userA);
      expect(second.pushed, 0);
      expect(second.pulled, 0);
      expect(remote.rows('question_attempts'), hasLength(3));
    });

    test('서버 형식에 맞춰 보낸다: 기기 전용 컬럼은 빼고 사용자 id 를 붙인다', () async {
      final phone = await device('phone');
      await study(phone);
      await phone.sync.sync(userA);

      final goal = remote.rowsOf('user_goals', userA).single;
      expect(goal.containsKey('id'), isFalse, reason: '목표는 사용자당 한 행이라 id 가 없다');
      expect(goal.containsKey('dirty'), isFalse);
      expect(goal['user_id'], userA);
      expect(goal['daily_minutes'], 30);
      expect(goal['level'], 'basic');

      final attempts = remote.rowsOf('question_attempts', userA);
      for (final attempt in attempts) {
        expect(attempt.containsKey('dirty'), isFalse);
        expect(attempt['is_correct'], isA<bool>());
        expect(attempt['was_first_attempt'], isTrue);
        expect(attempt['attempted_at'], isA<int>());
      }
      final wrong = attempts.singleWhere((a) => a['question_id'] == q2);
      expect(wrong['is_correct'], isFalse);
      expect(wrong['confidence'], Confidence.unsure.code);

      final bookmark = remote.rowsOf('bookmarks', userA).single;
      expect(bookmark['is_deleted'], isFalse);

      expect(remote.upserts.map((u) => (u.table, u.onConflict)).toSet(), {
        ('user_goals', 'user_id'),
        ('study_sessions', 'id'),
        ('question_attempts', 'id'),
        ('review_items', 'user_id,item_type,item_id'),
        ('review_logs', 'id'),
        ('bookmarks', 'user_id,question_id'),
        ('content_reports', 'id'),
      });
    });

    test('세션이 풀이보다, 풀이가 복습 로그보다 먼저 올라간다(서버의 참조 순서)', () async {
      final phone = await device('phone');
      await study(phone);
      await phone.sync.sync(userA);

      final order = remote.upserts.map((u) => u.table).toList();
      expect(
        order.indexOf('study_sessions'),
        lessThan(order.indexOf('question_attempts')),
      );
      expect(
        order.indexOf('question_attempts'),
        lessThan(order.indexOf('review_logs')),
      );
    });

    test('페이지보다 행이 많아도 빠짐없이 올린다', () async {
      final phone = await device('phone', pageSize: 2);
      await study(phone);

      final result = await phone.sync.sync(userA);

      expect(result.pushed, 13);
      expect(await phone.sync.pendingCount(), 0);
      expect(remote.rowsOf('question_attempts', userA), hasLength(3));
      expect(
        remote.upserts.where((u) => u.table == 'question_attempts').length,
        2,
        reason: '3행을 2행씩 두 번에 나눠 보낸다',
      );
    });

    test('중간에 실패하면 올리지 못한 행이 남고, 다음 동기화에서 중복 없이 마저 올린다', () async {
      final phone = await device('phone');
      await study(phone);
      remote.failingUpserts.add('review_items');

      await expectLater(
        phone.sync.sync(userA),
        throwsA(isA<RemoteUnavailable>()),
      );
      expect(remote.rowsOf('question_attempts', userA), hasLength(3));
      expect(remote.rowsOf('review_items', userA), isEmpty);
      // 복습 상태 3 + 복습 로그 3 + 북마크 1 + 신고 1
      expect(await phone.sync.pendingCount(), 8);

      remote.failingUpserts.clear();
      final retry = await phone.sync.sync(userA);

      expect(retry.pushed, 8);
      expect(await phone.sync.pendingCount(), 0);
      expect(remote.rows('question_attempts'), hasLength(3));
      expect(remote.rows('review_items'), hasLength(3));
      expect(remote.rows('review_logs'), hasLength(3));
    });

    test('올리는 도중 기기에서 또 바뀐 행은 다음 동기화에서 다시 올라간다', () async {
      final phone = await device('phone');
      final sessionId = await phone.env.study.startSession(
        mode: SessionMode.today,
        title: '오늘의 학습',
        questionCount: 3,
      );
      var changedDuringPush = false;
      remote.beforeUpsert = (table, rows) async {
        if (table != 'study_sessions' || changedDuringPush) return;
        changedDuringPush = true;
        // 서버로 보낼 값을 읽은 뒤, 응답이 오기 전에 사용자가 세션을 끝냈다.
        phone.env.clock.advance(const Duration(minutes: 5));
        await phone.env.study.finishSession(sessionId);
      };

      await phone.sync.sync(userA);

      expect(remote.rowsOf('study_sessions', userA).single['ended_at'], isNull);
      expect(await phone.sync.pendingCount(), 1);

      await phone.sync.sync(userA);

      expect(
        remote.rowsOf('study_sessions', userA).single['ended_at'],
        isNotNull,
      );
      expect(await phone.sync.pendingCount(), 0);
    });
  });

  group('내려받기', () {
    test('새 기기에서 로그인하면 학습 기록이 그대로 복원된다', () async {
      final phone = await device('phone');
      await study(phone);
      await phone.sync.sync(userA);

      final tablet = await device('tablet', withGoal: false);
      expect(await tablet.env.goals.get(), isNull);

      final result = await tablet.sync.sync(userA);

      // 신고는 올리기만 하므로 내려받지 않는다.
      expect(result.pulled, 12);
      expect(result.pushed, 0);
      expect(await tablet.sync.pendingCount(), 0);
      expect(await tablet.count('content_reports'), 0);

      final goal = (await tablet.env.goals.get())!;
      expect(goal.dailyMinutes, 30);
      expect(goal.subjectIds, ['sub-law', 'sub-pa']);
      expect(goal.level, StudyLevel.basic);

      final phoneHome = await phone.env.stats.homeSummary();
      final tabletHome = await tablet.env.stats.homeSummary();
      expect(tabletHome.totalAttempts, phoneHome.totalAttempts);
      expect(tabletHome.todayAttempts, 3);
      expect(tabletHome.todayCorrect, 2);
      expect(tabletHome.streakDays, phoneHome.streakDays);

      const subjects = ['sub-law', 'sub-pa'];
      final wrong = await tablet.env.stats.wrongNotes(subjects);
      expect(wrong.map((w) => w.questionId), [q2]);
      expect((await tablet.env.stats.bookmarked()).map((b) => b.questionId), [
        q2,
      ]);

      // 복습 일정도 같다.
      for (final id in [q1, q2, q3]) {
        final a = (await phone.env.study.reviewItem(id))!;
        final b = (await tablet.env.study.reviewItem(id))!;
        expect(b.dueDay, a.dueDay, reason: id);
        expect(b.stability, a.stability, reason: id);
        expect(b.difficulty, a.difficulty, reason: id);
      }
      expect(
        await tablet.env.plans.dueCount(subjects, onDay: tablet.env.today + 1),
        await phone.env.plans.dueCount(subjects, onDay: phone.env.today + 1),
      );
    });

    test('두 번째부터는 커서 이후에 바뀐 행만 받는다', () async {
      final phone = await device('phone');
      final tablet = await device('tablet', withGoal: false);
      await study(phone);
      await phone.sync.sync(userA);
      await tablet.sync.sync(userA);

      remote.fetches.clear();
      remote.advance(const Duration(minutes: 1));
      final idle = await tablet.sync.sync(userA);
      expect(idle.pulled, 0);
      expect(remote.fetches.every((f) => f.since != null), isTrue);
      expect(remote.fetches.every((f) => f.offset == 0), isTrue);

      phone.env.clock.advance(const Duration(hours: 1));
      await phone.env.solve('sub-pa-q02');
      await phone.sync.sync(userA);

      final next = await tablet.sync.sync(userA);
      // 풀이 1 + 복습 상태 1 + 복습 로그 1
      expect(next.pulled, 3);
      expect(await tablet.count('question_attempts'), 4);
    });

    test('페이지보다 행이 많아도 빠짐없이 받는다', () async {
      final phone = await device('phone');
      await study(phone);
      await phone.sync.sync(userA);

      final tablet = await device('tablet', withGoal: false, pageSize: 2);
      remote.fetches.clear();
      final result = await tablet.sync.sync(userA);

      expect(result.pulled, 12);
      expect(await tablet.count('question_attempts'), 3);
      expect(await tablet.count('review_logs'), 3);
      expect(
        remote.fetches
            .where((f) => f.table == 'question_attempts')
            .map((f) => f.offset),
        [0, 2],
      );
    });

    test('내려받다 실패해도 받은 데까지는 남고, 다음 동기화에서 이어서 받는다', () async {
      final phone = await device('phone');
      await study(phone);
      await phone.sync.sync(userA);

      final tablet = await device('tablet', withGoal: false);
      remote.failingFetches.add('review_items');
      await expectLater(
        tablet.sync.sync(userA),
        throwsA(isA<RemoteUnavailable>()),
      );
      expect(await tablet.count('question_attempts'), 3);
      expect(await tablet.count('review_items'), 0);

      remote.failingFetches.clear();
      final result = await tablet.sync.sync(userA);

      // 복습 상태 3 + 복습 로그 3 + 북마크 1 (목표·세션·풀이는 이미 받았다)
      expect(result.pulled, 7);
      expect(await tablet.count('question_attempts'), 3);
      expect(await tablet.count('review_items'), 3);
      expect(await tablet.sync.pendingCount(), 0);
    });

    test('커서보다 조금 이른 시각으로 뒤늦게 나타난 행도 놓치지 않는다', () async {
      final phone = await device('phone');
      await study(phone);
      await phone.sync.sync(userA);
      final tablet = await device('tablet', withGoal: false);
      await tablet.sync.sync(userA);

      // 다른 기기의 쓰기가 늦게 확정돼, 이미 지나간 커서보다 2초 이른 시각으로 보인다.
      final newest = remote
          .rowsOf('bookmarks', userA)
          .map((r) => DateTime.parse(r['synced_at']! as String))
          .reduce((a, b) => a.isAfter(b) ? a : b);
      remote.insertAt(
        'bookmarks',
        {
          'user_id': userA,
          'question_id': q3,
          'created_at': 5,
          'is_deleted': false,
          'updated_at': 5,
        },
        onConflict: 'user_id,question_id',
        syncedAt: newest.subtract(const Duration(seconds: 2)),
      );

      final result = await tablet.sync.sync(userA);

      expect(result.pulled, 1);
      expect(await tablet.env.study.isBookmarked(q3), isTrue);
    });

    test('다른 기기에서 바꾼 목표를 받으면 오늘 계획을 새 목표로 다시 세운다', () async {
      final phone = await device('phone');
      final tablet = await device('tablet');
      await phone.sync.sync(userA);
      await tablet.sync.sync(userA);
      final before = await tablet.env.plans.today();

      phone.env.clock.advance(const Duration(minutes: 10));
      await phone.env.goals.save(
        (await phone.env.goals.get())!.copyWith(dailyMinutes: 120),
      );
      await phone.sync.sync(userA);
      await tablet.sync.sync(userA);

      final after = await tablet.env.plans.today();
      expect((await tablet.env.goals.get())!.dailyMinutes, 120);
      expect(after.capacity, greaterThan(before.capacity));
    });
  });

  group('충돌', () {
    test('목표: 더 나중에 바꾼 쪽이 두 기기 모두에 남는다', () async {
      final phone = await device('phone');
      final tablet = await device('tablet');
      await phone.sync.sync(userA);
      await tablet.sync.sync(userA);

      // 둘 다 오프라인에서 바꿨고, 태블릿이 더 나중이다.
      phone.env.clock.advance(const Duration(minutes: 10));
      await phone.env.goals.save(
        (await phone.env.goals.get())!.copyWith(dailyMinutes: 60),
      );
      tablet.env.clock.advance(const Duration(minutes: 20));
      await tablet.env.goals.save(
        (await tablet.env.goals.get())!.copyWith(dailyMinutes: 90),
      );

      // 나중 값이 먼저 올라가도, 이전 값이 뒤늦게 올라와 덮어쓰지 못한다.
      await tablet.sync.sync(userA);
      await phone.sync.sync(userA);
      await tablet.sync.sync(userA);

      expect(remote.rowsOf('user_goals', userA).single['daily_minutes'], 90);
      expect((await phone.env.goals.get())!.dailyMinutes, 90);
      expect((await tablet.env.goals.get())!.dailyMinutes, 90);
      expect(await phone.sync.pendingCount(), 0);
      expect(await tablet.sync.pendingCount(), 0);
    });

    test('풀이: 두 기기에서 따로 푼 기록이 모두 남고, 복습 일정은 더 최근 복습을 따른다', () async {
      final phone = await device('phone');
      final tablet = await device('tablet');
      await phone.sync.sync(userA);
      await tablet.sync.sync(userA);

      await phone.env.solve(q1, correct: false, confidence: Confidence.noIdea);
      tablet.env.clock.advance(const Duration(hours: 2));
      await tablet.env.solve(q1);
      final latest = (await tablet.env.study.reviewItem(q1))!;

      await phone.sync.sync(userA);
      await tablet.sync.sync(userA);
      await phone.sync.sync(userA);

      for (final d in [phone, tablet]) {
        expect(await d.count('question_attempts'), 2);
        expect(await d.count('review_logs'), 2);
        final item = (await d.env.study.reviewItem(q1))!;
        expect(item.lastReviewedAt, latest.lastReviewedAt);
        expect(item.dueDay, latest.dueDay);
        expect(item.stability, latest.stability);
      }
      expect(remote.rowsOf('question_attempts', userA), hasLength(2));
      expect(remote.rowsOf('review_items', userA), hasLength(1));
    });

    test('북마크: 다른 기기에서 해제하면 이 기기에서도 해제된다', () async {
      final phone = await device('phone');
      final tablet = await device('tablet');
      await phone.env.study.toggleBookmark(q1);
      await phone.sync.sync(userA);
      await tablet.sync.sync(userA);
      expect(await tablet.env.study.isBookmarked(q1), isTrue);

      tablet.env.clock.advance(const Duration(minutes: 5));
      await tablet.env.study.toggleBookmark(q1);
      await tablet.sync.sync(userA);
      await phone.sync.sync(userA);

      expect(await phone.env.study.isBookmarked(q1), isFalse);
      expect(remote.rowsOf('bookmarks', userA).single['is_deleted'], isTrue);
      expect(await phone.env.stats.bookmarked(), isEmpty);
    });

    test('풀이 기록은 다시 보내도 서버의 처음 기록이 바뀌지 않는다', () async {
      final phone = await device('phone');
      await phone.env.solve(q1);
      await phone.sync.sync(userA);
      final original = remote.rowsOf('question_attempts', userA).single;

      // 기기의 기록이 어떤 이유로 바뀌어 다시 올라가더라도.
      await phone.env.db.customUpdate(
        'UPDATE question_attempts SET is_correct = 0, confidence = 4, dirty = 1',
        updates: {phone.env.db.questionAttempts},
      );
      await phone.sync.sync(userA);

      final stored = remote.rowsOf('question_attempts', userA).single;
      expect(stored['is_correct'], original['is_correct']);
      expect(stored['confidence'], original['confidence']);
      expect(stored['synced_at'], original['synced_at']);
    });
  });

  group('계정', () {
    test('로그인 전에 쌓은 기록은 처음 로그인한 계정으로 올라간다', () async {
      final phone = await device('phone');
      await study(phone);
      expect(await phone.sync.boundUserId(), isNull);

      await phone.sync.sync(userA);

      expect(await phone.sync.boundUserId(), userA);
      expect(
        remote.rows('question_attempts').map((r) => r['user_id']).toSet(),
        {userA},
      );
    });

    test('다른 계정으로 동기화하면 멈추고, 기록이 섞이지 않는다', () async {
      final phone = await device('phone');
      await study(phone);
      await phone.sync.sync(userA);
      await phone.env.solve('sub-pa-q02');

      remote.signedInAs = userB;
      remote.upserts.clear();
      remote.fetches.clear();

      await expectLater(
        phone.sync.sync(userB),
        throwsA(isA<SyncAccountMismatch>()),
      );
      expect(remote.upserts, isEmpty);
      expect(remote.fetches, isEmpty);
      expect(remote.rowsOf('question_attempts', userB), isEmpty);
      expect(await phone.sync.boundUserId(), userA);
      expect(await phone.count('question_attempts'), 4);
    });

    test('기기 기록을 비우면 새 계정의 기록으로 채워지고 콘텐츠는 그대로다', () async {
      // B 는 다른 기기에서 이미 공부해 두었다.
      remote.signedInAs = userB;
      final other = await device('other');
      await other.env.solve(q3);
      await other.sync.sync(userB);

      remote.signedInAs = userA;
      final phone = await device('phone');
      await study(phone);
      await phone.sync.sync(userA);
      final questions = await phone.count('questions');

      remote.signedInAs = userB;
      await phone.sync.wipeLocalUserData();

      expect(await phone.sync.boundUserId(), isNull);
      expect(await phone.count('question_attempts'), 0);
      expect(await phone.count('review_items'), 0);
      expect(await phone.count('bookmarks'), 0);
      expect(await phone.env.goals.get(), isNull);
      expect(await phone.count('questions'), questions);

      final result = await phone.sync.sync(userB);

      expect(result.pushed, 0);
      expect(await phone.sync.boundUserId(), userB);
      expect(await phone.count('question_attempts'), 1);
      expect((await phone.env.study.reviewItem(q3)), isNotNull);
      expect((await phone.env.study.reviewItem(q1)), isNull);
      // A 의 기록은 서버에 그대로 있고 B 의 기록과 섞이지 않았다.
      expect(remote.rowsOf('question_attempts', userA), hasLength(3));
      expect(remote.rowsOf('question_attempts', userB), hasLength(1));
    });

    test('서버가 거부하면(다른 사용자의 행) 동기화가 실패하고 기기 기록은 남는다', () async {
      final phone = await device('phone');
      await study(phone);

      // 로그인 세션은 B 인데 A 의 id 로 올리려는 잘못된 상황.
      remote.signedInAs = userB;

      await expectLater(phone.sync.sync(userA), throwsA(isA<RemoteDenied>()));
      expect(remote.rows('question_attempts'), isEmpty);
      expect(await phone.sync.pendingCount(), 13);
    });
  });

  test('마지막 동기화 시각을 기록한다', () async {
    final phone = await device('phone');
    expect(await phone.env.db.getSetting('sync.last_synced_at'), isNull);

    await phone.sync.sync(userA);

    expect(
      await phone.env.db.getSetting('sync.last_synced_at'),
      '${phone.env.clock.now().toUtc().millisecondsSinceEpoch}',
    );
    expect(StudyCalendar.studyDay(phone.env.clock.now()), phone.env.today);
  });
}
