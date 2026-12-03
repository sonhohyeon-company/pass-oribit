import 'dart:convert';

/// 시험 과목 구성의 한 줄.
class ExamSubjectSpec {
  const ExamSubjectSpec({
    required this.subjectCode,
    required this.subjectName,
    required this.questionCount,
    required this.kind,
  });

  factory ExamSubjectSpec.fromJson(Map<String, dynamic> json) =>
      ExamSubjectSpec(
        subjectCode: json['subject_code'] as String,
        subjectName: json['subject_name'] as String,
        questionCount: json['question_count'] as int,
        kind: json['kind'] as String,
      );

  final String subjectCode;
  final String subjectName;
  final int questionCount;

  /// `common`(공통과목) 또는 `major`(전문과목).
  final String kind;
}

/// 특정 연도 구간에 적용되는 시험 구성.
///
/// 시험제도(과목, 문항 수, 제한시간)는 연도별로 바뀌므로 코드에 박아 두지 않고
/// 콘텐츠 번들의 `exam_versions` 데이터로 관리한다.
class ExamVersionConfig {
  const ExamVersionConfig({
    required this.id,
    required this.examTypeId,
    required this.code,
    required this.validFromYear,
    required this.validToYear,
    required this.totalMinutes,
    required this.choicesPerQuestion,
    required this.structure,
    required this.verified,
    this.sourceUrl,
    this.sourceNote,
  });

  final String id;
  final String examTypeId;
  final String code;
  final int validFromYear;
  final int? validToYear;
  final int totalMinutes;
  final int choicesPerQuestion;
  final List<ExamSubjectSpec> structure;

  /// 공식 공고문으로 직접 확인을 마친 값인지.
  final bool verified;
  final String? sourceUrl;
  final String? sourceNote;

  int get totalQuestions =>
      structure.fold(0, (sum, item) => sum + item.questionCount);

  /// 실제 시험 기준 문항당 평균 시간(밀리초).
  int get targetMsPerQuestion =>
      totalQuestions == 0 ? 60000 : totalMinutes * 60000 ~/ totalQuestions;

  bool appliesTo(int year) =>
      validFromYear <= year && (validToYear == null || year <= validToYear!);

  static List<ExamSubjectSpec> parseStructure(String json) =>
      (jsonDecode(json) as List)
          .map((e) => ExamSubjectSpec.fromJson(e as Map<String, dynamic>))
          .toList();
}

/// [year] 에 치르는 [examTypeId] 시험에 적용되는 구성을 고른다.
///
/// 해당 연도를 포함하는 구성이 여럿이면 가장 최근에 시작한 것을, 하나도 없으면
/// 해당 시험의 가장 최신 구성을 돌려준다(없으면 null).
ExamVersionConfig? resolveExamVersion(
  Iterable<ExamVersionConfig> versions, {
  required String examTypeId,
  required int year,
}) {
  final mine = versions.where((v) => v.examTypeId == examTypeId).toList()
    ..sort((a, b) => b.validFromYear.compareTo(a.validFromYear));
  if (mine.isEmpty) return null;
  for (final v in mine) {
    if (v.appliesTo(year)) return v;
  }
  return mine.first;
}
