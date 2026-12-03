import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/orbit_logo.dart';
import '../../core/widgets/prose.dart';
import '../../providers.dart';
import '../auth/auth_screen.dart';
import 'goal_fields.dart';

enum _Step { welcome, exam, examDay, subjects, minutes, level, preview }

/// 처음 실행했을 때 목표를 입력받아 개인별 학습 계획을 만든다.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Step _step = _Step.welcome;
  GoalDraft _draft = const GoalDraft();
  Future<PlanPreview>? _preview;
  bool _saving = false;
  String? _error;

  void _update(GoalDraft draft) => setState(() => _draft = draft);

  bool _canContinue(GoalFormData data) => switch (_step) {
    _Step.welcome => true,
    _Step.exam => _draft.examTypeId != null,
    _Step.examDay => _draft.examDayDecided,
    _Step.subjects => _draft.subjectIds.isNotEmpty,
    _Step.minutes => true,
    _Step.level => true,
    _Step.preview => !_saving,
  };

  void _back() {
    if (_step.index == 0) return;
    setState(() {
      _step = _Step.values[_step.index - 1];
      _error = null;
    });
  }

  Future<void> _next(GoalFormData data) async {
    if (_step != _Step.preview) {
      setState(() {
        _step = _Step.values[_step.index + 1];
        if (_step == _Step.preview) {
          _preview = computePlanPreview(ref, data, _draft);
        }
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(goalRepositoryProvider).save(_draft.toGoal(data.subjects));
      // 목표가 생기면 RootGate 가 메인 화면으로 바꾼다.
      ref.read(dataRevisionProvider.notifier).bump();
    } on ArgumentError catch (e) {
      setState(() {
        _saving = false;
        _error = '${e.message}';
      });
    } catch (e) {
      setState(() {
        _saving = false;
        _error = '저장하지 못했어요. 다시 시도해 주세요.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(goalFormDataProvider);
    return PopScope(
      canPop: _step == _Step.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: AsyncView<GoalFormData>(
            value: form,
            onRetry: () => ref.invalidate(goalFormDataProvider),
            builder: (data) => Column(
              children: [
                if (_step != _Step.welcome) _buildHeader(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.xl),
                    children: [PageBody(child: _buildStep(context, data))],
                  ),
                ),
                PageBody(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.page,
                    AppSpace.sm,
                    AppSpace.page,
                    AppSpace.lg,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_error != null) ...[
                        NoticeBox(message: _error!, tone: PillTone.danger),
                        const SizedBox(height: AppSpace.md),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('onboarding-next'),
                          onPressed: _canContinue(data)
                              ? () => _next(data)
                              : null,
                          child: Text(switch (_step) {
                            _Step.welcome => '시작하기',
                            _Step.preview => '이 계획으로 시작',
                            _ => '다음',
                          }),
                        ),
                      ),
                      if (_step == _Step.welcome &&
                          ref.watch(authRepositoryProvider).isConfigured)
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const AuthScreen(),
                            ),
                          ),
                          child: const Text('이미 계정이 있어요'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final total = _Step.values.length - 1;
    return PageBody(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.sm,
        AppSpace.sm,
        AppSpace.page,
        0,
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('onboarding-back'),
            tooltip: '이전',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _back,
          ),
          Expanded(
            child: Semantics(
              label: '$total단계 중 ${_step.index}단계',
              child: Meter(value: _step.index / total, height: 4),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Text('${_step.index}/$total', style: context.text.labelSmall),
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, GoalFormData data) {
    switch (_step) {
      case _Step.welcome:
        return const _Welcome();
      case _Step.exam:
        return _StepBody(
          title: '어떤 시험을 준비하나요?',
          message: '시험에 맞는 과목과 일정으로 계획을 세워요.',
          child: ExamTypeField(data: data, draft: _draft, onChanged: _update),
        );
      case _Step.examDay:
        return _StepBody(
          title: '시험일은 언제인가요?',
          message: '시험일이 가까워질수록 복습 간격을 촘촘하게 조정해요.',
          child: ExamDayField(data: data, draft: _draft, onChanged: _update),
        );
      case _Step.subjects:
        return _StepBody(
          title: '어떤 과목을 학습할까요?',
          message: '여러 과목을 함께 고를 수 있어요.',
          child: SubjectsField(data: data, draft: _draft, onChanged: _update),
        );
      case _Step.minutes:
        return _StepBody(
          title: '하루에 얼마나 풀 수 있나요?',
          message: '기출문제 풀이와 복습에 쓸 수 있는 시간을 골라 주세요. 무리하지 않는 분량으로 나눠요.',
          child: DailyMinutesField(draft: _draft, onChanged: _update),
        );
      case _Step.level:
        return _StepBody(
          title: '목표와 현재 수준을 알려 주세요',
          message: '처음 학습량을 정하는 데만 쓰고, 이후에는 실제 풀이 기록으로 맞춰요.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('목표 점수', style: context.text.titleSmall),
              const SizedBox(height: AppSpace.sm),
              TargetScoreField(draft: _draft, onChanged: _update),
              const SizedBox(height: AppSpace.lg),
              Text('현재 수준', style: context.text.titleSmall),
              const SizedBox(height: AppSpace.md),
              LevelField(draft: _draft, onChanged: _update),
            ],
          ),
        );
      case _Step.preview:
        return _StepBody(
          title: '학습 계획이 준비됐어요',
          message: '입력한 내용으로 계산한 하루 학습량이에요. 언제든 바꿀 수 있어요.',
          child: FutureBuilder<PlanPreview>(
            future: _preview,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return ErrorState(message: '${snapshot.error}');
              }
              final preview = snapshot.data;
              if (preview == null) {
                return const SizedBox(
                  height: 120,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                );
              }
              return PlanPreviewCard(preview: preview);
            },
          ),
        );
    }
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpace.xxl),
        const OrbitLogo(size: 64),
        const SizedBox(height: AppSpace.xxl),
        Text('합격궤도', style: context.text.headlineMedium),
        const SizedBox(height: 4),
        Text('PASS ORBIT', style: context.text.labelMedium),
        const SizedBox(height: AppSpace.xl),
        Text(
          '당신의 공부를\n합격의 궤도로.',
          style: context.text.headlineSmall!.copyWith(height: 1.35),
        ),
        const SizedBox(height: AppSpace.xxl),
        const _Point(
          icon: Icons.event_repeat_rounded,
          title: '잊어버릴 때쯤 다시',
          message: '풀이 결과와 확신도로 문제마다 다음 복습일을 정해요.',
        ),
        const _Point(
          icon: Icons.fact_check_outlined,
          title: '찍어서 맞힌 문제는 다시',
          message: '정답이어도 확실히 알 때까지 학습 완료로 치지 않아요.',
        ),
        const _Point(
          icon: Icons.today_rounded,
          title: '오늘 할 분량만',
          message: '학습 가능 시간에 맞춰 복습과 새 문제를 나눠 드려요.',
        ),
      ],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.brandSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: c.onBrandSoft, size: 20),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Prose(message, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepBody extends StatelessWidget {
  const _StepBody({
    required this.title,
    required this.message,
    required this.child,
  });

  final String title;
  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: context.text.headlineSmall),
        const SizedBox(height: AppSpace.sm),
        Prose(message, style: context.text.bodyMedium),
        const SizedBox(height: AppSpace.xxl),
        child,
      ],
    );
  }
}
