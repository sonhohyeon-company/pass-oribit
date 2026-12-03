import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'database.g.dart';

/// 기기 로컬 SQLite 데이터베이스. 화면은 항상 이 DB만 읽고 쓰며(오프라인 우선),
/// 서버와의 동기화는 별도 서비스가 `dirty` 행을 올리는 방식으로 처리한다.
@DriftDatabase(
  tables: [
    ExamTypes,
    ExamVersions,
    ExamSessions,
    Subjects,
    Chapters,
    Sources,
    Questions,
    QuestionChoices,
    Explanations,
    UserGoals,
    StudySessions,
    QuestionAttempts,
    ReviewItems,
    ReviewLogs,
    Bookmarks,
    DailyPlans,
    ContentReports,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// 앱 실행용: 앱 문서 디렉터리의 `pass_orbit.sqlite`.
  AppDatabase.open() : super(driftDatabase(name: 'pass_orbit'));

  /// 스키마를 바꿀 때는 이 값을 올리고 [migration] 의 `onUpgrade` 에 단계를 추가한다.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // v1 이 첫 스키마. 이후 버전은 여기에 `if (from < 2) { ... }` 형태로 추가.
    },
  );

  // ── 키-값 설정 ──

  Future<String?> getSetting(String key) async {
    final row = await (select(
      appSettings,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) => into(
    appSettings,
  ).insertOnConflictUpdate(AppSettingsCompanion.insert(key: key, value: value));

  Future<void> removeSetting(String key) =>
      (delete(appSettings)..where((t) => t.key.equals(key))).go();
}

/// 설정 키 모음.
abstract final class SettingKeys {
  static const contentVersion = 'content.version';
  static const contentContainsSample = 'content.contains_sample';
  static const themeMode = 'ui.theme_mode';
  static const textScale = 'ui.text_scale';
  static const lastSyncedAt = 'sync.last_synced_at';
  static const lastSyncedUserId = 'sync.user_id';
}
