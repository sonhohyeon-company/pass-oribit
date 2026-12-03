import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../onboarding/goal_fields.dart';

/// 학습 목표 수정. 저장하면 오늘 학습량을 새 목표로 다시 계산한다.
class GoalEditScreen extends ConsumerStatefulWidget {
  const GoalEditScreen({super.key, required this.goal});

  final StudyGoal goal;

  @override
  ConsumerState<GoalEditScreen> createState() => _GoalEditScreenState();
}

class _GoalEditScreenState extends ConsumerState<GoalEditScreen> {
  late GoalDraft _draft = GoalDraft.fromGoal(widget.goal);
  bool _saving = false;
  String? _error;

  void _update(GoalDraft draft) => setState(() {
    _draft = draft;
    _error = null;
  });

  Future<void> _save(GoalFormData data) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(goalRepositoryProvider).save(_draft.toGoal(data.subjects));
      ref.read(dataRevisionProvider.notifier).bump();
      if (mounted) Navigator.of(context).pop(true);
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
    return Scaffold(
      appBar: AppBar(title: const Text('학습 목표')),
      body: AsyncView<GoalFormData>(
        value: form,
        onRetry: () => ref.invalidate(goalFormDataProvider),
        builder: (data) => ListView(
          padding: const EdgeInsets.only(bottom: AppSpace.xxl),
          children: [
            PageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionTitle('목표 시험'),
                  ExamTypeField(data: data, draft: _draft, onChanged: _update),
                  const SectionTitle('시험일'),
                  ExamDayField(data: data, draft: _draft, onChanged: _update),
                  const SectionTitle('학습 과목'),
                  SubjectsField(data: data, draft: _draft, onChanged: _update),
                  const SectionTitle('하루 학습 시간'),
                  DailyMinutesField(draft: _draft, onChanged: _update),
                  const SectionTitle('목표 점수'),
                  TargetScoreField(draft: _draft, onChanged: _update),
                  const SectionTitle('현재 수준'),
                  LevelField(draft: _draft, onChanged: _update),
                  if (_error != null) ...[
                    const SizedBox(height: AppSpace.md),
                    NoticeBox(message: _error!, tone: PillTone.danger),
                  ],
                  const SizedBox(height: AppSpace.xl),
                  FilledButton(
                    key: const Key('goal-save-button'),
                    onPressed:
                        _saving ||
                            !_draft.examDayDecided ||
                            _draft.subjectIds.isEmpty
                        ? null
                        : () => _save(data),
                    child: const Text('저장'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
