import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// 로그인한 사용자.
class AuthUser {
  const AuthUser({required this.id, required this.email});

  final String id;
  final String? email;

  @override
  bool operator ==(Object other) =>
      other is AuthUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// 사용자에게 그대로 보여 줄 수 있는 인증 오류.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 회원가입 결과.
enum SignUpResult {
  /// 바로 로그인됨.
  signedIn,

  /// 인증 메일을 확인해야 로그인할 수 있음.
  confirmationRequired,
}

/// 인증 저장소. 화면은 이 인터페이스만 알고 Supabase 를 직접 쓰지 않는다.
abstract class AuthRepository {
  /// 서버가 설정되어 로그인 기능을 쓸 수 있는지.
  bool get isConfigured;

  AuthUser? get currentUser;

  /// 로그인 상태 변화(현재 값부터 시작하지 않는다).
  Stream<AuthUser?> get userChanges;

  Future<SignUpResult> signUp({
    required String email,
    required String password,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);

  /// 이메일 형식 검사. 문제가 없으면 null.
  static String? validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '이메일을 입력해 주세요.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(v)) {
      return '이메일 형식이 올바르지 않아요.';
    }
    return null;
  }

  /// 비밀번호 규칙 검사. 문제가 없으면 null.
  static String? validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return '비밀번호를 입력해 주세요.';
    if (v.length < 8) return '비밀번호는 8자 이상이어야 해요.';
    if (v.length > 72) return '비밀번호는 72자 이하여야 해요.';
    return null;
  }
}

/// 서버 설정이 없는 빌드용. 로그인 없이 기기 안에서만 동작한다.
class LocalOnlyAuthRepository implements AuthRepository {
  const LocalOnlyAuthRepository();

  static const _message = '이 빌드는 서버가 설정되지 않아 로그인을 쓸 수 없어요.';

  @override
  bool get isConfigured => false;

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> get userChanges => const Stream.empty();

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
  }) => throw const AuthFailure(_message);

  @override
  Future<void> signIn({required String email, required String password}) =>
      throw const AuthFailure(_message);

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendPasswordReset(String email) =>
      throw const AuthFailure(_message);
}

/// Supabase Auth(이메일·비밀번호) 구현.
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => _toUser(_client.auth.currentUser);

  @override
  Stream<AuthUser?> get userChanges => _client.auth.onAuthStateChange
      .map((state) => _toUser(state.session?.user))
      .distinct();

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
  }) => _guard(() async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
    );
    return response.session == null
        ? SignUpResult.confirmationRequired
        : SignUpResult.signedIn;
  });

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(
        () => _client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        ),
      );

  @override
  Future<void> signOut() => _guard(() => _client.auth.signOut());

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _client.auth.resetPasswordForEmail(email.trim()));

  static AuthUser? _toUser(sb.User? user) =>
      user == null ? null : AuthUser(id: user.id, email: user.email);

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on sb.AuthException catch (e) {
      throw AuthFailure(messageFor(e.code, e.message));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure('네트워크 연결을 확인한 뒤 다시 시도해 주세요.');
    }
  }

  /// Supabase 오류 코드를 한국어 안내문으로 바꾼다.
  static String messageFor(String? code, String fallback) => switch (code) {
    'invalid_credentials' => '이메일 또는 비밀번호가 올바르지 않아요.',
    'email_not_confirmed' => '이메일 인증이 아직 끝나지 않았어요. 받은 메일함을 확인해 주세요.',
    'user_already_exists' || 'email_exists' => '이미 가입된 이메일이에요. 로그인해 주세요.',
    'weak_password' => '비밀번호가 너무 단순해요. 더 길고 복잡하게 만들어 주세요.',
    'over_email_send_rate_limit' ||
    'over_request_rate_limit' => '요청이 너무 잦아요. 잠시 뒤 다시 시도해 주세요.',
    'signup_disabled' => '지금은 회원가입을 받고 있지 않아요.',
    'email_address_invalid' => '사용할 수 없는 이메일 주소예요.',
    _ => '요청을 처리하지 못했어요. ($fallback)',
  };
}
