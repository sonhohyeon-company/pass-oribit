/// 빌드 시 `--dart-define` (또는 `--dart-define-from-file`) 로 주입하는 환경 값.
///
/// 비밀 값은 코드에 적지 않는다. 값이 비어 있으면 앱은 서버 없이 "로컬 모드"로 동작한다.
/// Supabase 의 publishable(anon) 키는 공개되어도 되는 키이며, 데이터 보호는 RLS 정책이 맡는다.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// 예전 이름(anon key)으로 넣은 값도 받아 준다.
  static const _legacyAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get supabaseKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _legacyAnonKey;

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
