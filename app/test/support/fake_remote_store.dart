import 'package:pass_orbit/data/sync/remote_store.dart';

/// 서버가 접근을 거부했을 때(RLS 위반).
class RemoteDenied implements Exception {
  const RemoteDenied(this.message);

  final String message;

  @override
  String toString() => 'RemoteDenied: $message';
}

/// 네트워크 오류를 흉내 낸 예외.
class RemoteUnavailable implements Exception {
  const RemoteUnavailable();

  @override
  String toString() => 'RemoteUnavailable';
}

/// 메모리 안에서 동작하는 가짜 서버.
///
/// `supabase/migrations` 의 규칙을 그대로 따른다
/// (같은 규칙을 실제 PostgreSQL 에서 검증하는 것은 `supabase/tests/schema_test.sql`).
/// - 로그인한 사용자([signedInAs])의 행만 쓰고 읽을 수 있다.
/// - 풀이·복습 로그·신고는 추가 전용: 이미 있는 행은 바뀌지 않는다.
/// - 나머지는 버전 컬럼이 더 클 때만 갱신된다.
/// - 행이 실제로 쓰일 때마다 `synced_at` 이 새로 찍힌다.
class FakeRemoteStore implements RemoteStore {
  FakeRemoteStore({this.signedInAs});

  /// 지금 요청을 보내는 사용자. null 이면 로그인하지 않은 상태.
  String? signedInAs;

  /// 여기에 든 표에 올리려 하면 네트워크 오류가 난다.
  final Set<String> failingUpserts = {};

  /// 여기에 든 표를 내려받으려 하면 네트워크 오류가 난다.
  final Set<String> failingFetches = {};

  /// 업서트 직전에 불린다(올리는 도중 기기에서 값이 바뀌는 상황을 만들 때 쓴다).
  Future<void> Function(String table, List<Map<String, Object?>> rows)?
  beforeUpsert;

  /// 업서트 호출 기록.
  final List<({String table, int rows, String onConflict})> upserts = [];

  /// 내려받기 호출 기록.
  final List<({String table, String? since, int offset})> fetches = [];

  static const _appendOnly = {
    'question_attempts',
    'review_logs',
    'content_reports',
  };

  static const _versionColumns = {
    'user_goals': 'updated_at',
    'study_sessions': 'updated_at',
    'review_items': 'last_reviewed_at',
    'bookmarks': 'updated_at',
  };

  final Map<String, Map<String, Map<String, Object?>>> _tables = {};

  DateTime _serverNow = DateTime.utc(2026, 12, 3, 1);

  /// 서버 시계를 흘려보낸다.
  void advance(Duration duration) => _serverNow = _serverNow.add(duration);

  /// 표에 저장된 모든 행.
  List<Map<String, Object?>> rows(String table) => [
    for (final row in (_tables[table] ?? const {}).values) {...row},
  ];

  /// [userId] 의 행.
  List<Map<String, Object?>> rowsOf(String table, String userId) => [
    for (final row in rows(table))
      if (row['user_id'] == userId) row,
  ];

  /// 다른 기기가 올린 행이 뒤늦게 보이는 상황을 만들기 위해, 지정한 시각으로 행을 넣는다.
  void insertAt(
    String table,
    Map<String, Object?> row, {
    required String onConflict,
    required DateTime syncedAt,
  }) {
    final store = _tables.putIfAbsent(table, () => {});
    store[_keyOf(row, onConflict)] = {...row, 'synced_at': _stamp(syncedAt)};
  }

  @override
  Future<void> upsert(
    String table,
    List<Map<String, Object?>> rows, {
    required String onConflict,
  }) async {
    await beforeUpsert?.call(table, rows);
    upserts.add((table: table, rows: rows.length, onConflict: onConflict));
    if (failingUpserts.contains(table)) throw const RemoteUnavailable();

    final user = signedInAs;
    if (user == null) throw const RemoteDenied('not signed in');

    // 한 번의 요청은 전부 반영되거나 전부 거부된다.
    final store = _tables.putIfAbsent(table, () => {});
    for (final row in rows) {
      if (row['user_id'] != user) {
        throw RemoteDenied('row belongs to ${row['user_id']}');
      }
      final existing = store[_keyOf(row, onConflict)];
      if (existing != null && existing['user_id'] != user) {
        throw const RemoteDenied('conflicting row belongs to another user');
      }
    }

    for (final row in rows) {
      final key = _keyOf(row, onConflict);
      final existing = store[key];
      if (existing != null) {
        if (_appendOnly.contains(table)) continue;
        final column = _versionColumns[table]!;
        if ((row[column]! as int) <= (existing[column]! as int)) continue;
      }
      _serverNow = _serverNow.add(const Duration(seconds: 10));
      store[key] = {...row, 'synced_at': _stamp(_serverNow)};
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchChanged(
    String table, {
    required String userId,
    required String? since,
    required int offset,
    required int limit,
    required List<String> keyColumns,
  }) async {
    fetches.add((table: table, since: since, offset: offset));
    if (failingFetches.contains(table)) throw const RemoteUnavailable();
    // 다른 사용자의 행은 조회 조건과 상관없이 보이지 않는다.
    if (signedInAs == null || signedInAs != userId) return const [];

    final after = since == null ? null : DateTime.parse(since);
    final matched = [
      for (final row in rowsOf(table, userId))
        if (after == null ||
            DateTime.parse(row['synced_at']! as String).isAfter(after))
          row,
    ];
    matched.sort((a, b) {
      final byTime = DateTime.parse(a['synced_at']! as String)
          .compareTo(DateTime.parse(b['synced_at']! as String));
      if (byTime != 0) return byTime;
      for (final column in keyColumns) {
        final byKey = '${a[column]}'.compareTo('${b[column]}');
        if (byKey != 0) return byKey;
      }
      return 0;
    });
    return [
      for (final row in matched.skip(offset).take(limit))
        Map<String, dynamic>.from(row),
    ];
  }

  static String _keyOf(Map<String, Object?> row, String onConflict) =>
      [for (final column in onConflict.split(',')) '${row[column]}'].join('|');

  /// PostgREST 가 돌려주는 형식(`+00:00` 오프셋)으로 적는다.
  static String _stamp(DateTime at) =>
      at.toUtc().toIso8601String().replaceFirst('Z', '+00:00');
}
