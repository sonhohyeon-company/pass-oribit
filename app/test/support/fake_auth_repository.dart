import 'dart:async';

import 'package:pass_orbit/data/auth/auth_repository.dart';

/// 메모리 안에서 동작하는 가짜 인증 서버.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.requireEmailConfirmation = false, this.onUser});

  /// 가입 후 메일 인증을 거쳐야 로그인되는 설정.
  final bool requireEmailConfirmation;

  /// 로그인 상태가 바뀔 때 불린다(가짜 서버의 요청 주체를 맞추는 데 쓴다).
  final void Function(AuthUser? user)? onUser;

  final _accounts = <String, ({String id, String password})>{};
  final _changes = StreamController<AuthUser?>.broadcast();
  final List<String> passwordResets = [];

  /// true 면 모든 요청이 네트워크 오류로 실패한다.
  bool offline = false;

  AuthUser? _user;

  /// 미리 가입된 계정을 만든다.
  void addAccount(String email, String password, {required String id}) =>
      _accounts[email] = (id: id, password: password);

  /// 앱을 켜기 전에 이미 로그인돼 있던 상태를 만든다(저장된 세션 복원).
  void restoreSession(String email) {
    final account = _accounts[email]!;
    _user = AuthUser(id: account.id, email: email);
    onUser?.call(_user);
  }

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get userChanges => _changes.stream;

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    _checkOnline();
    if (_accounts.containsKey(email)) {
      throw const AuthFailure('이미 가입된 이메일이에요. 로그인해 주세요.');
    }
    final id = 'user-${_accounts.length + 1}';
    _accounts[email] = (id: id, password: password);
    if (requireEmailConfirmation) return SignUpResult.confirmationRequired;
    _set(AuthUser(id: id, email: email));
    return SignUpResult.signedIn;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    _checkOnline();
    final account = _accounts[email];
    if (account == null || account.password != password) {
      throw const AuthFailure('이메일 또는 비밀번호가 올바르지 않아요.');
    }
    _set(AuthUser(id: account.id, email: email));
  }

  @override
  Future<void> signOut() async => _set(null);

  @override
  Future<void> sendPasswordReset(String email) async {
    _checkOnline();
    passwordResets.add(email);
  }

  void _checkOnline() {
    if (offline) throw const AuthFailure('네트워크 연결을 확인한 뒤 다시 시도해 주세요.');
  }

  void _set(AuthUser? user) {
    _user = user;
    onUser?.call(user);
    _changes.add(user);
  }
}
