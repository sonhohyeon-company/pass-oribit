import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../providers.dart';
import '../analytics/analytics_tab.dart';
import '../home/home_tab.dart';
import '../mypage/mypage_tab.dart';
import '../practice/practice_tab.dart';
import '../review/review_tab.dart';

/// 하단 탭 순서.
enum ShellTab {
  home('홈', Icons.home_outlined, Icons.home_rounded),
  practice('문제풀이', Icons.edit_note_outlined, Icons.edit_note_rounded),
  review('복습', Icons.autorenew_rounded, Icons.autorenew_rounded),
  analytics('학습분석', Icons.insights_outlined, Icons.insights_rounded),
  myPage('마이페이지', Icons.person_outline_rounded, Icons.person_rounded);

  const ShellTab(this.label, this.icon, this.selectedIcon);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class ShellTabController extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.home;

  void select(ShellTab tab) => state = tab;
}

final shellTabProvider = NotifierProvider<ShellTabController, ShellTab>(
  ShellTabController.new,
);

/// 하단 내비게이션이 있는 메인 화면.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  /// 한 번이라도 연 탭만 만들어 둔다(첫 화면을 빨리 띄우기 위해).
  final _visited = <ShellTab>{ShellTab.home};

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(shellTabProvider);
    _visited.add(tab);
    final c = context.colors;
    // 동기화 컨트롤러를 앱이 떠 있는 동안 살려 둔다. 그래야 마이페이지를 열지 않아도
    // 앱을 켰을 때(이미 로그인된 경우)와 로그인 직후에 자동으로 동기화된다.
    ref.listen(syncControllerProvider, (_, _) {});

    return Scaffold(
      body: IndexedStack(
        index: tab.index,
        children: [
          for (final t in ShellTab.values)
            _visited.contains(t) ? _buildTab(t) : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.outline)),
        ),
        child: NavigationBar(
          selectedIndex: tab.index,
          onDestinationSelected: (i) =>
              ref.read(shellTabProvider.notifier).select(ShellTab.values[i]),
          destinations: [
            for (final t in ShellTab.values)
              NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.selectedIcon),
                label: t.label,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(ShellTab tab) => switch (tab) {
    ShellTab.home => const HomeTab(),
    ShellTab.practice => const PracticeTab(),
    ShellTab.review => const ReviewTab(),
    ShellTab.analytics => const AnalyticsTab(),
    ShellTab.myPage => const MyPageTab(),
  };
}
