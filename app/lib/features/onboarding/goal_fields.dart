import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/prose.dart';
import '../../data/db/database.dart';
import '../../data/models.dart';
import '../../domain/exam_config.dart';
import '../../domain/models.dart';
import '../../domain/planner/daily_planner.dart';
import '../../providers.dart';

/// 목표 입력 화면(온보딩·목표 수정)에 필요한 기준 데이터.
class GoalFormData {
  const GoalFormData({
    required this.examTypes,
    required this.sessions,
    required this.versions,
    required this.subjects,
    required this.questionCounts,
    required this.today,
  });

  final List<ExamType> examTypes;

  /// 시험 종류 id → 시험 일정.
  final Map<String, List<ExamSession>> sessions;
  final List<ExamVersionConfig> versions;
  final List<Subject> subjects;

  /// 과목 id → 등록된 문항 수.
  final Map<String, int> questionCounts;

  /// 오늘 날짜(epoch day, 달력 기준).
  final int today;

  /// 문항이 등록되어 지금 선택할 수 있는 과목.
  List<Subject> get availableSubjects => [
    for (final s in subjects)
      if (s.isActive && (questionCounts[s.id] ?? 0) > 0) s,
  ];

  /// [examTypeId] 시험(어느 연도 구성이든)에 나오는 과목. 시험을 고르기 전이면 전체.
  List<Subject> subjectsFor(String? examTypeId) {
    final codes = {
      for (final v in versions)
        if (v.examTypeId == examTypeId)
          for (final s in v.structure) s.subjectCode,
    };
    return codes.isEmpty
        ? subjects
        : [
            for (final s in subjects)
              if (codes.contains(s.code)) s,
          ];
  }
}

final goalFormDataProvider = FutureProvider<GoalFormData>((ref) async {
  final content = ref.watch(contentRepositoryProvider);
  final examTypes = await content.examTypes();
  final subjects = await content.subjects(activeOnly: false);
  final stats = await ref.watch(statsRepositoryProvider).subjectStats([
    for (final s in subjects) s.id,
  ]);
  return GoalFormData(
    examTypes: examTypes,
    sessions: {
      for (final t in examTypes) t.id: await content.examSessions(t.id),
    },
    versions: await content.examVersions(),
    subjects: subjects,
    questionCounts: {for (final s in stats) s.subject.id: s.totalQuestions},
    today: StudyCalendar.epochDay(ref.watch(clockProvider).now()),
  );
});

/// 입력 중인 목표.
class GoalDraft {
  const GoalDraft({
    this.examTypeId,
    this.examDay,
    this.examDayDecided = false,
    this.subjectIds = const {},
    this.dailyMinutes = 60,
    this.targetScore = 85,
    this.level = StudyLevel.basic,
  });

  factory GoalDraft.fromGoal(StudyGoal goal) => GoalDraft(
    examTypeId: goal.examTypeId,
    examDay: goal.examDay,
    examDayDecided: true,
    subjectIds: goal.subjectIds.toSet(),
    dailyMinutes: goal.dailyMinutes,
    targetScore: goal.targetScore,
    level: goal.level,
  );

  final String? examTypeId;
  final int? examDay;

  /// 시험일 단계에서 선택을 마쳤는지("아직 정하지 않았어요" 포함).
  final bool examDayDecided;
  final Set<String> subjectIds;
  final int dailyMinutes;
  final int targetScore;
  final StudyLevel level;

  GoalDraft copyWith({
    String? examTypeId,
    int? examDay,
    bool clearExamDay = false,
    bool? examDayDecided,
    Set<String>? subjectIds,
    int? dailyMinutes,
    int? targetScore,
    StudyLevel? level,
  }) => GoalDraft(
    examTypeId: examTypeId ?? this.examTypeId,
    examDay: clearExamDay ? null : (examDay ?? this.examDay),
    examDayDecided: examDayDecided ?? this.examDayDecided,
    subjectIds: subjectIds ?? this.subjectIds,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    targetScore: targetScore ?? this.targetScore,
    level: level ?? this.level,
  );

  /// 저장할 수 있는 목표로 바꾼다. 과목은 [order] 순서로 정렬한다.
  StudyGoal toGoal(List<Subject> order) => StudyGoal(
    examTypeId: examTypeId ?? '',
    examDay: examDay,
    subjectIds: [
      for (final s in order)
        if (subjectIds.contains(s.id)) s.id,
    ],
    dailyMinutes: dailyMinutes,
    targetScore: targetScore,
    level: level,
  );
}

typedef DraftChanged = ValueChanged<GoalDraft>;

/// 목표 시험·직렬 선택.
class ExamTypeField extends StatelessWidget {
  const ExamTypeField({
    super.key,
    required this.data,
    required this.draft,
    required this.onChanged,
  });

  final GoalFormData data;
  final GoalDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final t in data.examTypes)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: ChoiceCard(
              key: Key('exam-type-${t.code}'),
              title: t.name,
              selected: draft.examTypeId == t.id,
              onTap: () => onChanged(
                // 시험이 바뀌면 고른 시험 일정이 맞지 않을 수 있어 다시 고르게 하고,
                // 새 시험에 없는 과목은 뺀다.
                draft.examTypeId == t.id
                    ? draft
                    : draft.copyWith(
                        examTypeId: t.id,
                        clearExamDay: true,
                        examDayDecided: false,
                        subjectIds: {
                          for (final s in data.subjectsFor(t.id))
                            if (draft.subjectIds.contains(s.id)) s.id,
                        },
                      ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 시험일 선택: 등록된 시험 일정, 직접 입력, 미정.
class ExamDayField extends StatelessWidget {
  const ExamDayField({
    super.key,
    required this.data,
    required this.draft,
    required this.onChanged,
  });

  final GoalFormData data;
  final GoalDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final upcoming = <(ExamSession, int)>[
      for (final s in data.sessions[draft.examTypeId] ?? const <ExamSession>[])
        if (Fmt.parseIsoDate(s.writtenExamDate) case final int day
            when day >= data.today)
          (s, day),
    ];
    final sessionDays = {for (final (_, day) in upcoming) day};
    final custom =
        draft.examDayDecided &&
        draft.examDay != null &&
        !sessionDays.contains(draft.examDay);

    Future<void> pickDate() async {
      final initial = draft.examDay ?? data.today + 180;
      final picked = await showDatePicker(
        context: context,
        initialDate: StudyCalendar.dateOf(
          initial < data.today ? data.today : initial,
        ),
        firstDate: StudyCalendar.dateOf(data.today),
        lastDate: StudyCalendar.dateOf(data.today + 365 * 5),
        helpText: '필기시험일 선택',
      );
      if (picked != null) {
        onChanged(
          draft.copyWith(
            examDay: StudyCalendar.epochDay(picked),
            examDayDecided: true,
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (session, day) in upcoming)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: ChoiceCard(
              key: Key('exam-session-${session.year}'),
              title: session.name,
              subtitle:
                  '${Fmt.fullDate(day)} · ${Fmt.dDay(day - data.today)}'
                  '${session.dateStatus == 'confirmed' ? '' : ' · 공고 확인 필요'}',
              selected: draft.examDayDecided && draft.examDay == day,
              onTap: () =>
                  onChanged(draft.copyWith(examDay: day, examDayDecided: true)),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: ChoiceCard(
            key: const Key('exam-day-custom'),
            title: '날짜 직접 선택',
            subtitle: custom ? Fmt.fullDate(draft.examDay!) : null,
            selected: custom,
            onTap: pickDate,
          ),
        ),
        ChoiceCard(
          key: const Key('exam-day-undecided'),
          title: '아직 정하지 않았어요',
          subtitle: '나중에 마이페이지에서 정할 수 있어요',
          selected: draft.examDayDecided && draft.examDay == null,
          onTap: () => onChanged(
            draft.copyWith(clearExamDay: true, examDayDecided: true),
          ),
        ),
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: AppSpace.md),
          const NoticeBox(
            message: '시험 일정은 바뀔 수 있어요. 응시 전 인사혁신처·지자체 공고를 꼭 확인해 주세요.',
          ),
        ],
      ],
    );
  }
}

/// 학습 과목 선택. 문항이 아직 없는 과목은 준비 중으로 보여 준다.
class SubjectsField extends StatelessWidget {
  const SubjectsField({
    super.key,
    required this.data,
    required this.draft,
    required this.onChanged,
  });

  final GoalFormData data;
  final GoalDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    final available = {for (final s in data.availableSubjects) s.id};
    return Column(
      children: [
        for (final s in data.subjectsFor(draft.examTypeId))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: ChoiceCard(
              key: Key('subject-${s.code}'),
              multi: true,
              enabled: available.contains(s.id),
              title: s.name,
              subtitle: available.contains(s.id)
                  ? '${data.questionCounts[s.id]}문제'
                  : '준비 중',
              selected: draft.subjectIds.contains(s.id),
              onTap: () {
                final next = {...draft.subjectIds};
                if (!next.remove(s.id)) next.add(s.id);
                onChanged(draft.copyWith(subjectIds: next));
              },
            ),
          ),
      ],
    );
  }
}

/// 하루 학습 시간 선택.
class DailyMinutesField extends StatelessWidget {
  const DailyMinutesField({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  static const options = [20, 30, 45, 60, 90, 120, 180];

  final GoalDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final m in options)
          ChoiceChip(
            key: Key('minutes-$m'),
            label: Text(Fmt.minutes(m)),
            selected: draft.dailyMinutes == m,
            onSelected: (_) => onChanged(draft.copyWith(dailyMinutes: m)),
          ),
      ],
    );
  }
}

/// 목표 점수 선택(과목 평균, 100점 만점).
class TargetScoreField extends StatelessWidget {
  const TargetScoreField({
    super.key,
    required this.draft,
    required this.onChanged,
  });

  final GoalDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('${draft.targetScore}', style: context.text.headlineMedium),
            const SizedBox(width: 4),
            Text('점', style: context.text.titleMedium),
            const SizedBox(width: AppSpace.sm),
            Text('과목 평균 · 100점 만점', style: context.text.labelSmall),
          ],
        ),
        Slider(
          key: const Key('target-score-slider'),
          value: draft.targetScore.toDouble(),
          min: 60,
          max: 100,
          divisions: 8,
          label: '${draft.targetScore}점',
          onChanged: (v) => onChanged(draft.copyWith(targetScore: v.round())),
        ),
      ],
    );
  }
}

/// 현재 학습 수준 선택.
class LevelField extends StatelessWidget {
  const LevelField({super.key, required this.draft, required this.onChanged});

  final GoalDraft draft;
  final DraftChanged onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final level in StudyLevel.values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: ChoiceCard(
              key: Key('level-${level.code}'),
              title: level.label,
              subtitle: level.description,
              selected: draft.level == level,
              onTap: () => onChanged(draft.copyWith(level: level)),
            ),
          ),
      ],
    );
  }
}

/// 입력한 목표로 계산한 하루 학습 계획 미리보기.
class PlanPreview {
  const PlanPreview({
    required this.plan,
    required this.daysToExam,
    required this.unseen,
    required this.version,
  });

  final DailyPlan plan;
  final int? daysToExam;
  final int unseen;
  final ExamVersionConfig? version;
}

/// [draft] 대로 저장했을 때의 하루 학습량을 실제 플래너로 계산한다.
Future<PlanPreview> computePlanPreview(
  WidgetRef ref,
  GoalFormData data,
  GoalDraft draft,
) async {
  final plans = ref.read(planRepositoryProvider);
  final subjectIds = draft.subjectIds.toList();
  final unseen = await plans.unseenCount(subjectIds);
  final due = await plans.dueCount(subjectIds);
  final examDay = draft.examDay;
  final daysToExam = examDay == null ? null : examDay - data.today;
  final plan = const DailyPlanner().plan(
    PlanInput(
      dailyMinutes: draft.dailyMinutes,
      secondsPerQuestion: await plans.secondsPerQuestion(draft.level),
      dueCount: due,
      unseenCount: unseen,
      daysToExam: daysToExam,
      maxReviewsPerDay: plans.maxReviewsPerDay,
    ),
  );
  final examTypeId = draft.examTypeId;
  return PlanPreview(
    plan: plan,
    daysToExam: daysToExam,
    unseen: unseen,
    version: examTypeId == null
        ? null
        : resolveExamVersion(
            data.versions,
            examTypeId: examTypeId,
            year: examDay == null
                ? StudyCalendar.dateOf(data.today).year
                : StudyCalendar.dateOf(examDay).year,
          ),
  );
}

/// 계획 미리보기 카드.
class PlanPreviewCard extends StatelessWidget {
  const PlanPreviewCard({super.key, required this.preview});

  final PlanPreview preview;

  @override
  Widget build(BuildContext context) {
    final plan = preview.plan;
    final days = preview.daysToExam;
    final version = preview.version;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatTile(
                      label: '하루 학습량',
                      value: '${plan.total}문제',
                      hint: '약 ${Fmt.minutes(plan.estimatedMinutes)}',
                    ),
                  ),
                  Expanded(
                    child: StatTile(
                      label: '시험까지',
                      value: days == null ? '미정' : Fmt.dDay(days),
                      hint: '남은 새 문제 ${preview.unseen}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.lg),
              Prose(
                '복습할 문제가 생기면 복습을 먼저 배정하고, 남는 시간에 새 문제를 풀어요. '
                '분량은 매일 학습 기록에 맞춰 다시 계산해요.',
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
        if (plan.behindPace) ...[
          const SizedBox(height: AppSpace.md),
          NoticeBox(
            tone: PillTone.warning,
            message:
                '시험 전에 모든 문제를 한 번씩 보려면 하루에 새 문제 ${plan.requiredNewPerDay}개가 필요해요. '
                '하루 학습 시간을 늘리면 여유가 생겨요.',
          ),
        ],
        if (version != null) ...[
          const SizedBox(height: AppSpace.md),
          ExamVersionCard(version: version),
        ],
      ],
    );
  }
}

/// 적용되는 시험 구성(과목·문항 수·시간) 안내.
class ExamVersionCard extends StatelessWidget {
  const ExamVersionCard({super.key, required this.version});

  final ExamVersionConfig version;

  @override
  Widget build(BuildContext context) {
    final range = version.validToYear == null
        ? '${version.validFromYear}년부터'
        : '${version.validFromYear}~${version.validToYear}년';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('필기시험 구성 ($range)', style: context.text.titleSmall),
              ),
              if (!version.verified)
                const Pill('공고 확인 필요', tone: PillTone.warning),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final s in version.structure)
                Pill('${s.subjectName} ${s.questionCount}문항'),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            '총 ${version.totalQuestions}문항 · ${version.totalMinutes}분',
            style: context.text.bodyMedium,
          ),
          if (version.sourceNote case final String note) ...[
            const SizedBox(height: AppSpace.sm),
            Prose(note, style: context.text.bodySmall!.copyWith(height: 1.5)),
          ],
        ],
      ),
    );
  }
}
