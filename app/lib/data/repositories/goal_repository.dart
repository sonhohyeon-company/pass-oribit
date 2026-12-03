import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../db/database.dart';
import '../models.dart';

/// 학습 목표(온보딩 입력) 저장소.
class GoalRepository {
  GoalRepository(this._db, this._clock);

  static const _id = 'me';

  final AppDatabase _db;
  final Clock _clock;

  Future<StudyGoal?> get() async {
    final row = await (_db.select(
      _db.userGoals,
    )..where((t) => t.id.equals(_id))).getSingleOrNull();
    return row == null ? null : StudyGoal.fromRow(row);
  }

  /// 목표를 저장한다. 학습량에 영향을 주므로 오늘 계획은 지워서 다시 계산되게 한다.
  Future<void> save(StudyGoal goal) async {
    validate(goal);
    final now = _clock.now().toUtc().millisecondsSinceEpoch;
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.userGoals,
      )..where((t) => t.id.equals(_id))).getSingleOrNull();
      await _db
          .into(_db.userGoals)
          .insertOnConflictUpdate(
            UserGoalsCompanion.insert(
              id: _id,
              examTypeId: goal.examTypeId,
              examDay: Value(goal.examDay),
              subjectIdsJson: jsonEncode(goal.subjectIds),
              dailyMinutes: goal.dailyMinutes,
              targetScore: goal.targetScore,
              level: goal.level.code,
              onboardedAt: Value(existing?.onboardedAt ?? now),
              updatedAt: now,
              dirty: const Value(true),
            ),
          );
      await (_db.delete(_db.dailyPlans)..where(
            (t) => t.studyDay.equals(StudyCalendar.studyDay(_clock.now())),
          ))
          .go();
    });
  }

  /// 입력값 검증. 잘못된 값이면 [ArgumentError].
  static void validate(StudyGoal goal) {
    if (goal.examTypeId.isEmpty) {
      throw ArgumentError('목표 시험을 선택해 주세요.');
    }
    if (goal.subjectIds.isEmpty) {
      throw ArgumentError('과목을 하나 이상 선택해 주세요.');
    }
    if (goal.dailyMinutes < 10 || goal.dailyMinutes > 600) {
      throw ArgumentError('하루 학습 시간은 10분에서 600분 사이여야 합니다.');
    }
    if (goal.targetScore < 40 || goal.targetScore > 100) {
      throw ArgumentError('목표 점수는 40점에서 100점 사이여야 합니다.');
    }
  }
}
