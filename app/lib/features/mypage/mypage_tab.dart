import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/orbit_logo.dart';
import '../../data/auth/auth_repository.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../auth/auth_screen.dart';
import '../onboarding/goal_fields.dart';
import 'goal_edit_screen.dart';
import 'plan_screen.dart';

/// 이 기기의 동기화 상태.
class _DeviceSync {
  const _DeviceSync({required this.boundUserId, required this.pending});

  /// 기기 기록이 연결된 계정. 한 번도 동기화하지 않았으면 null.
  final String? boundUserId;

  /// 아직 서버에 올리지 않은 변경 수.
  final int pending;
}

final _deviceSyncProvider = FutureProvider<_DeviceSync>((ref) async {
  ref.watch(dataRevisionProvider);
  ref.watch(syncControllerProvider);
  final service = ref.watch(syncServiceProvider);
  if (service == null) return const _DeviceSync(boundUserId: null, pending: 0);
  return _DeviceSync(
    boundUserId: await service.boundUserId(),
    pending: await service.pendingCount(),
  );
});

/// 마이페이지: 계정, 학습 목표, 화면 설정, 이용권, 데이터 관리.
class MyPageTab extends ConsumerWidget {
  const MyPageTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(goalProvider).value;
    return TabScaffold(
      title: '마이페이지',
      children: [
        const _AccountCard(),
        const SectionTitle('학습 목표'),
        if (goal != null) _GoalCard(goal: goal),
        const SectionTitle('화면'),
        const _DisplayCard(),
        const SectionTitle('서비스'),
        _MenuCard(
          items: [
            _MenuItem(
              key: const Key('menu-plan'),
              icon: Icons.workspace_premium_outlined,
              label: '이용권',
              value: ref.watch(entitlementProvider).isMvpOpenAccess
                  ? '시범 운영 · 전체 개방'
                  : ref.watch(entitlementProvider).tier.label,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PlanScreen()),
              ),
            ),
            _MenuItem(
              key: const Key('menu-content'),
              icon: Icons.library_books_outlined,
              label: '콘텐츠 정보',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ContentInfoScreen(),
                ),
              ),
            ),
            _MenuItem(
              key: const Key('menu-licenses'),
              icon: Icons.description_outlined,
              label: '오픈소스 라이선스',
              onTap: () => showLicensePage(
                context: context,
                applicationName: AppInfo.name,
                applicationVersion: AppInfo.version,
                applicationIcon: const Padding(
                  padding: EdgeInsets.all(AppSpace.md),
                  child: OrbitLogo(size: 48),
                ),
              ),
            ),
          ],
        ),
        const SectionTitle('데이터'),
        const _ResetCard(),
        const SizedBox(height: AppSpace.xl),
        Center(
          child: Text(
            '${AppInfo.name} ${AppInfo.version}',
            style: context.text.labelSmall,
          ),
        ),
      ],
    );
  }
}

class _AccountCard extends ConsumerWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final auth = ref.watch(authRepositoryProvider);
    final user = ref.watch(authUserProvider).value;
    final sync = ref.watch(syncControllerProvider);
    final device = ref.watch(_deviceSyncProvider).value;

    if (!auth.isConfigured) {
      return const AppCard(
        key: Key('account-local-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AccountHeader(
              icon: Icons.smartphone_rounded,
              title: '기기 저장 모드',
              subtitle: '학습 기록을 이 기기에만 저장하고 있어요',
            ),
            SizedBox(height: AppSpace.md),
            NoticeBox(
              message:
                  '이 빌드에는 서버 주소가 설정되지 않아 로그인과 기기 간 동기화를 쓸 수 없어요. '
                  '앱을 지우면 기록도 함께 사라져요.',
            ),
          ],
        ),
      );
    }

    if (user == null) {
      return AppCard(
        key: const Key('account-signed-out-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _AccountHeader(
              icon: Icons.person_outline_rounded,
              title: '로그인하지 않았어요',
              subtitle: '로그인하면 학습 기록을 서버에 보관해요',
            ),
            const SizedBox(height: AppSpace.lg),
            FilledButton(
              key: const Key('sign-in-button'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
              ),
              child: const Text('로그인 · 회원가입'),
            ),
          ],
        ),
      );
    }

    final lastSynced = sync.lastSyncedAt;
    final status = sync.syncing
        ? '동기화 중…'
        : sync.accountMismatch
        ? '동기화 중지됨'
        : sync.error != null
        ? '동기화 실패'
        : lastSynced == null
        ? '아직 동기화하지 않았어요'
        : '마지막 동기화 ${_clock(lastSynced)}';
    final pending = device?.pending ?? 0;

    return AppCard(
      key: const Key('account-signed-in-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AccountHeader(
            icon: Icons.person_rounded,
            title: user.email ?? '로그인됨',
            subtitle: pending > 0 ? '$status · 올릴 변경 $pending건' : status,
          ),
          if (sync.accountMismatch) ...[
            const SizedBox(height: AppSpace.md),
            const NoticeBox(
              tone: PillTone.warning,
              message:
                  '이 기기에는 다른 계정의 학습 기록이 있어요. 기록이 섞이지 않도록 동기화를 멈췄어요. '
                  '이 계정으로 계속하려면 기기의 기록을 지우고 계정의 기록을 불러와야 해요.',
            ),
            const SizedBox(height: AppSpace.sm),
            OutlinedButton(
              key: const Key('replace-local-button'),
              onPressed: () => _confirmReplace(context, ref),
              child: const Text('기기 기록 지우고 계정 기록 불러오기'),
            ),
          ] else if (sync.error != null) ...[
            const SizedBox(height: AppSpace.md),
            NoticeBox(tone: PillTone.danger, message: sync.error!),
          ],
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('sync-now-button'),
                  onPressed: sync.syncing || sync.accountMismatch
                      ? null
                      : () =>
                            ref.read(syncControllerProvider.notifier).syncNow(),
                  child: const Text('지금 동기화'),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: TextButton(
                  key: const Key('sign-out-button'),
                  onPressed: () => _signOut(context, ref),
                  child: Text('로그아웃', style: TextStyle(color: c.textSecondary)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _clock(int epochMs) {
    final t = DateTime.fromMillisecondsSinceEpoch(epochMs).toLocal();
    return '${t.month}/${t.day} ${t.hour}:${t.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(
      context,
      title: '로그아웃할까요?',
      message: '기기에 있는 학습 기록은 그대로 남고, 다시 로그인하면 이어서 동기화해요.',
      action: '로그아웃',
    );
    if (!ok) return;
    try {
      await ref.read(authRepositoryProvider).signOut();
    } on AuthFailure catch (e) {
      if (context.mounted) _toast(context, e.message);
    }
  }

  Future<void> _confirmReplace(BuildContext context, WidgetRef ref) async {
    final ok = await _confirm(
      context,
      title: '기기의 기록을 지울까요?',
      message:
          '이 기기에 저장된 학습 기록(이전 계정의 기록)을 모두 지우고, '
          '지금 로그인한 계정의 기록을 서버에서 불러와요. 되돌릴 수 없어요.',
      action: '지우고 불러오기',
      destructive: true,
    );
    if (!ok) return;
    await ref.read(syncControllerProvider.notifier).replaceLocalWithAccount();
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: c.brandSoft, shape: BoxShape.circle),
          child: Icon(icon, color: c.onBrandSoft, size: 22),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium,
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: context.text.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard({required this.goal});

  final StudyGoal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examName = ref
        .watch(examTypesProvider)
        .value
        ?.where((t) => t.id == goal.examTypeId)
        .firstOrNull
        ?.name;
    final subjects = ref.watch(subjectStatsProvider).value;
    final examDay = goal.examDay;
    final today = StudyCalendar.epochDay(ref.watch(clockProvider).now());

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label, style: context.text.bodySmall),
          ),
          Expanded(child: Text(value, style: context.text.bodyMedium)),
        ],
      ),
    );

    return AppCard(
      key: const Key('goal-card'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => GoalEditScreen(goal: goal)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row('목표 시험', examName ?? '–'),
          row(
            '시험일',
            examDay == null
                ? '아직 정하지 않았어요'
                : '${Fmt.fullDate(examDay)} · ${Fmt.dDay(examDay - today)}',
          ),
          row(
            '과목',
            subjects == null
                ? '–'
                : subjects.map((s) => s.subject.name).join(', '),
          ),
          row('하루 학습', Fmt.minutes(goal.dailyMinutes)),
          row('목표 점수', '${goal.targetScore}점'),
          row('현재 수준', goal.level.label),
          const SizedBox(height: AppSpace.sm),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '수정하기',
              style: context.text.labelMedium!.copyWith(
                color: context.colors.brand,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DisplayCard extends ConsumerWidget {
  const _DisplayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(uiSettingsProvider);
    final controller = ref.read(uiSettingsProvider.notifier);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('테마', style: context.text.labelMedium),
          const SizedBox(height: AppSpace.sm),
          SegmentedButton<ThemeMode>(
            key: const Key('theme-mode'),
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('시스템')),
              ButtonSegment(value: ThemeMode.light, label: Text('라이트')),
              ButtonSegment(value: ThemeMode.dark, label: Text('다크')),
            ],
            selected: {ui.themeMode},
            onSelectionChanged: (v) => controller.setThemeMode(v.first),
          ),
          const SizedBox(height: AppSpace.lg),
          Text('글자 크기', style: context.text.labelMedium),
          const SizedBox(height: AppSpace.sm),
          SegmentedButton<double>(
            key: const Key('text-scale'),
            showSelectedIcon: false,
            segments: [
              for (final (scale, label) in UiSettings.textScales)
                ButtonSegment(
                  value: scale,
                  label: FittedBox(child: Text(label)),
                ),
            ],
            selected: {ui.textScale},
            onSelectionChanged: (v) => controller.setTextScale(v.first),
          ),
          const SizedBox(height: AppSpace.sm),
          Text('기기의 글자 크기 설정에 더해 적용돼요.', style: context.text.labelSmall),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem({
    required this.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final Key key;
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0)
              const Divider(indent: AppSpace.xl, endIndent: AppSpace.xl),
            InkWell(
              key: item.key,
              onTap: item.onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.xl,
                  vertical: AppSpace.lg,
                ),
                child: Row(
                  children: [
                    Icon(item.icon, color: c.textSecondary, size: 22),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Text(item.label, style: context.text.bodyLarge),
                    ),
                    if (item.value != null)
                      Flexible(
                        child: Text(
                          item.value!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelMedium,
                        ),
                      ),
                    Icon(Icons.chevron_right_rounded, color: c.textTertiary),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResetCard extends ConsumerWidget {
  const _ResetCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final device = ref.watch(_deviceSyncProvider).value;
    // 서버에 올라간 기록은 이 화면에서 지울 수 없다. 기기만 지우면 다음 동기화 때
    // 되살아나므로, 계정에 연결된 기기에서는 초기화를 막는다.
    final bound = device?.boundUserId != null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('학습 기록 초기화', style: context.text.titleSmall),
          const SizedBox(height: 4),
          Text(
            bound
                ? '계정과 동기화한 기록은 아직 앱에서 초기화할 수 없어요.'
                : '풀이 기록·복습 일정·북마크를 모두 지워요. 학습 목표는 그대로 남아요.',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: AppSpace.md),
          OutlinedButton(
            key: const Key('reset-button'),
            style: OutlinedButton.styleFrom(foregroundColor: c.danger),
            onPressed: bound
                ? null
                : () async {
                    final ok = await _confirm(
                      context,
                      title: '학습 기록을 모두 지울까요?',
                      message: '풀이 기록, 복습 일정, 북마크가 사라지고 되돌릴 수 없어요.',
                      action: '모두 지우기',
                      destructive: true,
                    );
                    if (!ok) return;
                    await ref.read(studyRepositoryProvider).resetLearningData();
                    ref.read(dataRevisionProvider.notifier).bump();
                    if (context.mounted) _toast(context, '학습 기록을 지웠어요.');
                  },
            child: const Text('초기화'),
          ),
        ],
      ),
    );
  }
}

/// 콘텐츠 정보: 번들 버전, 문항 수, 적용 중인 시험 구성.
class ContentInfoScreen extends ConsumerWidget {
  const ContentInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(contentInfoProvider);
    final version = ref.watch(examVersionProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('콘텐츠 정보')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AsyncView(
                  value: info,
                  onRetry: () => ref.invalidate(contentInfoProvider),
                  builder: (i) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: StatTile(
                                label: '등록 문항',
                                value: '${i.questionCount}',
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: StatTile(
                                label: '콘텐츠 버전',
                                value: i.version ?? '–',
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i.containsSample) ...[
                        const SizedBox(height: AppSpace.md),
                        const NoticeBox(
                          tone: PillTone.warning,
                          icon: Icons.science_outlined,
                          message:
                              '현재 문항은 기능 확인을 위해 직접 만든 샘플이에요. 실제 기출문제가 아니고, '
                              '해설도 전문가 검수를 거치지 않았어요. 실제 기출문제는 이용 조건을 '
                              '확인한 뒤 검수를 거쳐 등록할 예정이에요.',
                        ),
                      ],
                    ],
                  ),
                ),
                if (version != null) ...[
                  const SizedBox(height: AppSpace.md),
                  ExamVersionCard(version: version),
                ],
                const SizedBox(height: AppSpace.md),
                const NoticeBox(
                  icon: Icons.gavel_rounded,
                  message:
                      '법령이 바뀌어도 정답을 자동으로 바꾸지 않아요. 개정 영향이 있는 문항은 '
                      '검수 후에 반영하고, 문항마다 법령 기준일을 표시해요.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('취소'),
        ),
        FilledButton(
          key: const Key('confirm-action'),
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: context.colors.danger,
                  foregroundColor: Colors.white,
                )
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return result ?? false;
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
