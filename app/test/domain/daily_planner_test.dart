import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/core/clock.dart';
import 'package:pass_orbit/domain/exam_config.dart';
import 'package:pass_orbit/domain/models.dart';
import 'package:pass_orbit/domain/planner/daily_planner.dart';

PlanInput _input({
  int dailyMinutes = 60,
  int secondsPerQuestion = 90,
  int dueCount = 0,
  int unseenCount = 1000,
  int? daysToExam = 200,
  PlanIntensity intensity = PlanIntensity.normal,
  int? maxReviewsPerDay,
  int doneToday = 0,
}) => PlanInput(
  doneToday: doneToday,
  dailyMinutes: dailyMinutes,
  secondsPerQuestion: secondsPerQuestion,
  dueCount: dueCount,
  unseenCount: unseenCount,
  daysToExam: daysToExam,
  intensity: intensity,
  maxReviewsPerDay: maxReviewsPerDay,
);

void main() {
  const planner = DailyPlanner();

  group('DailyPlanner', () {
    test('복습이 없으면 학습 시간 전부를 신규 문항에 쓴다', () {
      final plan = planner.plan(_input());
      expect(plan.capacity, 40);
      expect(plan.reviewTarget, 0);
      expect(plan.newTarget, 40);
      expect(plan.total, 40);
      expect(plan.estimatedMinutes, 60);
    });

    test('복습이 처리량의 70%를 넘지 않게 하고 나머지는 신규에 쓴다', () {
      final plan = planner.plan(_input(dueCount: 35));
      expect(plan.reviewTarget, 28);
      expect(plan.newTarget, 12);
      expect(plan.deferredReviews, 7);
      expect(plan.total, plan.capacity);
    });

    test('복습이 적으면 있는 만큼만 배정한다', () {
      final plan = planner.plan(_input(dueCount: 10));
      expect(plan.reviewTarget, 10);
      expect(plan.newTarget, 30);
      expect(plan.deferredReviews, 0);
    });

    test('복습이 크게 밀리면 신규를 줄이고 복습에 집중한다', () {
      final plan = planner.plan(_input(dueCount: 200));
      expect(plan.reviewTarget, 36);
      expect(plan.newTarget, 4);
      expect(plan.deferredReviews, 164);
    });

    test('하루 분량은 학습 가능 시간을 넘지 않는다', () {
      for (final due in [0, 5, 40, 80, 81, 500]) {
        for (final minutes in [10, 30, 60, 120, 240]) {
          final plan = planner.plan(_input(dueCount: due, dailyMinutes: minutes));
          expect(plan.total, lessThanOrEqualTo(plan.capacity));
          expect(plan.reviewTarget, lessThanOrEqualTo(due));
          expect(plan.newTarget, greaterThanOrEqualTo(0));
        }
      }
    });

    test('"가볍게"를 고르면 분량이 절반으로 줄어든다', () {
      final normal = planner.plan(_input(dueCount: 35));
      final light = planner.plan(
        _input(dueCount: 35, intensity: PlanIntensity.light),
      );
      expect(light.capacity, 20);
      expect(light.total, lessThanOrEqualTo(normal.total ~/ 2));
      expect(light.deferredReviews, greaterThan(normal.deferredReviews));
    });

    test('남은 신규 문항이 적으면 그만큼만 배정한다', () {
      final plan = planner.plan(_input(unseenCount: 3));
      expect(plan.newTarget, 3);
      expect(planner.plan(_input(unseenCount: 0)).newTarget, 0);
    });

    test('아주 짧은 학습 시간에도 최소 분량은 유지한다', () {
      final plan = planner.plan(_input(dailyMinutes: 5, secondsPerQuestion: 120));
      expect(plan.capacity, 5);
    });

    test('요금제 복습 상한이 있으면 그 이상 배정하지 않는다', () {
      final plan = planner.plan(_input(dueCount: 35, maxReviewsPerDay: 20));
      expect(plan.reviewTarget, 20);
      expect(plan.newTarget, 20);
      expect(plan.deferredReviews, 15);
    });

    test('하루 중간에 다시 계획하면 남은 처리량만 배정한다', () {
      final plan = planner.plan(_input(dueCount: 35, doneToday: 30));
      expect(plan.capacity, 40);
      expect(plan.reviewTarget, 7);
      expect(plan.newTarget, 3);

      final over = planner.plan(_input(dueCount: 35, doneToday: 55));
      expect(over.total, 0);
    });

    test('시험 전 1회독에 필요한 하루 신규 문항 수를 계산한다', () {
      // 100일 남음 → 마무리 21일을 뺀 79일 동안 790문항 → 하루 10문항
      final plan = planner.plan(_input(unseenCount: 790, daysToExam: 100));
      expect(plan.requiredNewPerDay, 10);
      expect(plan.behindPace, isFalse);
    });

    test('지금 학습 시간으로 1회독이 어려우면 알려준다', () {
      final plan = planner.plan(
        _input(unseenCount: 3000, daysToExam: 40, dailyMinutes: 30),
      );
      expect(plan.requiredNewPerDay, 100);
      expect(plan.newTarget, 20);
      expect(plan.behindPace, isTrue);
    });

    test('시험일이 없거나 지났으면 진도 계산을 하지 않는다', () {
      expect(planner.plan(_input(daysToExam: null)).requiredNewPerDay, isNull);
      expect(planner.plan(_input(daysToExam: 0)).requiredNewPerDay, isNull);
      expect(planner.plan(_input(daysToExam: -5)).behindPace, isFalse);
      expect(planner.plan(_input(unseenCount: 0)).requiredNewPerDay, isNull);
    });
  });

  group('StudyCalendar', () {
    test('학습일은 새벽 4시에 넘어간다', () {
      final day = StudyCalendar.studyDay(DateTime(2026, 12, 3, 12));
      expect(StudyCalendar.studyDay(DateTime(2026, 12, 3, 23, 59)), day);
      expect(StudyCalendar.studyDay(DateTime(2026, 12, 4, 3, 59)), day);
      expect(StudyCalendar.studyDay(DateTime(2026, 12, 4, 4, 0)), day + 1);
      expect(StudyCalendar.studyDay(DateTime(2026, 12, 3, 3, 59)), day - 1);
    });

    test('epoch day 는 날짜와 서로 변환된다', () {
      final d = StudyCalendar.epochDay(DateTime(2027, 3, 27));
      final back = StudyCalendar.dateOf(d);
      expect((back.year, back.month, back.day), (2027, 3, 27));
      expect(
        StudyCalendar.epochDay(DateTime(2027, 3, 27)) -
            StudyCalendar.epochDay(DateTime(2026, 12, 3)),
        114,
      );
    });
  });

  group('ExamVersionConfig', () {
    ExamVersionConfig version(String code, int from, int? to, int perSubject, int subjects) =>
        ExamVersionConfig(
          id: code,
          examTypeId: 'national',
          code: code,
          validFromYear: from,
          validToYear: to,
          totalMinutes: 110,
          choicesPerQuestion: 4,
          verified: false,
          structure: [
            for (var i = 0; i < subjects; i++)
              ExamSubjectSpec(
                subjectCode: 's$i',
                subjectName: 's$i',
                questionCount: perSubject,
                kind: 'major',
              ),
          ],
        );

    final versions = [
      version('v2025', 2025, 2026, 20, 5),
      version('v2027', 2027, null, 25, 4),
    ];

    test('응시 연도에 맞는 시험 구성을 고른다', () {
      expect(
        resolveExamVersion(versions, examTypeId: 'national', year: 2026)!.code,
        'v2025',
      );
      expect(
        resolveExamVersion(versions, examTypeId: 'national', year: 2027)!.code,
        'v2027',
      );
      expect(
        resolveExamVersion(versions, examTypeId: 'national', year: 2030)!.code,
        'v2027',
      );
    });

    test('해당 연도 구성이 없으면 가장 최신 구성을, 시험 자체가 없으면 null', () {
      expect(
        resolveExamVersion(versions, examTypeId: 'national', year: 2020)!.code,
        'v2027',
      );
      expect(
        resolveExamVersion(versions, examTypeId: 'other', year: 2027),
        isNull,
      );
    });

    test('문항당 목표 시간은 시험 구성에서 계산된다', () {
      expect(versions[0].totalQuestions, 100);
      expect(versions[0].targetMsPerQuestion, 66000);
      expect(versions[1].totalQuestions, 100);
    });

    test('구성 JSON 을 파싱한다', () {
      final parsed = ExamVersionConfig.parseStructure(
        '[{"subject_code":"admin-law","subject_name":"행정법총론","question_count":25,"kind":"major"}]',
      );
      expect(parsed.single.subjectCode, 'admin-law');
      expect(parsed.single.questionCount, 25);
    });
  });
}
