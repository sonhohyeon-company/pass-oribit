import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/env.dart';
import 'data/auth/auth_repository.dart';
import 'data/db/database.dart';
import 'data/sync/remote_store.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = AppDatabase.open();
  final uiSettings = await UiSettings.load(db);

  // 서버 설정이 없거나 초기화에 실패하면 로컬 모드로 계속 동작한다.
  AuthRepository auth = const LocalOnlyAuthRepository();
  RemoteStore? remote;
  if (Env.hasSupabase) {
    try {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        publishableKey: Env.supabaseKey,
      );
      final client = Supabase.instance.client;
      auth = SupabaseAuthRepository(client);
      remote = SupabaseRemoteStore(client);
    } catch (e) {
      debugPrint('Supabase 초기화 실패, 로컬 모드로 실행합니다: $e');
    }
  }

  runApp(
    ProviderScope(
      // 실패한 조회를 자동으로 반복하지 않는다(오류 화면에서 사용자가 다시 시도).
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialUiSettingsProvider.overrideWithValue(uiSettings),
        authRepositoryProvider.overrideWithValue(auth),
        remoteStoreProvider.overrideWithValue(remote),
      ],
      child: const PassOrbitApp(),
    ),
  );
}
