import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/db/database.dart';
import '../../data/models.dart';
import '../../domain/models.dart';
import '../../providers.dart';
import 'question_widgets.dart';
import 'session_screen.dart';

class _DetailData {
  const _DetailData({
    required this.question,
    required this.history,
    required this.review,
    required this.bookmarked,
  });

  final QuestionDetail question;
  final List<QuestionAttempt> history;
  final ReviewItem? review;
  final bool bookmarked;
}

final _detailProvider = FutureProvider.autoDispose.family<_DetailData?, String>(
  (ref, id) async {
    ref.watch(dataRevisionProvider);
    final question = await ref.watch(contentRepositoryProvider).question(id);
    if (question == null) return null;
    final study = ref.watch(studyRepositoryProvider);
    return _DetailData(
      question: question,
      history: await study.history(id),
      review: await study.reviewItem(id),
      bookmarked: await study.isBookmarked(id),
    );
  },
);

/// 이미 푼 문항을 정답·해설과 함께 다시 보는 화면(오답노트·북마크·결과에서 진입).
class QuestionDetailScreen extends ConsumerWidget {
  const QuestionDetailScreen({super.key, required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(_detailProvider(questionId));
    final data = value.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('문제 다시 보기'),
        actions: [
          if (data != null) ...[
            IconButton(
              tooltip: data.bookmarked ? '북마크 해제' : '북마크',
              icon: Icon(
                data.bookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: data.bookmarked ? context.colors.brand : null,
              ),
              onPressed: () async {
                await ref
                    .read(studyRepositoryProvider)
                    .toggleBookmark(questionId);
                ref.read(dataRevisionProvider.notifier).bump();
              },
            ),
            IconButton(
              tooltip: '오류 신고',
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => showReportSheet(context, ref, questionId),
            ),
          ],
        ],
      ),
      body: AsyncView<_DetailData?>(
        value: value,
        onRetry: () => ref.invalidate(_detailProvider(questionId)),
        builder: (data) {
          if (data == null) {
            return const Center(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: '문항을 찾을 수 없어요',
                message: '콘텐츠가 갱신되면서 빠진 문항일 수 있어요.',
              ),
            );
          }
          return _DetailBody(data: data);
        },
      ),
      bottomNavigationBar: data == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.surface,
                border: Border(top: BorderSide(color: context.colors.outline)),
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
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('solve-again-button'),
                      onPressed: () => startSession(
                        context,
                        ref,
                        mode: SessionMode.wrongOnly,
                        title: '다시 풀기',
                        questionIds: [questionId],
                      ),
                      child: const Text('이 문제 다시 풀기'),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.data});

  final _DetailData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = StudyCalendar.studyDay(ref.watch(clockProvider).now());
    final review = data.review;
    final last = data.history.isEmpty ? null : data.history.first;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
      children: [
        PageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              QuestionBody(
                question: data.question,
                selectedIdx: last?.selectedIdx,
                revealAnswer: true,
              ),
              const SizedBox(height: AppSpace.md),
              ExplanationCard(question: data.question),
              if (review != null) ...[
                const SizedBox(height: AppSpace.md),
                AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: StatTile(
                          label: '다음 복습',
                          value: Fmt.relativeDay(review.dueDay, today),
                          hint: Fmt.monthDay(review.dueDay),
                        ),
                      ),
                      Expanded(
                        child: StatTile(
                          label: '풀이 횟수',
                          value: '${review.reps}회',
                          hint: '오답 ${review.wrongCount}회',
                        ),
                      ),
                      Expanded(
                        child: StatTile(
                          label: '연속 정답',
                          value: '${review.consecutiveCorrect}회',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (data.history.isNotEmpty) ...[
                const SectionTitle('풀이 기록'),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.xl,
                    vertical: AppSpace.sm,
                  ),
                  child: Column(
                    children: [
                      for (final (i, a) in data.history.indexed) ...[
                        if (i > 0) const Divider(),
                        _HistoryRow(attempt: a),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.attempt});

  final QuestionAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final confidence = Confidence.fromCode(attempt.confidence);
    final outcome = AttemptOutcome.of(
      correct: attempt.isCorrect,
      confidence: confidence,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
      child: Row(
        children: [
          Icon(
            attempt.isCorrect
                ? Icons.check_circle_rounded
                : Icons.cancel_rounded,
            size: 20,
            color: switch (outcome) {
              AttemptOutcome.solid || AttemptOutcome.shaky => c.success,
              AttemptOutcome.luckyGuess => c.warning,
              _ => c.danger,
            },
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              '${Fmt.shortDate(attempt.studyDay)} · ${confidence.description}',
              style: context.text.bodyMedium,
            ),
          ),
          Text(
            attempt.selectedIdx == null
                ? '선택 안 함'
                : '${attempt.selectedIdx}번 · ${Fmt.seconds(attempt.elapsedMs)}',
            style: context.text.labelSmall,
          ),
        ],
      ),
    );
  }
}
