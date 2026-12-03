import 'package:supabase_flutter/supabase_flutter.dart';

/// 서버의 사용자 데이터 저장소. 동기화 로직을 Supabase 와 분리해 테스트할 수 있게 한다.
abstract class RemoteStore {
  /// [rows] 를 [onConflict] 키 기준으로 넣거나 갱신한다. 같은 행을 여러 번 보내도 안전해야 한다.
  Future<void> upsert(
    String table,
    List<Map<String, Object?>> rows, {
    required String onConflict,
  });

  /// [since] 이후 서버에 반영된 내 행을 `synced_at` 순으로 돌려준다.
  ///
  /// 각 행에는 서버가 채운 `synced_at`(문자열) 이 들어 있어야 한다.
  Future<List<Map<String, dynamic>>> fetchChanged(
    String table, {
    required String userId,
    required String? since,
    required int offset,
    required int limit,
    required List<String> keyColumns,
  });
}

/// Supabase(PostgREST) 구현. 접근 제어는 서버의 RLS 정책이 담당한다.
class SupabaseRemoteStore implements RemoteStore {
  SupabaseRemoteStore(this._client);

  final SupabaseClient _client;

  @override
  Future<void> upsert(
    String table,
    List<Map<String, Object?>> rows, {
    required String onConflict,
  }) async {
    if (rows.isEmpty) return;
    await _client.from(table).upsert(rows, onConflict: onConflict);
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
    var filter = _client.from(table).select().eq('user_id', userId);
    if (since != null) filter = filter.gt('synced_at', since);
    var ordered = filter.order('synced_at', ascending: true);
    for (final column in keyColumns) {
      ordered = ordered.order(column, ascending: true);
    }
    final rows = await ordered.range(offset, offset + limit - 1);
    return List<Map<String, dynamic>>.from(rows);
  }
}
