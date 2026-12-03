import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/orbit_logo.dart';
import '../../data/models.dart';
import '../../domain/models.dart';
import '../../providers.dart';
import '../mypage/goal_edit_screen.dart';
import '../practice/session_screen.dart';
import '../shell/main_shell.dart';

/// 홈: 오늘 무엇을 얼마나 하면 되는지 한눈에 보여 준다.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(goalProvider).value;
    final plan = ref.watch(todayPlanProvider);
    final summary = ref.watch(homeSummaryProvider);
    final content = ref.watch(contentInfoProvider).value;
    final now = ref.watch(clockProvider).now();

    return TabScaffold(
      title: '홈',
      titleWidget: const FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: OrbitWordmark(),
      ),
      trailing: Text(
        Fmt.fullDate(StudyCalendar.epochDay(now)),
        style: context.text.labelMedium!.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
      children: [
        if (goal != null) _DDayCard(goal: goal, now: now),
        const SizedBox(height: AppSpace.lg),
        AsyncView<TodayPlan>(
          value: plan,
          onRetry: () => ref.invalidate(todayPlanProvider),
          loadingHeight: 220,
          builder: (p) => _TodayCard(plan: p),
        ),
        // 첫 화면은 D-day 와 오늘 할 일에 집중하고, 샘플 안내는 그 바로 아래에 둔다.
        if (content?.containsSample ?? false) ...[
          const SizedBox(height: AppSpace.md),
          const NoticeBox(
            key: Key('sample-banner'),
            tone: PillTone.warning,
            icon: Icons.science_outlined,
            message:
                '지금은 기능 확인용 샘플 문항만 들어 있어요. 실제 기출문제가 아니며, '
                '해설도 전문가 검수를 거치지 않았어요.',
          ),
        ],
        const SectionTitle('최근 학습 현황'),
        AsyncView<HomeSummary>(
          value: summary,
          onRetry: () => ref.invalidate(homeSummaryProvider),
          builder: (s) => _RecentCard(summary: s),
        ),
      ],
    );
  }
}

class _DDayCard extends ConsumerWidget {
  const _DDayCard({required this.goal, required this.now});

  final StudyGoal goal;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final examDay = goal.examDay;
    final examName = ref
        .watch(examTypesProvider)
        .value
        ?.where((t) => t.id == goal.examTypeId)
        .firstOrNull
        ?.name;
    final daysLeft = examDay == null
        ? null
        : examDay - StudyCalendar.epochDay(now);

    void edit() => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => GoalEditScreen(goal: goal)));

    // 카드로 감싸지 않고 바탕 위에 바로 둔다. 화면에서 가장 큰 글자가 D-day 다.
    return AppCard(
      key: const Key('dday-card'),
      onTap: edit,
      color: c.background,
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  examName ?? '목표 시험',
                  style: context.text.labelMedium!.copyWith(
                    color: c.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                if (daysLeft == null)
                  Text('시험일을 정해 주세요', style: context.text.titleLarge)
                else
                  Text(
                    Fmt.dDay(daysLeft),
                    key: const Key('dday-value'),
                    style: context.text.displaySmall!.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  examDay == null
                      ? '시험일에 맞춰 복습 간격을 조정해요'
                      : daysLeft! < 0
                      ? '${Fmt.fullDate(examDay)} · 시험일이 지났어요. 다음 목표를 정해 주세요'
                      : Fmt.fullDate(examDay),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: c.textTertiary),
        ],
      ),
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard({required this.plan});

  final TodayPlan plan;

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final queue = await ref.read(planRepositoryProvider).todayQueue();
    if (!context.mounted) return;
    await startSession(
      context,
      ref,
      mode: SessionMode.today,
      title: '오늘의 학습',
      questionIds: queue,
    );
  }

  Future<void> _replan(WidgetRef ref, PlanIntensity intensity) async {
    await ref.read(planRepositoryProvider).replan(intensity: intensity);
    ref.read(dataRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 이 화면의 주인공. 안쪽은 밤하늘 테마로 그려서 라이트·다크 모두에서 같은 모습이다.
    return Theme(
      data: AppTheme.night,
      child: Builder(builder: (context) => _content(context, ref)),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final started = plan.reviewDone + plan.newDone > 0;
    final nothingToStudy = plan.totalTarget == 0;
    final light = plan.intensity == PlanIntensity.light;

    return AppCard(
      key: const Key('today-card'),
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('오늘의 학습', style: context.text.titleMedium),
              const SizedBox(width: AppSpace.sm),
              if (light) const Pill('가볍게', tone: PillTone.brand),
              const Spacer(),
              if (!plan.isComplete)
                Text(
                  '약 ${Fmt.minutes(plan.estimatedRemainingMinutes)} 남음',
                  style: context.text.labelMedium!.copyWith(
                    color: c.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          Row(
            children: [
              ProgressRing(
                size: 104,
                strokeWidth: 10,
                progress: nothingToStudy ? 0 : plan.progress,
                color: plan.isComplete && !nothingToStudy ? c.success : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${plan.totalDone}',
                      key: const Key('today-done'),
                      style: context.text.headlineSmall!.copyWith(
                        height: 1.1,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      '/ ${plan.totalTarget}',
                      key: const Key('today-target'),
                      style: context.text.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.xl),
              Expanded(
                child: Column(
                  children: [
                    _CountRow(
                      label: '복습',
                      done: plan.reviewDone,
                      target: plan.reviewTarget,
                      color: c.brand,
                    ),
                    const SizedBox(height: AppSpace.lg),
                    _CountRow(
                      label: '새 문제',
                      done: plan.newDone,
                      target: plan.newTarget,
                      color: c.success,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          if (nothingToStudy)
            const NoticeBox(
              message: '오늘 배정할 문제가 없어요. 문제풀이 탭에서 원하는 범위를 골라 풀 수 있어요.',
            )
          else if (plan.isComplete)
            NoticeBox(
              tone: PillTone.success,
              icon: Icons.check_circle_outline_rounded,
              message: '오늘 목표를 마쳤어요. 더 풀고 싶다면 문제풀이 탭에서 이어 가세요.',
            ),
          if (plan.deferredReviews > 0 && !plan.isComplete) ...[
            NoticeBox(
              message:
                  '밀린 복습 ${plan.deferredReviews}문제는 하루에 몰리지 않도록 '
                  '다음 날로 나눠 배정했어요.',
            ),
            const SizedBox(height: AppSpace.sm),
          ],
          if (plan.behindPace && !light) ...[
            NoticeBox(
              tone: PillTone.warning,
              message:
                  '시험 전에 모든 문제를 한 번씩 보려면 하루에 새 문제 '
                  '${plan.requiredNewPerDay}개가 필요해요. 하루 학습 시간을 늘려 보세요.',
            ),
            const SizedBox(height: AppSpace.sm),
          ],
          const SizedBox(height: AppSpace.sm),
          if (plan.isComplete)
            OutlinedButton(
              key: const Key('go-practice-button'),
              onPressed: () =>
                  ref.read(shellTabProvider.notifier).select(ShellTab.practice),
              child: const Text('문제풀이로 이동'),
            )
          else
            FilledButton(
              key: const Key('start-today-button'),
              onPressed: () => _start(context, ref),
              child: Text(
                started
                    ? '이어서 학습 · ${plan.remaining}문제'
                    : '학습 시작 · ${plan.remaining}문제',
              ),
            ),
          if (!plan.isComplete || light)
            TextButton(
              key: const Key('replan-button'),
              onPressed: () => _replan(
                ref,
                light ? PlanIntensity.normal : PlanIntensity.light,
              ),
              child: Text(
                light ? '원래 분량으로 되돌리기' : '오늘은 가볍게 (절반만)',
                style: TextStyle(color: c.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.label,
    required this.done,
    required this.target,
    required this.color,
  });

  final String label;
  final int done;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final shown = done > target ? target : done;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.text.labelMedium!.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            Text(
              '$shown / $target',
              style: context.text.titleSmall!.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Meter(value: target == 0 ? 0 : shown / target, color: color, height: 6),
      ],
    );
  }
}

class _RecentCard extends ConsumerWidget {
  const _RecentCard({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = summary.recentDays;
    final today = days.isEmpty ? null : days.last.studyDay;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatTile(
                  label: '연속 학습',
                  value: '${summary.streakDays}일',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: '오늘 푼 문제',
                  value: '${summary.todayAttempts}',
                  hint: summary.todayAttempts == 0
                      ? null
                      : '정답 ${summary.todayCorrect}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: '오늘 학습 시간',
                  value: Fmt.minutes((summary.todayElapsedMs / 60000).round()),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          if (summary.totalAttempts == 0)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpace.sm),
              child: NoticeBox(message: '아직 학습 기록이 없어요. 첫 문제를 풀면 여기에 쌓여요.'),
            )
          else
            MiniBarChart(
              height: 72,
              data: [
                for (final d in days)
                  BarDatum(
                    label: Fmt.weekday(d.studyDay),
                    value: d.attemptCount,
                    highlight: d.studyDay == today,
                  ),
              ],
            ),
          if (summary.totalAttempts > 0) ...[
            const SizedBox(height: AppSpace.sm),
            Text('최근 7일 동안 푼 문제 수', style: context.text.labelSmall),
          ],
        ],
      ),
    );
  }
}
