import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/prose.dart';
import '../../data/models.dart';
import '../../domain/models.dart';
import '../../providers.dart';
import '../practice/question_detail_screen.dart';
import '../practice/session_screen.dart';

/// 한 번의 복습 세션에 넣는 최대 문항 수(지치지 않는 분량으로 끊는다).
const reviewSessionSize = 30;

/// 복습 탭: 오늘 복습할 문제, 앞으로의 복습 일정, 오답노트·북마크.
class ReviewTab extends ConsumerWidget {
  const ReviewTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(reviewOverviewProvider);
    return TabScaffold(
      title: '복습',
      children: [
        AsyncView<ReviewOverview>(
          value: overview,
          onRetry: () => ref.invalidate(reviewOverviewProvider),
          loadingHeight: 240,
          builder: (o) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _DueCard(overview: o),
              const SectionTitle('앞으로 7일 복습 예정'),
              _ForecastCard(overview: o),
              const SectionTitle('모아 보기'),
              _ListEntry(
                kind: ReviewListKind.wrong,
                icon: Icons.edit_off_outlined,
                count: o.wrongUnresolved,
                caption: '아직 확실히 맞히지 못한 문제',
              ),
              _ListEntry(
                kind: ReviewListKind.unstable,
                icon: Icons.help_outline_rounded,
                count: o.unstableCorrect,
                caption: '맞혔지만 찍었거나 헷갈린 문제',
              ),
              _ListEntry(
                kind: ReviewListKind.bookmarks,
                icon: Icons.bookmark_border_rounded,
                count: o.bookmarks,
                caption: '직접 표시해 둔 문제',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DueCard extends ConsumerWidget {
  const _DueCard({required this.overview});

  final ReviewOverview overview;

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final ids = await ref.read(selectedSubjectIdsProvider.future);
    final limit =
        ref.read(entitlementProvider).maxAdaptiveReviewsPerDay ??
        reviewSessionSize;
    final queue = await ref
        .read(planRepositoryProvider)
        .dueQuestionIds(
          ids,
          limit: limit < reviewSessionSize ? limit : reviewSessionSize,
        );
    if (!context.mounted) return;
    await startSession(
      context,
      ref,
      mode: SessionMode.review,
      title: '복습',
      questionIds: queue,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final due = overview.dueToday;
    return AppCard(
      key: const Key('due-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('오늘 복습할 문제', style: context.text.labelMedium),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$due',
                key: const Key('due-count'),
                style: context.text.headlineMedium!.copyWith(
                  color: due == 0 ? c.textTertiary : c.brand,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Text('문제', style: context.text.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Prose(
            overview.trackedItems == 0
                ? '문제를 풀면 결과와 확신도에 따라 다음 복습일이 정해져요.'
                : due == 0
                ? '오늘 복습할 문제를 모두 마쳤어요. 복습 일정이 잡힌 문제는 ${overview.trackedItems}개예요.'
                : '기억이 흐려질 시점이 된 문제예요. 오래 밀린 문제부터 나와요.',
            style: context.text.bodySmall,
          ),
          if (due > 0) ...[
            const SizedBox(height: AppSpace.lg),
            FilledButton(
              key: const Key('start-review-button'),
              onPressed: () => _start(context, ref),
              child: Text(
                due > reviewSessionSize
                    ? '복습 시작 · $reviewSessionSize문제씩'
                    : '복습 시작 · $due문제',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.overview});

  final ReviewOverview overview;

  @override
  Widget build(BuildContext context) {
    final total = overview.forecast.fold(0, (sum, e) => sum + e.$2);
    return AppCard(
      child: total == 0
          ? Text('앞으로 7일 안에 예정된 복습이 없어요.', style: context.text.bodySmall)
          : MiniBarChart(
              height: 64,
              data: [
                for (final (i, (day, count)) in overview.forecast.indexed)
                  BarDatum(
                    label: i == 0 ? '내일' : Fmt.shortDate(day),
                    value: count,
                    highlight: i == 0,
                  ),
              ],
            ),
    );
  }
}

class _ListEntry extends StatelessWidget {
  const _ListEntry({
    required this.kind,
    required this.icon,
    required this.count,
    required this.caption,
  });

  final ReviewListKind kind;
  final IconData icon;
  final int count;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: AppCard(
        key: Key('review-list-${kind.name}'),
        padding: const EdgeInsets.all(AppSpace.lg),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ReviewListScreen(kind: kind)),
        ),
        child: Row(
          children: [
            Icon(icon, color: c.textSecondary),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(kind.label, style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  Text(caption, style: context.text.labelSmall),
                ],
              ),
            ),
            Text(
              '$count',
              style: context.text.titleMedium!.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// 오답노트·불안정한 정답·북마크 목록.
class ReviewListScreen extends ConsumerStatefulWidget {
  const ReviewListScreen({super.key, required this.kind});

  final ReviewListKind kind;

  @override
  ConsumerState<ReviewListScreen> createState() => _ReviewListScreenState();
}

class _ReviewListScreenState extends ConsumerState<ReviewListScreen> {
  /// 오답노트에서 이미 해결한(확실히 맞힌) 문제도 함께 볼지.
  bool _showResolved = false;

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final value = ref.watch(reviewListProvider(kind));
    final today = StudyCalendar.studyDay(ref.watch(clockProvider).now());

    return Scaffold(
      appBar: AppBar(title: Text(kind.label)),
      body: AsyncView<List<QuestionListItem>>(
        value: value,
        onRetry: () => ref.invalidate(reviewListProvider(kind)),
        builder: (all) {
          final items = kind == ReviewListKind.wrong && !_showResolved
              ? [
                  for (final i in all)
                    if (!i.isResolved) i,
                ]
              : all;
          final resolvedCount = all.where((i) => i.isResolved).length;
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
            children: [
              PageBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (kind == ReviewListKind.wrong && resolvedCount > 0)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilterChip(
                          key: const Key('show-resolved-chip'),
                          label: Text('해결한 문제도 보기 ($resolvedCount)'),
                          selected: _showResolved,
                          onSelected: (v) => setState(() => _showResolved = v),
                        ),
                      ),
                    if (items.isEmpty)
                      EmptyState(
                        icon: Icons.inbox_outlined,
                        title: switch (kind) {
                          ReviewListKind.wrong => '남아 있는 오답이 없어요',
                          ReviewListKind.unstable => '불안정한 정답이 없어요',
                          ReviewListKind.bookmarks => '북마크한 문제가 없어요',
                        },
                        message: switch (kind) {
                          ReviewListKind.wrong =>
                            '틀린 문제는 확실히 알고 맞힐 때까지 여기에 남아요.',
                          ReviewListKind.unstable =>
                            '찍거나 헷갈린 채로 맞힌 문제가 여기에 모여요.',
                          ReviewListKind.bookmarks =>
                            '문제 화면의 북마크 버튼으로 다시 볼 문제를 표시해 보세요.',
                        },
                      )
                    else ...[
                      const SizedBox(height: AppSpace.sm),
                      FilledButton.tonal(
                        key: const Key('solve-list-button'),
                        onPressed: () => startSession(
                          context,
                          ref,
                          mode: kind == ReviewListKind.bookmarks
                              ? SessionMode.bookmarks
                              : SessionMode.wrongOnly,
                          title: '${kind.label} 다시 풀기',
                          questionIds: [
                            for (final i in items.take(reviewSessionSize))
                              i.questionId,
                          ],
                        ),
                        child: Text(
                          items.length > reviewSessionSize
                              ? '$reviewSessionSize문제 다시 풀기'
                              : '${items.length}문제 다시 풀기',
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.sm),
                          child: _QuestionRow(item: item, today: today),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({required this.item, required this.today});

  final QuestionListItem item;
  final int today;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dueDay = item.dueDay;
    return AppCard(
      key: Key('question-row-${item.questionId}'),
      padding: const EdgeInsets.all(AppSpace.lg),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => QuestionDetailScreen(questionId: item.questionId),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Fmt.oneLine(item.stem),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium,
          ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (item.isSample) const Pill('샘플', tone: PillTone.warning),
              if (item.wrongCount > 0)
                Pill('오답 ${item.wrongCount}회', tone: PillTone.danger),
              if (item.isResolved)
                const Pill('해결', tone: PillTone.success)
              else if (item.lastCorrect == true && item.lastConfidence != null)
                Pill(item.lastConfidence!.label, tone: PillTone.warning),
              Text(
                [
                  item.subjectName,
                  ?item.chapterName,
                  if (dueDay != null) '복습 ${Fmt.relativeDay(dueDay, today)}',
                ].join(' · '),
                style: context.text.labelSmall!.copyWith(color: c.textTertiary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
