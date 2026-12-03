import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:uuid/uuid.dart';

import 'core/clock.dart';
import 'data/auth/auth_repository.dart';
import 'data/content/content_importer.dart';
import 'data/db/database.dart';
import 'data/models.dart';
import 'data/repositories/content_repository.dart';
import 'data/repositories/goal_repository.dart';
import 'data/repositories/plan_repository.dart';
import 'data/repositories/stats_repository.dart';
import 'data/repositories/study_repository.dart';
import 'data/sync/remote_store.dart';
import 'data/sync/sync_service.dart';
import 'domain/entitlement.dart';
import 'domain/exam_config.dart';

// ─────────────────────────── 기반 ───────────────────────────

final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// `main()` 과 테스트에서 실제 DB 로 바꿔 끼운다.
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider 를 override 해야 합니다.'),
);

final idGeneratorProvider = Provider<IdGenerator>((ref) {
  const uuid = Uuid();
  return uuid.v4;
});

/// 앱에 포함된 콘텐츠 번들을 읽는 함수.
final contentBundleLoaderProvider =
    Provider<Future<Map<String, dynamic>> Function()>(
      (ref) => () async {
        final raw = await rootBundle.loadString(
          ContentImporter.defaultAssetPath,
          cache: false,
        );
        return jsonDecode(raw) as Map<String, dynamic>;
      },
    );

/// 서버 설정이 있으면 `main()` 에서 Supabase 구현으로 바꾼다.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const LocalOnlyAuthRepository(),
);

/// 서버 설정이 없으면 null (동기화 비활성).
final remoteStoreProvider = Provider<RemoteStore?>((ref) => null);

/// 요금제별 기능 제한. MVP 기간에는 전체 개방.
final entitlementProvider = Provider<Entitlement>(
  (ref) => Entitlement.mvpOpenAccess,
);

// ─────────────────────────── 저장소 ───────────────────────────

final contentRepositoryProvider = Provider(
  (ref) => ContentRepository(ref.watch(databaseProvider)),
);

final goalRepositoryProvider = Provider(
  (ref) =>
      GoalRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final studyRepositoryProvider = Provider(
  (ref) => StudyRepository(
    db: ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    newId: ref.watch(idGeneratorProvider),
    goals: ref.watch(goalRepositoryProvider),
    content: ref.watch(contentRepositoryProvider),
  ),
);

final planRepositoryProvider = Provider(
  (ref) => PlanRepository(
    db: ref.watch(databaseProvider),
    clock: ref.watch(clockProvider),
    goals: ref.watch(goalRepositoryProvider),
    maxReviewsPerDay: ref.watch(entitlementProvider).maxAdaptiveReviewsPerDay,
  ),
);

final statsRepositoryProvider = Provider(
  (ref) =>
      StatsRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final syncServiceProvider = Provider<SyncService?>((ref) {
  final remote = ref.watch(remoteStoreProvider);
  if (remote == null) return null;
  return SyncService(
    db: ref.watch(databaseProvider),
    remote: remote,
    clock: ref.watch(clockProvider),
  );
});

// ─────────────────────────── 앱 시작 ───────────────────────────

/// 앱 시작 준비: 포함된 콘텐츠 번들을 로컬 DB 에 반영한다.
final bootstrapProvider = FutureProvider<ContentImportResult>((ref) async {
  final bundle = await ref.watch(contentBundleLoaderProvider)();
  return ContentImporter(ref.watch(databaseProvider)).importBundle(bundle);
});

// ─────────────────────────── 화면 설정 ───────────────────────────

class UiSettings {
  const UiSettings({this.themeMode = ThemeMode.system, this.textScale = 1.0});

  /// 고를 수 있는 글자 크기 배율과 이름.
  static const textScales = <(double, String)>[
    (0.9, '작게'),
    (1.0, '보통'),
    (1.15, '크게'),
    (1.3, '아주 크게'),
  ];

  final ThemeMode themeMode;

  /// 시스템 글자 크기에 추가로 곱하는 배율.
  final double textScale;

  static Future<UiSettings> load(AppDatabase db) async {
    final mode = await db.getSetting(SettingKeys.themeMode);
    final scale = double.tryParse(
      await db.getSetting(SettingKeys.textScale) ?? '',
    );
    return UiSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == mode,
        orElse: () => ThemeMode.system,
      ),
      textScale: textScales.any((e) => e.$1 == scale) ? scale! : 1.0,
    );
  }
}

/// `main()` 에서 DB 에 저장된 값으로 바꿔 끼운다.
final initialUiSettingsProvider = Provider<UiSettings>(
  (ref) => const UiSettings(),
);

class UiSettingsController extends Notifier<UiSettings> {
  @override
  UiSettings build() => ref.watch(initialUiSettingsProvider);

  Future<void> setThemeMode(ThemeMode mode) async {
    state = UiSettings(themeMode: mode, textScale: state.textScale);
    await ref
        .read(databaseProvider)
        .setSetting(SettingKeys.themeMode, mode.name);
  }

  Future<void> setTextScale(double scale) async {
    state = UiSettings(themeMode: state.themeMode, textScale: scale);
    await ref
        .read(databaseProvider)
        .setSetting(SettingKeys.textScale, scale.toString());
  }
}

final uiSettingsProvider = NotifierProvider<UiSettingsController, UiSettings>(
  UiSettingsController.new,
);

// ─────────────────────────── 데이터 변경 알림 ───────────────────────────

/// 로컬 DB 에 쓰기가 일어날 때마다 올리는 카운터.
/// 조회 프로바이더들이 이 값을 구독해 다시 읽는다.
class DataRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final dataRevisionProvider = NotifierProvider<DataRevision, int>(
  DataRevision.new,
);

// ─────────────────────────── 조회 ───────────────────────────

final goalProvider = FutureProvider<StudyGoal?>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(goalRepositoryProvider).get();
});

/// 선택한 과목 id. 목표가 없으면 빈 목록.
final selectedSubjectIdsProvider = FutureProvider<List<String>>((ref) async {
  final goal = await ref.watch(goalProvider.future);
  return goal?.subjectIds ?? const [];
});

final todayPlanProvider = FutureProvider<TodayPlan>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(planRepositoryProvider).today();
});

final homeSummaryProvider = FutureProvider<HomeSummary>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(statsRepositoryProvider).homeSummary();
});

final contentInfoProvider = FutureProvider<ContentInfo>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(contentRepositoryProvider).contentInfo();
});

final subjectStatsProvider = FutureProvider<List<SubjectStats>>((ref) async {
  ref.watch(dataRevisionProvider);
  final ids = await ref.watch(selectedSubjectIdsProvider.future);
  return ref.watch(statsRepositoryProvider).subjectStats(ids);
});

final chapterStatsProvider = FutureProvider<List<ChapterStats>>((ref) async {
  ref.watch(dataRevisionProvider);
  final ids = await ref.watch(selectedSubjectIdsProvider.future);
  return ref.watch(statsRepositoryProvider).chapterStats(ids);
});

final dailyActivityProvider = FutureProvider<List<DailyActivity>>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(statsRepositoryProvider).dailyActivity(days: 14);
});

final confidenceBreakdownProvider = FutureProvider<List<ConfidenceBreakdown>>((
  ref,
) {
  ref.watch(dataRevisionProvider);
  return ref.watch(statsRepositoryProvider).confidenceBreakdown();
});

final averageElapsedProvider = FutureProvider<int?>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(statsRepositoryProvider).averageElapsedMs();
});

final reviewOverviewProvider = FutureProvider<ReviewOverview>((ref) async {
  ref.watch(dataRevisionProvider);
  final ids = await ref.watch(selectedSubjectIdsProvider.future);
  return ref.watch(statsRepositoryProvider).reviewOverview(ids);
});

/// 복습 탭 목록의 종류.
enum ReviewListKind {
  wrong('오답노트'),
  unstable('불안정한 정답'),
  bookmarks('북마크');

  const ReviewListKind(this.label);
  final String label;
}

final reviewListProvider =
    FutureProvider.family<List<QuestionListItem>, ReviewListKind>((
      ref,
      kind,
    ) async {
      ref.watch(dataRevisionProvider);
      final stats = ref.watch(statsRepositoryProvider);
      final ids = await ref.watch(selectedSubjectIdsProvider.future);
      return switch (kind) {
        ReviewListKind.wrong => stats.wrongNotes(ids),
        ReviewListKind.unstable => stats.unstableCorrect(ids),
        ReviewListKind.bookmarks => stats.bookmarked(),
      };
    });

final sourceSummariesProvider = FutureProvider<List<SourceSummary>>((
  ref,
) async {
  ref.watch(dataRevisionProvider);
  final ids = await ref.watch(selectedSubjectIdsProvider.future);
  return ref.watch(contentRepositoryProvider).sources(ids);
});

/// 목표 시험에 적용되는 시험 구성(응시 연도 기준).
final examVersionProvider = FutureProvider<ExamVersionConfig?>((ref) async {
  final goal = await ref.watch(goalProvider.future);
  if (goal == null) return null;
  final examDay = goal.examDay;
  final year = examDay == null
      ? ref.watch(clockProvider).now().year
      : StudyCalendar.dateOf(examDay).year;
  return resolveExamVersion(
    await ref.watch(contentRepositoryProvider).examVersions(),
    examTypeId: goal.examTypeId,
    year: year,
  );
});

final examTypesProvider = FutureProvider<List<ExamType>>(
  (ref) => ref.watch(contentRepositoryProvider).examTypes(),
);

// ─────────────────────────── 인증·동기화 ───────────────────────────

final authUserProvider = StreamProvider<AuthUser?>((ref) async* {
  final repo = ref.watch(authRepositoryProvider);
  yield repo.currentUser;
  yield* repo.userChanges;
});

class SyncState {
  const SyncState({
    this.syncing = false,
    this.error,
    this.accountMismatch = false,
    this.lastSyncedAt,
    this.lastResult,
  });

  final bool syncing;
  final String? error;

  /// 기기에 다른 계정의 기록이 있어 동기화를 멈춘 상태.
  final bool accountMismatch;

  /// 마지막 동기화 시각(epoch ms).
  final int? lastSyncedAt;
  final SyncResult? lastResult;
}

class SyncController extends Notifier<SyncState> {
  @override
  SyncState build() {
    // 로그인되면 자동으로 한 번 동기화한다.
    ref.listen(authUserProvider, (previous, next) {
      final user = next.value;
      if (user != null && previous?.value?.id != user.id) {
        unawaited(syncNow());
      }
    });
    return const SyncState();
  }

  bool get isAvailable => ref.read(syncServiceProvider) != null;

  /// 지금 동기화한다. 로그인 전이거나 서버 설정이 없으면 아무것도 하지 않는다.
  Future<void> syncNow() async {
    final service = ref.read(syncServiceProvider);
    final user = ref.read(authRepositoryProvider).currentUser;
    if (service == null || user == null || state.syncing) return;

    state = SyncState(syncing: true, lastSyncedAt: state.lastSyncedAt);
    try {
      final result = await service.sync(user.id);
      state = SyncState(
        lastSyncedAt: ref
            .read(clockProvider)
            .now()
            .toUtc()
            .millisecondsSinceEpoch,
        lastResult: result,
      );
      if (result.pulled > 0) ref.read(dataRevisionProvider.notifier).bump();
    } on SyncAccountMismatch {
      state = SyncState(
        accountMismatch: true,
        lastSyncedAt: state.lastSyncedAt,
      );
    } catch (e) {
      state = SyncState(
        error: '동기화하지 못했어요. 네트워크 연결을 확인해 주세요.',
        lastSyncedAt: state.lastSyncedAt,
      );
    }
  }

  /// 기기의 기록을 지우고 지금 로그인한 계정의 기록으로 다시 채운다.
  Future<void> replaceLocalWithAccount() async {
    final service = ref.read(syncServiceProvider);
    if (service == null) return;
    await service.wipeLocalUserData();
    ref.read(dataRevisionProvider.notifier).bump();
    state = const SyncState();
    await syncNow();
    ref.read(dataRevisionProvider.notifier).bump();
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(
  SyncController.new,
);
