import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/prose.dart';
import '../../data/db/database.dart';
import '../../data/models.dart';
import '../../domain/models.dart';

/// 문항 위쪽의 출처·상태 줄.
class QuestionMeta extends StatelessWidget {
  const QuestionMeta({super.key, required this.question});

  final QuestionDetail question;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (question.question.isSample)
          const Pill('샘플 문항 · 실제 기출 아님', tone: PillTone.warning)
        else
          Pill(question.source.title, tone: PillTone.brand),
        Text(question.sourceLine, style: context.text.labelSmall),
      ],
    );
  }
}

enum ChoiceVisual { idle, selected, correct, wrong, dimmed }

/// 선지 한 줄.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.idx,
    required this.body,
    required this.visual,
    this.onTap,
  });

  final int idx;
  final String body;
  final ChoiceVisual visual;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, border, fg, IconData? icon) = switch (visual) {
      ChoiceVisual.idle => (c.surface, c.outline, c.textPrimary, null),
      ChoiceVisual.selected => (c.brandSoft, c.brand, c.textPrimary, null),
      ChoiceVisual.correct => (
        c.successSoft,
        c.success,
        c.textPrimary,
        Icons.check_circle_rounded,
      ),
      ChoiceVisual.wrong => (
        c.dangerSoft,
        c.danger,
        c.textPrimary,
        Icons.cancel_rounded,
      ),
      ChoiceVisual.dimmed => (c.surface, c.outline, c.textTertiary, null),
    };
    final emphasized =
        visual == ChoiceVisual.selected ||
        visual == ChoiceVisual.correct ||
        visual == ChoiceVisual.wrong;

    return Semantics(
      button: onTap != null,
      selected: visual == ChoiceVisual.selected,
      label: switch (visual) {
        ChoiceVisual.correct => '$idx번, 정답',
        ChoiceVisual.wrong => '$idx번, 내가 고른 오답',
        _ => '$idx번',
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: emphasized ? 1.5 : 1),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: emphasized ? border : null,
                      border: Border.all(
                        color: emphasized ? border : c.textTertiary,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      '$idx',
                      textScaler: TextScaler.noScaling,
                      style: context.text.labelMedium!.copyWith(
                        color: emphasized ? c.surface : c.textSecondary,
                        fontWeight: FontWeight.w600,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Prose(
                      body,
                      style: context.text.bodyLarge!.copyWith(
                        color: fg,
                        height: 1.5,
                      ),
                    ),
                  ),
                  if (icon != null) ...[
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(icon, size: 20, color: border),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 문항 지문 + 선지 목록.
class QuestionBody extends StatelessWidget {
  const QuestionBody({
    super.key,
    required this.question,
    required this.selectedIdx,
    required this.revealAnswer,
    this.onSelect,
  });

  final QuestionDetail question;
  final int? selectedIdx;

  /// 정답을 공개한 상태(채점 후·다시 보기).
  final bool revealAnswer;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    final answer = question.question.answerIdx;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        QuestionMeta(question: question),
        const SizedBox(height: AppSpace.lg),
        Prose(
          question.question.stem,
          style: context.text.bodyLarge!.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w500,
            height: 1.6,
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        for (final choice in question.choices)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ChoiceTile(
              key: Key('choice-${choice.idx}'),
              idx: choice.idx,
              body: choice.body,
              visual: _visual(choice.idx, answer),
              onTap: revealAnswer || onSelect == null
                  ? null
                  : () => onSelect!(choice.idx),
            ),
          ),
      ],
    );
  }

  ChoiceVisual _visual(int idx, int answer) {
    if (!revealAnswer) {
      return idx == selectedIdx ? ChoiceVisual.selected : ChoiceVisual.idle;
    }
    if (idx == answer) return ChoiceVisual.correct;
    if (idx == selectedIdx) return ChoiceVisual.wrong;
    return ChoiceVisual.dimmed;
  }
}

/// 해설 카드. 검수 전 해설에는 그 사실을 표시한다.
class ExplanationCard extends StatelessWidget {
  const ExplanationCard({super.key, required this.question});

  final QuestionDetail question;

  @override
  Widget build(BuildContext context) {
    final explanation = question.explanation;
    final q = question.question;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('해설', style: context.text.titleSmall),
              const SizedBox(width: AppSpace.sm),
              if (explanation != null && explanation.reviewStatus != 'reviewed')
                Pill(
                  explanation.origin == 'sample' ? '검수 전 샘플 해설' : '검수 전 해설',
                  tone: PillTone.warning,
                ),
              const Spacer(),
              Text('정답 ${q.answerIdx}번', style: context.text.labelMedium),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Prose(
            explanation?.body ?? '아직 등록된 해설이 없어요.',
            style: context.text.bodyMedium!.copyWith(
              height: 1.65,
              color: explanation == null ? context.colors.textTertiary : null,
            ),
          ),
          if (q.lawBasisDate != null) ...[
            const SizedBox(height: AppSpace.md),
            NoticeBox(
              icon: Icons.gavel_rounded,
              message:
                  '법령 기준일 ${q.lawBasisDate}. '
                  '${q.lawReviewStatus == 'current' ? '현행 법령 기준으로 검수를 마쳤어요.' : '이후 법령이 개정되었을 수 있고, 현행 기준 검수는 아직 하지 않았어요.'}',
            ),
          ],
        ],
      ),
    );
  }
}

/// 채점 결과 배너.
class ResultBanner extends StatelessWidget {
  const ResultBanner({super.key, required this.result, required this.today});

  final AttemptResult result;

  /// 오늘 학습일(epoch day). 다음 복습일을 "내일" 처럼 표시하는 데 쓴다.
  final int today;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (title, message, tone) = switch (result.outcome) {
      AttemptOutcome.solid => ('정답이에요', '확실히 알고 맞혔어요.', PillTone.success),
      AttemptOutcome.shaky => (
        '정답이에요',
        '헷갈렸던 문제라 조금 일찍 다시 확인할게요.',
        PillTone.success,
      ),
      AttemptOutcome.luckyGuess => (
        '맞혔지만 아직 학습 완료는 아니에요',
        '찍어서 맞힌 문제는 틀린 문제처럼 곧 다시 나와요.',
        PillTone.warning,
      ),
      AttemptOutcome.misconception => (
        '오답이에요',
        '확실하다고 생각했던 내용이에요. 해설을 꼼꼼히 확인해 보세요.',
        PillTone.danger,
      ),
      AttemptOutcome.wrong => (
        '오답이에요',
        '해설을 확인하고 다음 복습 때 다시 도전해요.',
        PillTone.danger,
      ),
    };
    final (bg, fg) = switch (tone) {
      PillTone.success => (c.successSoft, c.success),
      PillTone.warning => (c.warningSoft, c.warning),
      _ => (c.dangerSoft, c.danger),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.lg),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpace.radius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleMedium!.copyWith(color: fg)),
            const SizedBox(height: 4),
            Prose(
              message,
              style: context.text.bodySmall!.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Icon(Icons.event_repeat_rounded, size: 16, color: fg),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '다음 복습 ${Fmt.relativeDay(result.dueDay, today)} · ${Fmt.monthDay(result.dueDay)}',
                    style: context.text.labelMedium!.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 풀이 이력 한 줄 요약.
class AttemptHistorySummary extends StatelessWidget {
  const AttemptHistorySummary({super.key, required this.attempts});

  final List<QuestionAttempt> attempts;

  @override
  Widget build(BuildContext context) {
    if (attempts.isEmpty) {
      return Text('처음 푸는 문제예요.', style: context.text.bodySmall);
    }
    final correct = attempts.where((a) => a.isCorrect).length;
    return Text(
      '이전 풀이 ${attempts.length}회 · 정답 $correct회',
      style: context.text.bodySmall,
    );
  }
}
