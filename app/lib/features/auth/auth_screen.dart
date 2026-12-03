import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/orbit_logo.dart';
import '../../data/auth/auth_repository.dart';
import '../../providers.dart';

/// 이메일 로그인·회원가입.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _signUp = false;
  bool _busy = false;
  bool _obscure = true;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final auth = ref.read(authRepositoryProvider);
    final email = _email.text.trim();
    try {
      if (_signUp) {
        final result = await auth.signUp(
          email: email,
          password: _password.text,
        );
        if (result == SignUpResult.confirmationRequired) {
          setState(() {
            _busy = false;
            _signUp = false;
            _info = '인증 메일을 보냈어요. 메일의 링크를 누른 뒤 로그인해 주세요.';
          });
          return;
        }
      } else {
        await auth.signIn(email: email, password: _password.text);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on AuthFailure catch (e) {
      setState(() {
        _busy = false;
        _error = e.message;
      });
    } catch (_) {
      setState(() {
        _busy = false;
        _error = '요청을 처리하지 못했어요. 네트워크 연결을 확인해 주세요.';
      });
    }
  }

  Future<void> _resetPassword() async {
    final message = AuthRepository.validateEmail(_email.text);
    if (message != null) {
      setState(() => _error = '비밀번호를 재설정할 이메일을 먼저 입력해 주세요.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .sendPasswordReset(_email.text.trim());
      setState(() {
        _busy = false;
        _info = '비밀번호 재설정 메일을 보냈어요.';
      });
    } on AuthFailure catch (e) {
      setState(() {
        _busy = false;
        _error = e.message;
      });
    } catch (_) {
      setState(() {
        _busy = false;
        _error = '요청을 처리하지 못했어요. 네트워크 연결을 확인해 주세요.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final configured = ref.watch(authRepositoryProvider).isConfigured;
    return Scaffold(
      appBar: AppBar(title: Text(_signUp ? '회원가입' : '로그인')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
        children: [
          PageBody(
            child: !configured
                ? const EmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: '서버가 설정되지 않은 빌드예요',
                    message:
                        '학습 기록은 이 기기에만 저장돼요.\n'
                        '서버 주소와 키를 넣어 빌드하면 로그인과 동기화를 쓸 수 있어요.',
                  )
                : Form(
                    key: _form,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: OrbitLogo(size: 44),
                          ),
                          const SizedBox(height: AppSpace.lg),
                          Text(
                            _signUp ? '계정을 만들어 학습 기록을 지켜요' : '다시 만나서 반가워요',
                            style: context.text.headlineSmall,
                          ),
                          const SizedBox(height: AppSpace.sm),
                          Text(
                            '로그인하면 학습 기록을 서버에 보관하고 다른 기기에서 이어서 볼 수 있어요.',
                            style: context.text.bodySmall,
                          ),
                          const SizedBox(height: AppSpace.xxl),
                          TextFormField(
                            key: const Key('auth-email'),
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            autocorrect: false,
                            decoration: const InputDecoration(labelText: '이메일'),
                            validator: AuthRepository.validateEmail,
                          ),
                          const SizedBox(height: AppSpace.md),
                          TextFormField(
                            key: const Key('auth-password'),
                            controller: _password,
                            obscureText: _obscure,
                            textInputAction: _signUp
                                ? TextInputAction.next
                                : TextInputAction.done,
                            autofillHints: [
                              _signUp
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            decoration: InputDecoration(
                              labelText: '비밀번호',
                              helperText: _signUp ? '8자 이상' : null,
                              suffixIcon: IconButton(
                                tooltip: _obscure ? '비밀번호 보기' : '비밀번호 숨기기',
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: _signUp
                                ? AuthRepository.validatePassword
                                : (v) => (v ?? '').isEmpty
                                      ? '비밀번호를 입력해 주세요.'
                                      : null,
                            onFieldSubmitted: (_) {
                              if (!_signUp) _submit();
                            },
                          ),
                          if (_signUp) ...[
                            const SizedBox(height: AppSpace.md),
                            TextFormField(
                              key: const Key('auth-password-confirm'),
                              controller: _confirm,
                              obscureText: _obscure,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: '비밀번호 확인',
                              ),
                              validator: (v) =>
                                  v == _password.text ? null : '비밀번호가 서로 달라요.',
                              onFieldSubmitted: (_) => _submit(),
                            ),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: AppSpace.md),
                            NoticeBox(message: _error!, tone: PillTone.danger),
                          ],
                          if (_info != null) ...[
                            const SizedBox(height: AppSpace.md),
                            NoticeBox(message: _info!, tone: PillTone.success),
                          ],
                          const SizedBox(height: AppSpace.xl),
                          FilledButton(
                            key: const Key('auth-submit'),
                            onPressed: _busy ? null : _submit,
                            child: Text(_signUp ? '가입하기' : '로그인'),
                          ),
                          const SizedBox(height: AppSpace.sm),
                          TextButton(
                            key: const Key('auth-toggle'),
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _signUp = !_signUp;
                                    _error = null;
                                    _info = null;
                                  }),
                            child: Text(
                              _signUp ? '이미 계정이 있어요 · 로그인' : '처음이에요 · 회원가입',
                            ),
                          ),
                          if (!_signUp)
                            TextButton(
                              onPressed: _busy ? null : _resetPassword,
                              child: Text(
                                '비밀번호를 잊었어요',
                                style: TextStyle(
                                  color: context.colors.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
