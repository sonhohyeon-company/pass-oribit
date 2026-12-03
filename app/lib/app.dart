import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/common.dart';
import 'core/widgets/orbit_logo.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/main_shell.dart';
import 'providers.dart';

class PassOrbitApp extends ConsumerWidget {
  const PassOrbitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(uiSettingsProvider);
    return MaterialApp(
      title: '합격궤도',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ui.themeMode,
      scrollBehavior: const _NoOverscrollBehavior(),
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        // 시스템 글자 크기 × 앱 설정 배율. 레이아웃이 깨지지 않는 범위로 제한한다.
        final media = MediaQuery.of(context);
        final scale = (media.textScaler.scale(1) * ui.textScale).clamp(
          0.85,
          1.6,
        );
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        );
      },
      home: const RootGate(),
    );
  }
}

/// 스크롤 끝에서 화면이 늘어나는 효과(안드로이드 기본)를 끄고, 끝에서 그대로 멈추게 한다.
class _NoOverscrollBehavior extends MaterialScrollBehavior {
  const _NoOverscrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}

/// 앱 상태에 따라 시작 화면 / 온보딩 / 메인 화면을 고른다.
class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boot = ref.watch(bootstrapProvider);
    final Widget child = boot.when(
      skipLoadingOnReload: true,
      loading: () => const SplashScreen(),
      error: (error, _) => _BootError(
        message: '학습 콘텐츠를 준비하지 못했어요.\n$error',
        onRetry: () => ref.invalidate(bootstrapProvider),
      ),
      data: (_) {
        final goal = ref.watch(goalProvider);
        return goal.when(
          skipLoadingOnReload: true,
          loading: () => const SplashScreen(),
          error: (error, _) => _BootError(
            message: '학습 정보를 불러오지 못했어요.\n$error',
            onRetry: () => ref.invalidate(goalProvider),
          ),
          data: (g) => g == null ? const OnboardingScreen() : const MainShell(),
        );
      },
    );
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: KeyedSubtree(key: ValueKey(child.runtimeType), child: child),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const OrbitLogo(size: 72),
            const SizedBox(height: AppSpace.lg),
            Text('합격궤도', style: context.text.headlineSmall),
            const SizedBox(height: 4),
            Text('PASS ORBIT', style: context.text.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _BootError extends StatelessWidget {
  const _BootError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ErrorState(message: message, onRetry: onRetry),
        ),
      ),
    );
  }
}
