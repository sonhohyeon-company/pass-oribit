import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../db/database.dart';
import 'remote_store.dart';

/// 동기화 결과.
class SyncResult {
  const SyncResult({required this.pushed, required this.pulled});

  /// 서버로 올린 행 수.
  final int pushed;

  /// 서버에서 받아 기기에 반영한 행 수.
  final int pulled;
}

/// 이 기기에 다른 계정의 학습 기록이 남아 있을 때 발생한다.
/// 기록이 엉뚱한 계정에 섞이지 않도록 동기화를 중단한다.
class SyncAccountMismatch implements Exception {
  const SyncAccountMismatch();

  @override
  String toString() => '이 기기에는 다른 계정의 학습 기록이 있어요.';
}

/// 병합 방식.
enum _Merge {
  /// 추가 전용. 같은 id 가 이미 있으면 건드리지 않는다.
  appendOnly,

  /// 지정한 시각 컬럼이 더 큰(나중에 바뀐) 쪽을 남긴다.
  lastWriteWins,
}

class _SyncTable {
  const _SyncTable(
    this.table, {
    required this.key,
    required this.merge,
    this.versionColumn,
    this.pull = true,
    this.singleton = false,
  });

  final TableInfo<Table, dynamic> table;

  /// 기기 DB 의 기본키 컬럼.
  final List<String> key;
  final _Merge merge;

  /// [_Merge.lastWriteWins] 에서 비교하는 컬럼(epoch ms).
  final String? versionColumn;

  /// 서버에서 내려받을지(신고처럼 올리기만 하는 표는 false).
  final bool pull;

  /// 사용자당 한 행뿐인 표(기기에서는 id 가 항상 `me`).
  final bool singleton;

  String get name => table.actualTableName;

  /// 서버의 충돌 판정 키.
  List<String> get remoteKey => singleton
      ? const ['user_id']
      : key.length == 1 && key.single == 'id'
      ? const ['id']
      : ['user_id', ...key];
}

/// 기기 ↔ 서버 학습 기록 동기화.
///
/// - 올리기: `dirty = 1` 인 행을 업서트한다. id 를 기기에서 만들기 때문에 재전송해도
///   중복이 생기지 않는다.
/// - 내려받기: 표마다 `synced_at` 커서 이후의 행만 받아 병합한다.
/// - 충돌: 풀이·복습 로그는 추가 전용, 나머지는 더 나중에 바뀐 쪽을 남긴다.
class SyncService {
  SyncService({
    required this._db,
    required this._remote,
    required this._clock,
    this.pageSize = 500,
  });

  /// 한 번에 주고받는 행 수.
  final int pageSize;

  /// 내려받을 때 커서보다 이만큼 앞에서부터 다시 읽는다.
  ///
  /// `synced_at` 은 서버가 행을 쓴 시각이라, 다른 기기가 거의 동시에 올린 행이
  /// 커서보다 조금 이른 시각으로 뒤늦게 보일 수 있다. 병합은 여러 번 해도 결과가
  /// 같으므로 겹쳐 읽어서 그런 행을 놓치지 않게 한다.
  static const cursorOverlap = Duration(seconds: 5);

  static const _singletonId = 'me';
  static const _cursorPrefix = 'sync.cursor.';

  final AppDatabase _db;
  final RemoteStore _remote;
  final Clock _clock;

  late final List<_SyncTable> _tables = [
    _SyncTable(
      _db.userGoals,
      key: const ['id'],
      merge: _Merge.lastWriteWins,
      versionColumn: 'updated_at',
      singleton: true,
    ),
    _SyncTable(
      _db.studySessions,
      key: const ['id'],
      merge: _Merge.lastWriteWins,
      versionColumn: 'updated_at',
    ),
    _SyncTable(
      _db.questionAttempts,
      key: const ['id'],
      merge: _Merge.appendOnly,
    ),
    _SyncTable(
      _db.reviewItems,
      key: const ['item_type', 'item_id'],
      merge: _Merge.lastWriteWins,
      versionColumn: 'last_reviewed_at',
    ),
    _SyncTable(_db.reviewLogs, key: const ['id'], merge: _Merge.appendOnly),
    _SyncTable(
      _db.bookmarks,
      key: const ['question_id'],
      merge: _Merge.lastWriteWins,
      versionColumn: 'updated_at',
    ),
    _SyncTable(
      _db.contentReports,
      key: const ['id'],
      merge: _Merge.appendOnly,
      pull: false,
    ),
  ];

  /// [userId] 계정과 동기화한다. 먼저 내려받아 병합한 뒤, 기기의 변경분을 올린다.
  Future<SyncResult> sync(String userId) async {
    await _bindUser(userId);
    var pulled = 0;
    for (final t in _tables) {
      if (!t.pull) continue;
      final applied = await _pull(t, userId);
      pulled += applied;
      if (t.singleton && applied > 0) {
        // 다른 기기에서 목표가 바뀌었으면 오늘 계획을 새 목표로 다시 세우게 한다.
        await (_db.delete(_db.dailyPlans)..where(
              (p) => p.studyDay.equals(StudyCalendar.studyDay(_clock.now())),
            ))
            .go();
      }
    }
    var pushed = 0;
    for (final t in _tables) {
      pushed += await _push(t, userId);
    }
    await _db.setSetting(
      SettingKeys.lastSyncedAt,
      _clock.now().toUtc().millisecondsSinceEpoch.toString(),
    );
    return SyncResult(pushed: pushed, pulled: pulled);
  }

  /// 아직 서버에 올리지 않은 행 수.
  Future<int> pendingCount() async {
    var total = 0;
    for (final t in _tables) {
      final row = await _db
          .customSelect('SELECT COUNT(*) AS c FROM ${t.name} WHERE dirty = 1')
          .getSingle();
      total += row.read<int>('c');
    }
    return total;
  }

  /// 이 기기의 기록이 연결된 계정 id. 한 번도 동기화하지 않았으면 null.
  Future<String?> boundUserId() => _db.getSetting(SettingKeys.lastSyncedUserId);

  /// 계정을 바꿀 때: 기기의 학습 기록과 동기화 상태를 모두 지운다(콘텐츠는 유지).
  Future<void> wipeLocalUserData() => _db.transaction(() async {
    for (final t in _tables) {
      await _db.customUpdate('DELETE FROM ${t.name}', updates: {t.table});
      await _db.removeSetting('$_cursorPrefix${t.name}');
    }
    await _db.delete(_db.dailyPlans).go();
    await _db.removeSetting(SettingKeys.lastSyncedUserId);
    await _db.removeSetting(SettingKeys.lastSyncedAt);
  });

  // ── 내부 ──

  Future<void> _bindUser(String userId) async {
    final bound = await boundUserId();
    if (bound == null) {
      // 로그인 전에 쌓은 기록은 처음 로그인한 계정의 것으로 삼는다.
      await _db.setSetting(SettingKeys.lastSyncedUserId, userId);
    } else if (bound != userId) {
      throw const SyncAccountMismatch();
    }
  }

  Future<int> _push(_SyncTable t, String userId) async {
    var total = 0;
    // 올리는 도중 바뀐 행은 dirty 가 남아 다음 바퀴에 다시 올라간다.
    for (var round = 0; round < 1000; round++) {
      final rows = await _db
          .customSelect(
            'SELECT * FROM ${t.name} WHERE dirty = 1 LIMIT $pageSize',
          )
          .get();
      if (rows.isEmpty) break;

      await _remote.upsert(t.name, [
        for (final r in rows) _toRemote(t, r.data, userId),
      ], onConflict: t.remoteKey.join(','));

      await _db.transaction(() async {
        for (final r in rows) {
          final where = [
            for (final k in t.key) '$k = ?',
            if (t.versionColumn != null) '${t.versionColumn} = ?',
          ].join(' AND ');
          await _db.customUpdate(
            'UPDATE ${t.name} SET dirty = 0 WHERE $where',
            variables: [
              for (final k in t.key) Variable<String>(r.data[k] as String),
              if (t.versionColumn != null)
                Variable<int>(r.data[t.versionColumn] as int),
            ],
            updates: {t.table},
          );
        }
      });
      total += rows.length;
      if (rows.length < pageSize) break;
    }
    return total;
  }

  Future<int> _pull(_SyncTable t, String userId) async {
    final cursorKey = '$_cursorPrefix${t.name}';
    final cursor = await _db.getSetting(cursorKey);
    final since = _withOverlap(cursor);
    var offset = 0;
    var applied = 0;
    String? newest = cursor;

    while (true) {
      final rows = await _remote.fetchChanged(
        t.name,
        userId: userId,
        since: since,
        offset: offset,
        limit: pageSize,
        keyColumns: t.remoteKey,
      );
      if (rows.isEmpty) break;
      await _db.transaction(() async {
        for (final row in rows) {
          if (await _applyRemote(t, row)) applied++;
        }
      });
      newest = _later(newest, rows.last['synced_at'] as String?);
      offset += rows.length;
      if (rows.length < pageSize) break;
    }

    if (newest != null && newest != cursor) {
      await _db.setSetting(cursorKey, newest);
    }
    return applied;
  }

  /// 커서에서 [cursorOverlap] 만큼 앞당긴 시각. 커서가 없으면 처음부터 받는다.
  static String? _withOverlap(String? cursor) {
    final at = cursor == null ? null : DateTime.tryParse(cursor);
    if (at == null) return cursor;
    return at.toUtc().subtract(cursorOverlap).toIso8601String();
  }

  /// 두 `synced_at` 중 더 나중 것. 커서가 뒤로 가지 않게 한다.
  static String? _later(String? current, String? candidate) {
    if (candidate == null) return current;
    if (current == null) return candidate;
    final a = DateTime.tryParse(current);
    final b = DateTime.tryParse(candidate);
    if (a == null || b == null) return candidate;
    return b.isAfter(a) ? candidate : current;
  }

  /// 서버 행 하나를 기기에 반영한다. 실제로 바뀌었으면 true.
  Future<bool> _applyRemote(_SyncTable t, Map<String, dynamic> remote) async {
    final values = <String, Object?>{
      for (final c in t.table.$columns)
        if (c.$name != 'dirty') c.$name: remote[c.$name],
    };
    if (t.singleton) values['id'] = _singletonId;

    final where = [for (final k in t.key) '$k = ?'].join(' AND ');
    final local = await _db
        .customSelect(
          'SELECT * FROM ${t.name} WHERE $where',
          variables: [
            for (final k in t.key) Variable<String>(values[k] as String),
          ],
        )
        .getSingleOrNull();

    if (local != null) {
      if (t.merge == _Merge.appendOnly) return false;
      final remoteVersion = (values[t.versionColumn] as num).toInt();
      final localVersion = local.data[t.versionColumn] as int;
      if (remoteVersion <= localVersion) return false;
    }

    // 표마다 행 타입이 달라 타입 있는 insert 를 쓸 수 없으므로 SQL 로 직접 넣는다.
    final columns = t.table.$columns;
    await _db.customInsert(
      'INSERT OR REPLACE INTO ${t.name} '
      '(${columns.map((c) => c.$name).join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')})',
      variables: [
        for (final c in columns)
          c.$name == 'dirty'
              ? const Variable<bool>(false)
              : _variable(c, values[c.$name]),
      ],
      updates: {t.table},
    );
    return true;
  }

  Map<String, Object?> _toRemote(
    _SyncTable t,
    Map<String, dynamic> local,
    String userId,
  ) => {
    'user_id': userId,
    for (final c in t.table.$columns)
      if (c.$name != 'dirty' && !(t.singleton && c.$name == 'id'))
        c.$name: c.type == DriftSqlType.bool
            ? (local[c.$name] == null ? null : local[c.$name] == 1)
            : local[c.$name],
  };

  static Variable<Object> _variable(GeneratedColumn<Object> c, Object? v) =>
      switch (c.type) {
        DriftSqlType.bool => Variable<bool>(
          v == null ? null : (v is bool ? v : v == 1),
        ),
        DriftSqlType.int => Variable<int>((v as num?)?.toInt()),
        DriftSqlType.double => Variable<double>((v as num?)?.toDouble()),
        _ => Variable<String>(v as String?),
      };
}
