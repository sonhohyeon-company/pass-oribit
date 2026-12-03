import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/prose.dart';
import '../../data/models.dart';
import '../../domain/models.dart';
import '../../providers.dart';

/// 단원 정답률을 판단하기에 충분하다고 보는 최소 풀이 수.
const minAttemptsForChapterAccuracy = 3;

/// 학습분석 탭.
///
/// 학습률·정답률·추정 기억 유지도는 서로 다른 지표이므로 항상 따로 보여 준다.
/// 검증된 예측 모델이 없으므로 합격 가능성 수치는 표시하지 않는다.
class AnalyticsTab extends ConsumerWidget {
  const AnalyticsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectStatsProvider);
    final activity = ref.watch(dailyActivityProvider);
    final confidence = ref.watch(confidenceBreakdownProvider);
    final chapters = ref.watch(chapterStatsProvider);
    final averageMs = ref.watch(averageElapsedProvider).value;

    return TabScaffold(
      title: '학습분석',
      children: [
        AsyncView<List<SubjectStats>>(
          value: subjects,
          onRetry: () => ref.invalidate(subjectStatsProvider),
          loadingHeight: 200,
          builder: (list) {
            final attempts = list.fold(0, (sum, s) => sum + s.attemptCount);
            if (attempts == 0) {
              return const AppCard(
                child: EmptyState(
                  icon: Icons.insights_outlined,
                  title: '아직 분석할 기록이 없어요',
                  message: '문제를 풀면 학습률·정답률·기억 유지도를 과목별로 보여 드려요.',
                ),
              );
            }
            return Column(
              children: [
                for (final s in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.md),
                    child: _SubjectCard(stats: s),
                  ),
              ],
            );
          },
        ),
        const _MetricGuide(),
        const SectionTitle('최근 14일 학습량'),
        AsyncView<List<DailyActivity>>(
          value: activity,
          onRetry: () => ref.invalidate(dailyActivityProvider),
          builder: (days) {
            final total = days.fold(0, (sum, d) => sum + d.attemptCount);
            final minutes = days.fold(0, (sum, d) => sum + d.minutes);
            final activeDays = days.where((d) => d.attemptCount > 0).length;
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(label: '푼 문제', value: '$total'),
                      ),
                      Expanded(
                        child: StatTile(label: '학습한 날', value: '$activeDays일'),
                      ),
                      Expanded(
                        child: StatTile(
                          label: '문제당 평균',
                          value: averageMs == null
                              ? '–'
                              : Fmt.seconds(averageMs),
                          hint: '총 ${Fmt.minutes(minutes)}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  MiniBarChart(
                    height: 72,
                    showValues: false,
                    data: [
                      for (final (i, d) in days.indexed)
                        BarDatum(
                          label: i.isEven ? Fmt.shortDate(d.studyDay) : '',
                          value: d.attemptCount,
                          highlight: i == days.length - 1,
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SectionTitle('확신도 분석', subtitle: '정답 여부와 확신도를 함께 보면 약점이 드러나요'),
        AsyncView<List<ConfidenceBreakdown>>(
          value: confidence,
          onRetry: () => ref.invalidate(confidenceBreakdownProvider),
          builder: (rows) => _ConfidenceCard(rows: rows),
        ),
        const SectionTitle('단원별 취약도', subtitle: '정답률이 낮은 단원부터'),
        AsyncView<List<ChapterStats>>(
          value: chapters,
          onRetry: () => ref.invalidate(chapterStatsProvider),
          builder: (list) => _ChapterCard(chapters: list),
        ),
        const SizedBox(height: AppSpace.xl),
        const NoticeBox(
          key: Key('no-pass-probability-notice'),
          message:
              '합격 가능성 예측은 제공하지 않아요. 실제 합격 데이터로 검증한 모델이 준비되기 전에는 '
              '근거 없는 확률을 보여 드리지 않습니다.',
        ),
      ],
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({required this.stats});

  final SubjectStats stats;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      key: Key('subject-stats-${stats.subject.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(stats.subject.name, style: context.text.titleMedium),
          const SizedBox(height: AppSpace.lg),
          _MetricRow(
            label: '학습률',
            value: Fmt.percent(stats.coverage),
            ratio: stats.coverage,
            color: c.brand,
            detail:
                '${stats.attemptedQuestions} / ${stats.totalQuestions}문제 풀어 봄',
          ),
          const SizedBox(height: AppSpace.lg),
          _MetricRow(
            label: '정답률',
            value: Fmt.percent(stats.accuracy),
            ratio: stats.accuracy,
            color: c.success,
            detail: stats.attemptCount == 0
                ? '풀이 기록 없음'
                : '풀이 ${stats.attemptCount}회 중 정답 ${stats.correctCount}회',
          ),
          const SizedBox(height: AppSpace.lg),
          _MetricRow(
            label: '추정 기억 유지도',
            value: Fmt.percent(stats.averageRetention),
            ratio: stats.averageRetention,
            color: c.onBrandSoft,
            detail: stats.averageRetention == null
                ? '풀어 본 문제가 없어요'
                : '풀어 본 문제를 지금 다시 떠올릴 수 있을 것으로 추정한 비율',
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            '확실히 알고 맞힌 문제 ${stats.learnedQuestions} / ${stats.totalQuestions}',
            style: context.text.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
    required this.detail,
  });

  final String label;
  final String value;
  final double? ratio;
  final Color color;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label $value. $detail',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: context.text.bodyMedium)),
                Text(
                  value,
                  style: context.text.titleSmall!.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Meter(value: ratio, color: color),
            const SizedBox(height: 6),
            Prose(
              detail,
              style: context.text.labelSmall!.copyWith(height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

/// 세 지표의 뜻을 설명하는 접이식 안내.
class _MetricGuide extends StatelessWidget {
  const _MetricGuide();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget item(String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.titleSmall),
          const SizedBox(height: 2),
          Text(body, style: context.text.bodySmall),
        ],
      ),
    );
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        key: const Key('metric-guide'),
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        iconColor: c.textSecondary,
        collapsedIconColor: c.textSecondary,
        title: Text('세 지표는 어떻게 다른가요?', style: context.text.labelMedium),
        children: [
          item('학습률', '전체 문제 가운데 한 번이라도 풀어 본 문제의 비율이에요. 얼마나 넓게 봤는지를 뜻해요.'),
          item('정답률', '지금까지의 풀이 가운데 맞힌 풀이의 비율이에요. 찍어서 맞힌 것도 포함돼요.'),
          item(
            '추정 기억 유지도',
            '마지막 복습 이후 지난 시간과 문제별 기억 강도로 계산한 추정값이에요. '
                '실제 시험 점수나 합격 가능성을 뜻하지 않아요.',
          ),
        ],
      ),
    );
  }
}

class _ConfidenceCard extends StatelessWidget {
  const _ConfidenceCard({required this.rows});

  final List<ConfidenceBreakdown> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = rows.fold(0, (sum, r) => sum + r.total);
    if (total == 0) {
      return AppCard(
        child: Text(
          '풀이 기록이 쌓이면 확신도별 정답 비율을 보여 드려요.',
          style: context.text.bodySmall,
        ),
      );
    }
    ConfidenceBreakdown? of(Confidence k) =>
        rows.where((r) => r.confidence == k).firstOrNull;
    final sure = of(Confidence.sure);
    final guess = of(Confidence.guess);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.confidence.description,
                          style: context.text.bodyMedium,
                        ),
                      ),
                      Text(
                        r.total == 0 ? '–' : '정답 ${r.correct} · 오답 ${r.wrong}',
                        style: context.text.labelMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Meter(
                    value: r.total == 0 ? null : r.correct / r.total,
                    color: c.success,
                    height: 6,
                  ),
                ],
              ),
            ),
          if (sure != null && sure.wrong > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm),
              child: NoticeBox(
                tone: PillTone.danger,
                message:
                    '확실하다고 답한 문제 중 ${sure.wrong}개를 틀렸어요. '
                    '잘못 알고 있는 내용일 수 있으니 해설을 다시 확인해 보세요.',
              ),
            ),
          if (guess != null && guess.correct > 0)
            NoticeBox(
              tone: PillTone.warning,
              message:
                  '찍어서 맞힌 풀이가 ${guess.correct}번 있어요. '
                  '이런 문제는 학습 완료로 치지 않고 곧 다시 보여 드려요.',
            ),
        ],
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({required this.chapters});

  final List<ChapterStats> chapters;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final measured = [
      for (final ch in chapters)
        if (ch.attemptCount >= minAttemptsForChapterAccuracy) ch,
    ]..sort((a, b) => a.accuracy!.compareTo(b.accuracy!));
    final pending = chapters.length - measured.length;

    if (measured.isEmpty) {
      return AppCard(
        child: Text(
          '단원마다 $minAttemptsForChapterAccuracy번 이상 풀면 정답률이 낮은 단원부터 보여 드려요.',
          style: context.text.bodySmall,
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final ch in measured)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${ch.subjectName} · ${ch.chapterName}',
                          style: context.text.bodyMedium,
                        ),
                      ),
                      Text(
                        Fmt.percent(ch.accuracy),
                        style: context.text.titleSmall!.copyWith(
                          color: ch.accuracy! < 0.6 ? c.danger : null,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Meter(
                    value: ch.accuracy,
                    color: ch.accuracy! < 0.6 ? c.danger : c.success,
                    height: 6,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '풀이 ${ch.attemptCount}회 · 학습률 ${Fmt.percent(ch.coverage)}',
                    style: context.text.labelSmall,
                  ),
                ],
              ),
            ),
          if (pending > 0)
            Text(
              '풀이가 $minAttemptsForChapterAccuracy번 미만인 단원 $pending개는 '
              '아직 판단하기 일러 제외했어요.',
              style: context.text.labelSmall,
            ),
        ],
      ),
    );
  }
}
