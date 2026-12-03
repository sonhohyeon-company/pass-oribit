import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/prose.dart';
import '../../data/repositories/study_repository.dart';
import '../../domain/models.dart';
import '../../providers.dart';
import 'question_detail_screen.dart';
import 'question_widgets.dart';
import 'session_controller.dart';

/// 세션을 시작한다. 풀 문제가 없으면 안내만 하고 끝낸다.
Future<void> startSession(
  BuildContext context,
  WidgetRef ref, {
  required SessionMode mode,
  required String title,
  required List<String> questionIds,
}) async {
  if (questionIds.isEmpty) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('조건에 맞는 문제가 없어요.')));
    return;
  }
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SessionScreen(
        config: SessionConfig(
          mode: mode,
          title: title,
          questionIds: questionIds,
        ),
      ),
    ),
  );
  // 세션에서 바뀐 기록을 탭 화면들에 반영하고, 로그인 상태면 서버에 올린다.
  ref.read(dataRevisionProvider.notifier).bump();
  unawaited(ref.read(syncControllerProvider.notifier).syncNow());
}

/// 문제풀이 화면. 문제와 선지에 집중하도록 꼭 필요한 요소만 둔다.
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key, required this.config});

  final SessionConfig config;

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen>
    with WidgetsBindingObserver {
  late final SessionController _controller;
  final _scroll = ScrollController();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _controller = SessionController(
      config: widget.config,
      content: ref.read(contentRepositoryProvider),
      study: ref.read(studyRepositoryProvider),
    )..addListener(_onChanged);
    unawaited(_controller.start());
    WidgetsBinding.instance.addObserver(this);
    // 풀이 시간 표시를 1초마다 갱신한다.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _controller.phase == SessionPhase.answering) {
        setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.resume();
    } else {
      _controller.pause();
    }
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {});
    if (_controller.phase == SessionPhase.answering && _scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool get _inProgress =>
      _controller.phase == SessionPhase.answering ||
      _controller.phase == SessionPhase.graded ||
      _controller.phase == SessionPhase.loading;

  Future<void> _confirmExit() async {
    if (!_inProgress || _controller.answered.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('풀이를 그만할까요?'),
        content: Text('지금까지 푼 ${_controller.answered.length}문제는 기록에 남아요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('계속 풀기'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('그만하기'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      await _controller.finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller.phase == SessionPhase.finished) {
      return _ResultView(controller: controller);
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmExit());
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: '그만하기',
            icon: const Icon(Icons.close_rounded),
            onPressed: _confirmExit,
          ),
          titleSpacing: 0,
          title: Text(
            '${(controller.index + 1).clamp(1, controller.total)} / ${controller.total}',
            style: context.text.titleMedium!.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          actions: [
            if (controller.phase == SessionPhase.answering)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    Fmt.timer(controller.elapsed),
                    style: context.text.labelMedium!.copyWith(
                      color: context.colors.textTertiary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            if (controller.current != null) ...[
              IconButton(
                key: const Key('bookmark-button'),
                tooltip: controller.bookmarked ? '북마크 해제' : '북마크',
                icon: Icon(
                  controller.bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: controller.bookmarked ? context.colors.brand : null,
                ),
                onPressed: controller.toggleBookmark,
              ),
              IconButton(
                tooltip: '오류 신고',
                icon: const Icon(Icons.flag_outlined),
                onPressed: () =>
                    showReportSheet(context, ref, controller.current!.id),
              ),
            ],
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: LinearProgressIndicator(
              minHeight: 3,
              value: controller.total == 0
                  ? 0
                  : (controller.index +
                            (controller.phase == SessionPhase.graded ? 1 : 0)) /
                        controller.total,
            ),
          ),
        ),
        body: switch (controller.phase) {
          SessionPhase.error => Center(
            child: ErrorState(
              message: controller.errorMessage ?? '알 수 없는 오류',
              onRetry: () => Navigator.of(context).pop(),
            ),
          ),
          SessionPhase.loading => const Center(
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          _ => _buildQuestion(context),
        },
        bottomNavigationBar: switch (controller.phase) {
          SessionPhase.answering => _ConfidenceBar(controller: controller),
          SessionPhase.graded => _NextBar(controller: controller),
          _ => null,
        },
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final controller = _controller;
    final question = controller.current!;
    final result = controller.result;
    final today = StudyCalendar.studyDay(ref.read(clockProvider).now());
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
      children: [
        PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              QuestionBody(
                question: question,
                selectedIdx: controller.selectedIdx,
                revealAnswer: result != null,
                onSelect: controller.select,
              ),
              if (result != null) ...[
                const SizedBox(height: AppSpace.md),
                ResultBanner(result: result, today: today),
                const SizedBox(height: AppSpace.md),
                ExplanationCard(question: question),
                const SizedBox(height: AppSpace.md),
                AttemptHistorySummary(attempts: controller.previousAttempts),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// 확신도 버튼. 누르면 바로 채점한다.
class _ConfidenceBar extends StatelessWidget {
  const _ConfidenceBar({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasSelection = controller.selectedIdx != null;
    final busy = controller.submitting;
    return _BottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            hasSelection ? '얼마나 확신하나요? 누르면 바로 채점해요.' : '답을 고른 뒤 확신도를 눌러 주세요.',
            style: context.text.labelSmall,
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              for (final confidence in const [
                Confidence.sure,
                Confidence.unsure,
                Confidence.guess,
              ]) ...[
                Expanded(
                  child: FilledButton(
                    key: Key('confidence-${confidence.name}'),
                    style: FilledButton.styleFrom(
                      backgroundColor: confidence == Confidence.sure
                          ? c.brand
                          : c.brandSoft,
                      foregroundColor: confidence == Confidence.sure
                          ? c.onBrand
                          : c.onBrandSoft,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    onPressed: hasSelection && !busy
                        ? () => controller.submit(confidence)
                        : null,
                    child: FittedBox(child: Text(confidence.label)),
                  ),
                ),
                if (confidence != Confidence.guess)
                  const SizedBox(width: AppSpace.sm),
              ],
            ],
          ),
          TextButton(
            key: const Key('confidence-noIdea'),
            onPressed: busy ? null : () => controller.submit(Confidence.noIdea),
            child: Text(
              '전혀 모르겠어요 · 해설 보기',
              style: TextStyle(color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextBar extends StatelessWidget {
  const _NextBar({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    return _BottomBar(
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          key: const Key('next-button'),
          onPressed: controller.next,
          child: Text(controller.isLast ? '결과 보기' : '다음 문제'),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outline)),
      ),
      child: SafeArea(
        top: false,
        child: PageBody(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.page,
            AppSpace.md,
            AppSpace.page,
            AppSpace.sm,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// 세션 결과.
class _ResultView extends ConsumerWidget {
  const _ResultView({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final answered = controller.answered;
    final total = answered.length;
    final correct = controller.correctCount;
    int count(AttemptOutcome o) =>
        answered.where((a) => a.result.outcome == o).length;
    final wrong =
        count(AttemptOutcome.wrong) + count(AttemptOutcome.misconception);
    final retryIds = controller.retryIds;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(controller.config.title),
      ),
      body: total == 0
          ? const Center(
              child: EmptyState(
                icon: Icons.inbox_outlined,
                title: '푼 문제가 없어요',
                message: '문제를 풀면 여기에서 결과를 볼 수 있어요.',
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
              children: [
                PageBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        child: Row(
                          children: [
                            ProgressRing(
                              progress: correct / total,
                              color: c.success,
                              child: Text(
                                Fmt.percent(correct / total),
                                style: context.text.titleLarge,
                              ),
                            ),
                            const SizedBox(width: AppSpace.xl),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$total문제 중 $correct문제 정답',
                                    style: context.text.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '풀이 시간 ${Fmt.seconds(controller.totalElapsedMs)}'
                                    ' · 문제당 ${Fmt.seconds(controller.totalElapsedMs ~/ total)}',
                                    style: context.text.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('확신도로 본 결과', style: context.text.titleSmall),
                            const SizedBox(height: AppSpace.md),
                            _OutcomeRow(
                              '확실히 알고 맞힘',
                              count(AttemptOutcome.solid),
                              c.success,
                            ),
                            _OutcomeRow(
                              '헷갈렸지만 맞힘',
                              count(AttemptOutcome.shaky),
                              c.brand,
                            ),
                            _OutcomeRow(
                              '찍어서 맞힘 (다시 복습)',
                              count(AttemptOutcome.luckyGuess),
                              c.warning,
                            ),
                            _OutcomeRow('틀림', wrong, c.danger),
                          ],
                        ),
                      ),
                      const SectionTitle('문제별 결과'),
                      for (final (i, item) in answered.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.sm),
                          child: AppCard(
                            padding: const EdgeInsets.all(AppSpace.lg),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => QuestionDetailScreen(
                                  questionId: item.question.id,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item.result.isCorrect
                                      ? Icons.check_circle_rounded
                                      : Icons.cancel_rounded,
                                  color: switch (item.result.outcome) {
                                    AttemptOutcome.solid ||
                                    AttemptOutcome.shaky => c.success,
                                    AttemptOutcome.luckyGuess => c.warning,
                                    _ => c.danger,
                                  },
                                  size: 22,
                                ),
                                const SizedBox(width: AppSpace.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Prose(
                                        '${i + 1}. ${Fmt.oneLine(item.question.question.stem)}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.text.bodyMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${item.result.confidence.description}'
                                        ' · ${Fmt.seconds(item.result.elapsedMs)}',
                                        style: context.text.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: c.textTertiary,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: _BottomBar(
        child: Row(
          children: [
            if (retryIds.isNotEmpty) ...[
              Expanded(
                child: OutlinedButton(
                  key: const Key('retry-button'),
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => SessionScreen(
                        config: SessionConfig(
                          mode: SessionMode.wrongOnly,
                          title: '틀린 문제 다시 풀기',
                          questionIds: retryIds,
                        ),
                      ),
                    ),
                  ),
                  child: FittedBox(child: Text('다시 풀기 ${retryIds.length}')),
                ),
              ),
              const SizedBox(width: AppSpace.md),
            ],
            Expanded(
              child: FilledButton(
                key: const Key('done-button'),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('완료'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutcomeRow extends StatelessWidget {
  const _OutcomeRow(this.label, this.count, this.color);

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(child: Text(label, style: context.text.bodyMedium)),
          Text(
            '$count',
            style: context.text.titleSmall!.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// 문항 오류 신고 시트.
Future<void> showReportSheet(
  BuildContext context,
  WidgetRef ref,
  String questionId,
) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ReportSheet(questionId: questionId),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('신고를 접수했어요. 검수 후 반영할게요.')));
  }
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.questionId});

  final String questionId;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  String _type = StudyRepository.reportTypes.keys.first;
  final _message = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(studyRepositoryProvider)
          .reportContent(
            questionId: widget.questionId,
            reportType: _type,
            message: _message.text,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on ArgumentError catch (e) {
      setState(() {
        _sending = false;
        _error = '${e.message}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: PageBody(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('문항 오류 신고', style: context.text.titleLarge),
                const SizedBox(height: AppSpace.lg),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    for (final e in StudyRepository.reportTypes.entries)
                      ChoiceChip(
                        label: Text(e.value),
                        selected: _type == e.key,
                        onSelected: (_) => setState(() => _type = e.key),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                TextField(
                  controller: _message,
                  maxLines: 4,
                  maxLength: 1000,
                  decoration: InputDecoration(
                    hintText: '어떤 부분이 잘못됐는지 알려 주세요. (선택)',
                    errorText: _error,
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                FilledButton(
                  onPressed: _sending ? null : _send,
                  child: const Text('신고하기'),
                ),
                const SizedBox(height: AppSpace.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
