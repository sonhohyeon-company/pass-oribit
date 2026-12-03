import 'package:drift/drift.dart';

import '../../domain/exam_config.dart';
import '../db/database.dart';
import '../models.dart';

/// 연도별 풀이 화면의 한 줄(출처 단위).
class SourceSummary {
  const SourceSummary({
    required this.source,
    required this.questionCount,
    required this.attemptedCount,
  });

  final Source source;
  final int questionCount;
  final int attemptedCount;
}

/// 콘텐츠 정보(마이페이지 표시용).
class ContentInfo {
  const ContentInfo({
    required this.version,
    required this.containsSample,
    required this.questionCount,
  });

  final String? version;
  final bool containsSample;
  final int questionCount;
}

/// 문항·과목·시험 구성 등 콘텐츠 읽기 전용 저장소.
class ContentRepository {
  ContentRepository(this._db);

  final AppDatabase _db;

  Future<List<ExamType>> examTypes() => (_db.select(
    _db.examTypes,
  )..orderBy([(t) => OrderingTerm(expression: t.sortOrder)])).get();

  Future<List<ExamVersionConfig>> examVersions() async {
    final rows = await _db.select(_db.examVersions).get();
    return [
      for (final r in rows)
        ExamVersionConfig(
          id: r.id,
          examTypeId: r.examTypeId,
          code: r.code,
          validFromYear: r.validFromYear,
          validToYear: r.validToYear,
          totalMinutes: r.totalMinutes,
          choicesPerQuestion: r.choicesPerQuestion,
          structure: ExamVersionConfig.parseStructure(r.structureJson),
          verified: r.verified,
          sourceUrl: r.sourceUrl,
          sourceNote: r.sourceNote,
        ),
    ];
  }

  Future<List<ExamSession>> examSessions(String examTypeId) =>
      (_db.select(_db.examSessions)
            ..where((t) => t.examTypeId.equals(examTypeId))
            ..orderBy([(t) => OrderingTerm(expression: t.year)]))
          .get();

  Future<List<Subject>> subjects({bool activeOnly = true}) {
    final q = _db.select(_db.subjects)
      ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]);
    if (activeOnly) q.where((t) => t.isActive.equals(true));
    return q.get();
  }

  Future<List<Chapter>> chapters(String subjectId) =>
      (_db.select(_db.chapters)
            ..where((t) => t.subjectId.equals(subjectId))
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .get();

  Future<QuestionDetail?> question(String id) async {
    final q = await (_db.select(
      _db.questions,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (q == null) return null;

    final choices =
        await (_db.select(_db.questionChoices)
              ..where((t) => t.questionId.equals(id))
              ..orderBy([(t) => OrderingTerm(expression: t.idx)]))
            .get();
    final explanation = await (_db.select(
      _db.explanations,
    )..where((t) => t.questionId.equals(id))).getSingleOrNull();
    final subject = await (_db.select(
      _db.subjects,
    )..where((t) => t.id.equals(q.subjectId))).getSingleOrNull();
    final source = await (_db.select(
      _db.sources,
    )..where((t) => t.id.equals(q.sourceId))).getSingleOrNull();
    if (subject == null || source == null) return null;
    final chapterId = q.chapterId;
    final chapter = chapterId == null
        ? null
        : await (_db.select(
            _db.chapters,
          )..where((t) => t.id.equals(chapterId))).getSingleOrNull();

    return QuestionDetail(
      question: q,
      choices: choices,
      explanation: explanation,
      subject: subject,
      chapter: chapter,
      source: source,
    );
  }

  /// 선택 과목에 문항이 있는 출처 목록(최신 연도부터).
  Future<List<SourceSummary>> sources(List<String> subjectIds) async {
    if (subjectIds.isEmpty) return const [];
    final marks = List.filled(subjectIds.length, '?').join(',');
    final rows = await _db
        .customSelect(
          'SELECT s.id AS id, COUNT(q.id) AS total, '
          'COUNT(r.item_id) AS attempted '
          'FROM sources s '
          'JOIN questions q ON q.source_id = s.id AND q.is_active = 1 '
          "LEFT JOIN review_items r ON r.item_type = 'question' AND r.item_id = q.id "
          'WHERE q.subject_id IN ($marks) '
          'GROUP BY s.id ORDER BY s.year DESC, s.title',
          variables: [for (final id in subjectIds) Variable<String>(id)],
        )
        .get();
    final all = {for (final s in await _db.select(_db.sources).get()) s.id: s};
    return [
      for (final r in rows)
        if (all[r.read<String>('id')] case final source?)
          SourceSummary(
            source: source,
            questionCount: r.read<int>('total'),
            attemptedCount: r.read<int>('attempted'),
          ),
    ];
  }

  Future<ContentInfo> contentInfo() async {
    final count = await _db
        .customSelect('SELECT COUNT(*) AS c FROM questions WHERE is_active = 1')
        .getSingle();
    return ContentInfo(
      version: await _db.getSetting(SettingKeys.contentVersion),
      containsSample:
          await _db.getSetting(SettingKeys.contentContainsSample) == '1',
      questionCount: count.read<int>('c'),
    );
  }
}
