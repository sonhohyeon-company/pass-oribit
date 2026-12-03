import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/prose.dart';
import '../../data/models.dart';
import '../../data/repositories/content_repository.dart';
import '../../domain/models.dart';
import '../../providers.dart';
import 'session_screen.dart';

/// 문제풀이 탭: 원하는 범위를 직접 골라 푼다.
class PracticeTab extends ConsumerWidget {
  const PracticeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectStatsProvider);
    final sources = ref.watch(sourceSummariesProvider);
    final overview = ref.watch(reviewOverviewProvider).value;

    Future<void> quick(SessionMode mode) async {
      final ids = await ref.read(selectedSubjectIdsProvider.future);
      final plans = ref.read(planRepositoryProvider);
      final (title, queue) = switch (mode) {
        SessionMode.wrongOnly => (
          '오답 다시 풀기',
          await plans.unresolvedWrongIds(ids, limit: 20),
        ),
        SessionMode.bookmarks => ('북마크 풀이', await plans.bookmarkedIds()),
        _ => (
          '랜덤 풀이',
          await plans.practiceQueue(
            PracticeFilter(
              subjectIds: ids,
              shuffle: true,
              limit: 10,
              seed: ref.read(clockProvider).now().millisecondsSinceEpoch,
            ),
          ),
        ),
      };
      if (!context.mounted) return;
      await startSession(
        context,
        ref,
        mode: mode,
        title: title,
        questionIds: queue,
      );
    }

    return TabScaffold(
      title: '문제풀이',
      children: [
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                key: const Key('quick-random'),
                icon: Icons.shuffle_rounded,
                label: '랜덤 10문제',
                onTap: () => quick(SessionMode.random),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: _QuickAction(
                key: const Key('quick-wrong'),
                icon: Icons.replay_rounded,
                label: '오답만',
                badge: overview?.wrongUnresolved,
                onTap: () => quick(SessionMode.wrongOnly),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: _QuickAction(
                key: const Key('quick-bookmarks'),
                icon: Icons.bookmark_border_rounded,
                label: '북마크',
                badge: overview?.bookmarks,
                onTap: () => quick(SessionMode.bookmarks),
              ),
            ),
          ],
        ),
        const SectionTitle('과목·단원별'),
        AsyncView<List<SubjectStats>>(
          value: subjects,
          onRetry: () => ref.invalidate(subjectStatsProvider),
          builder: (list) => list.isEmpty
              ? const EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: '선택한 과목이 없어요',
                  message: '마이페이지에서 학습 과목을 선택해 주세요.',
                )
              : Column(
                  children: [
                    for (final s in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.sm),
                        child: AppCard(
                          key: Key('subject-${s.subject.id}'),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SubjectScreen(
                                subjectId: s.subject.id,
                                subjectName: s.subject.name,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      s.subject.name,
                                      style: context.text.titleMedium,
                                    ),
                                  ),
                                  Text(
                                    '${s.attemptedQuestions} / ${s.totalQuestions}문제',
                                    style: context.text.labelMedium,
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: context.colors.textTertiary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpace.md),
                              Meter(value: s.coverage),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SectionTitle('연도·회차별'),
        AsyncView<List<SourceSummary>>(
          value: sources,
          onRetry: () => ref.invalidate(sourceSummariesProvider),
          builder: (list) => list.isEmpty
              ? const EmptyState(
                  icon: Icons.folder_open_outlined,
                  title: '등록된 문제가 없어요',
                )
              : Column(
                  children: [
                    for (final s in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.sm),
                        child: AppCard(
                          key: Key('source-${s.source.id}'),
                          padding: const EdgeInsets.all(AppSpace.lg),
                          onTap: () async {
                            final ids = await ref.read(
                              selectedSubjectIdsProvider.future,
                            );
                            if (!context.mounted) return;
                            await showPracticeSetup(
                              context,
                              ref,
                              mode: SessionMode.year,
                              title: s.source.title,
                              subjectIds: ids,
                              sourceId: s.source.id,
                            );
                          },
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Prose(
                                      s.source.title,
                                      style: context.text.titleSmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        if (s.source.isSample) ...[
                                          const Pill(
                                            '샘플',
                                            tone: PillTone.warning,
                                          ),
                                          const SizedBox(width: AppSpace.sm),
                                        ],
                                        Flexible(
                                          child: Text(
                                            '${s.questionCount}문제 · ${s.attemptedCount}문제 풀이',
                                            style: context.text.labelSmall,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: context.colors.textTertiary,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpace.lg),
        const NoticeBox(message: '시간 제한이 있는 실전 모드(모의고사)는 다음 단계에서 제공할 예정이에요.'),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpace.lg,
        horizontal: AppSpace.sm,
      ),
      child: Column(
        children: [
          Icon(icon, color: c.brand),
          const SizedBox(height: AppSpace.sm),
          FittedBox(child: Text(label, style: context.text.labelMedium)),
          const SizedBox(height: 2),
          Text(
            badge == null ? ' ' : '$badge문제',
            style: context.text.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// 과목 화면: 과목 전체 또는 단원을 골라 푼다.
class SubjectScreen extends ConsumerWidget {
  const SubjectScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  final String subjectId;
  final String subjectName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapters = ref.watch(chapterStatsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(subjectName)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.tonal(
                  key: const Key('subject-all-button'),
                  onPressed: () => showPracticeSetup(
                    context,
                    ref,
                    mode: SessionMode.subject,
                    title: subjectName,
                    subjectIds: [subjectId],
                  ),
                  child: const Text('과목 전체에서 풀기'),
                ),
                const SectionTitle('단원'),
                AsyncView<List<ChapterStats>>(
                  value: chapters,
                  onRetry: () => ref.invalidate(chapterStatsProvider),
                  builder: (all) {
                    final list = [
                      for (final ch in all)
                        if (ch.subjectId == subjectId) ch,
                    ];
                    if (list.isEmpty) {
                      return const EmptyState(
                        icon: Icons.list_alt_outlined,
                        title: '등록된 단원이 없어요',
                      );
                    }
                    return Column(
                      children: [
                        for (final ch in list)
                          Padding(
                            padding: const EdgeInsets.only(bottom: AppSpace.sm),
                            child: AppCard(
                              key: Key('chapter-${ch.chapterId}'),
                              padding: const EdgeInsets.all(AppSpace.lg),
                              onTap: () => showPracticeSetup(
                                context,
                                ref,
                                mode: SessionMode.chapter,
                                title: ch.chapterName,
                                subjectIds: [subjectId],
                                chapterId: ch.chapterId,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          ch.chapterName,
                                          style: context.text.titleSmall,
                                        ),
                                      ),
                                      Text(
                                        '${ch.attemptedQuestions} / ${ch.totalQuestions}',
                                        style: context.text.labelMedium,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpace.sm),
                                  Meter(value: ch.coverage, height: 6),
                                  const SizedBox(height: AppSpace.sm),
                                  Text(
                                    ch.accuracy == null
                                        ? '아직 풀지 않았어요'
                                        : '정답률 ${Fmt.percent(ch.accuracy)}',
                                    style: context.text.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 풀이 범위·문항 수·순서를 정하는 시트.
Future<void> showPracticeSetup(
  BuildContext context,
  WidgetRef ref, {
  required SessionMode mode,
  required String title,
  required List<String> subjectIds,
  String? chapterId,
  String? sourceId,
}) async {
  final filter = await showModalBottomSheet<PracticeFilter>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PracticeSetupSheet(
      title: title,
      subjectIds: subjectIds,
      chapterId: chapterId,
      sourceId: sourceId,
    ),
  );
  if (filter == null || !context.mounted) return;
  final ids = await ref.read(planRepositoryProvider).practiceQueue(filter);
  if (!context.mounted) return;
  await startSession(context, ref, mode: mode, title: title, questionIds: ids);
}

class _PracticeSetupSheet extends ConsumerStatefulWidget {
  const _PracticeSetupSheet({
    required this.title,
    required this.subjectIds,
    this.chapterId,
    this.sourceId,
  });

  final String title;
  final List<String> subjectIds;
  final String? chapterId;
  final String? sourceId;

  @override
  ConsumerState<_PracticeSetupSheet> createState() =>
      _PracticeSetupSheetState();
}

class _PracticeSetupSheetState extends ConsumerState<_PracticeSetupSheet> {
  PracticeScope _scope = PracticeScope.all;
  int? _limit = 10;
  bool _shuffle = false;
  int? _available;

  @override
  void initState() {
    super.initState();
    _count();
  }

  PracticeFilter _filter({bool forCount = false}) => PracticeFilter(
    subjectIds: widget.subjectIds,
    chapterId: widget.chapterId,
    sourceId: widget.sourceId,
    scope: _scope,
    shuffle: !forCount && _shuffle,
    limit: forCount ? null : _limit,
    seed: ref.read(clockProvider).now().millisecondsSinceEpoch,
  );

  Future<void> _count() async {
    setState(() => _available = null);
    final ids = await ref
        .read(planRepositoryProvider)
        .practiceQueue(_filter(forCount: true));
    if (mounted) setState(() => _available = ids.length);
  }

  @override
  Widget build(BuildContext context) {
    final available = _available;
    final count = available == null
        ? null
        : (_limit == null || _limit! > available ? available : _limit!);
    return SafeArea(
      child: PageBody(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.title, style: context.text.titleLarge),
              const SizedBox(height: AppSpace.xl),
              Text('범위', style: context.text.labelMedium),
              const SizedBox(height: AppSpace.sm),
              SegmentedButton<PracticeScope>(
                showSelectedIcon: false,
                segments: [
                  for (final s in PracticeScope.values)
                    ButtonSegment(value: s, label: Text(s.label)),
                ],
                selected: {_scope},
                onSelectionChanged: (v) {
                  setState(() => _scope = v.first);
                  _count();
                },
              ),
              const SizedBox(height: AppSpace.lg),
              Text('문항 수', style: context.text.labelMedium),
              const SizedBox(height: AppSpace.sm),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 10, label: Text('10문제')),
                  ButtonSegment(value: 20, label: Text('20문제')),
                  ButtonSegment(value: 0, label: Text('전체')),
                ],
                selected: {_limit ?? 0},
                onSelectionChanged: (v) =>
                    setState(() => _limit = v.first == 0 ? null : v.first),
              ),
              const SizedBox(height: AppSpace.lg),
              Text('순서', style: context.text.labelMedium),
              const SizedBox(height: AppSpace.sm),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('순서대로')),
                  ButtonSegment(value: true, label: Text('랜덤')),
                ],
                selected: {_shuffle},
                onSelectionChanged: (v) => setState(() => _shuffle = v.first),
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton(
                key: const Key('practice-start-button'),
                onPressed: count == null || count == 0
                    ? null
                    : () => Navigator.of(context).pop(_filter()),
                child: Text(switch (count) {
                  null => '확인 중…',
                  0 => '조건에 맞는 문제가 없어요',
                  _ => '$count문제 풀기',
                }),
              ),
              const SizedBox(height: AppSpace.lg),
            ],
          ),
        ),
      ),
    );
  }
}
