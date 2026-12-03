import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show AssetBundle;

import '../db/database.dart';

/// 콘텐츠 번들을 가져온 결과.
class ContentImportResult {
  const ContentImportResult({
    required this.imported,
    required this.contentVersion,
    required this.containsSample,
    required this.questionCount,
  });

  /// 실제로 DB를 갱신했는지(같은 버전이면 false).
  final bool imported;
  final String contentVersion;
  final bool containsSample;
  final int questionCount;
}

/// 파이프라인이 만든 `bundle.json` 을 로컬 DB에 반영한다.
///
/// - 같은 `content_version` 이면 아무것도 하지 않는다.
/// - 문항은 id 기준으로 덮어쓰고, 새 번들에서 빠진 문항은 지우지 않고 비활성화한다
///   (사용자의 풀이 기록과 복습 일정이 끊기지 않게).
class ContentImporter {
  ContentImporter(this._db);

  static const supportedSchemaVersion = 1;
  static const defaultAssetPath = 'assets/content/bundle.json';

  final AppDatabase _db;

  Future<ContentImportResult> importFromAsset(
    AssetBundle assets, {
    String path = defaultAssetPath,
  }) async {
    final raw = await assets.loadString(path, cache: false);
    return importBundle(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<ContentImportResult> importBundle(
    Map<String, dynamic> bundle, {
    bool force = false,
  }) async {
    final schema = bundle['schema_version'];
    if (schema != supportedSchemaVersion) {
      throw FormatException('지원하지 않는 콘텐츠 번들 형식입니다 (schema_version=$schema).');
    }
    final version = bundle['content_version'] as String;
    final containsSample = bundle['contains_sample'] as bool;
    final questions = _list(bundle, 'questions');

    final current = await _db.getSetting(SettingKeys.contentVersion);
    if (!force && current == version) {
      return ContentImportResult(
        imported: false,
        contentVersion: version,
        containsSample: containsSample,
        questionCount: questions.length,
      );
    }

    await _db.transaction(() async {
      // 참조 데이터는 통째로 교체한다.
      await _db.delete(_db.examTypes).go();
      await _db.delete(_db.examVersions).go();
      await _db.delete(_db.examSessions).go();
      await _db.delete(_db.subjects).go();
      await _db.delete(_db.chapters).go();
      await _db.delete(_db.sources).go();

      // 문항은 일단 모두 비활성화한 뒤 번들에 있는 것만 다시 활성화한다.
      await _db
          .update(_db.questions)
          .write(const QuestionsCompanion(isActive: Value(false)));

      await _db.batch((b) {
        b.insertAll(_db.examTypes, _list(bundle, 'exam_types').map(_examType));
        b.insertAll(
          _db.examVersions,
          _list(bundle, 'exam_versions').map(_examVersion),
        );
        b.insertAll(
          _db.examSessions,
          _list(bundle, 'exam_sessions').map(_examSession),
        );
        b.insertAll(_db.subjects, _list(bundle, 'subjects').map(_subject));
        b.insertAll(_db.chapters, _list(bundle, 'chapters').map(_chapter));
        b.insertAll(_db.sources, _list(bundle, 'sources').map(_source));
        b.insertAllOnConflictUpdate(_db.questions, questions.map(_question));
      });

      // 활성 문항의 선지·해설은 번들 내용으로 다시 채운다.
      await _db.customStatement(
        'DELETE FROM question_choices WHERE question_id IN '
        '(SELECT id FROM questions WHERE is_active = 1)',
      );
      await _db.customStatement(
        'DELETE FROM explanations WHERE question_id IN '
        '(SELECT id FROM questions WHERE is_active = 1)',
      );
      await _db.batch((b) {
        for (final q in questions) {
          final questionId = q['id'] as String;
          for (final c in _list(q, 'choices')) {
            b.insert(
              _db.questionChoices,
              QuestionChoicesCompanion.insert(
                id: c['id'] as String,
                questionId: questionId,
                idx: c['idx'] as int,
                body: c['body'] as String,
              ),
            );
          }
          final e = q['explanation'] as Map<String, dynamic>?;
          if (e != null) {
            b.insert(
              _db.explanations,
              ExplanationsCompanion.insert(
                id: e['id'] as String,
                questionId: questionId,
                body: e['body'] as String,
                origin: e['origin'] as String,
                reviewStatus: e['review_status'] as String,
              ),
            );
          }
        }
      });

      await _db.setSetting(SettingKeys.contentVersion, version);
      await _db.setSetting(
        SettingKeys.contentContainsSample,
        containsSample ? '1' : '0',
      );
    });

    return ContentImportResult(
      imported: true,
      contentVersion: version,
      containsSample: containsSample,
      questionCount: questions.length,
    );
  }

  static List<Map<String, dynamic>> _list(Map<String, dynamic> m, String key) =>
      ((m[key] as List?) ?? const []).cast<Map<String, dynamic>>();

  static ExamTypesCompanion _examType(Map<String, dynamic> j) =>
      ExamTypesCompanion.insert(
        id: j['id'] as String,
        code: j['code'] as String,
        name: j['name'] as String,
        sortOrder: j['sort_order'] as int,
      );

  static ExamVersionsCompanion _examVersion(Map<String, dynamic> j) =>
      ExamVersionsCompanion.insert(
        id: j['id'] as String,
        examTypeId: j['exam_type_id'] as String,
        code: j['code'] as String,
        validFromYear: j['valid_from_year'] as int,
        validToYear: Value(j['valid_to_year'] as int?),
        totalMinutes: j['total_minutes'] as int,
        choicesPerQuestion: j['choices_per_question'] as int,
        structureJson: jsonEncode(j['structure']),
        sourceUrl: Value(j['source_url'] as String?),
        sourceNote: Value(j['source_note'] as String?),
        verified: j['verified'] as bool,
      );

  static ExamSessionsCompanion _examSession(Map<String, dynamic> j) =>
      ExamSessionsCompanion.insert(
        id: j['id'] as String,
        examTypeId: j['exam_type_id'] as String,
        year: j['year'] as int,
        name: j['name'] as String,
        writtenExamDate: Value(j['written_exam_date'] as String?),
        dateStatus: j['date_status'] as String,
        sourceUrl: Value(j['source_url'] as String?),
      );

  static SubjectsCompanion _subject(Map<String, dynamic> j) =>
      SubjectsCompanion.insert(
        id: j['id'] as String,
        code: j['code'] as String,
        name: j['name'] as String,
        sortOrder: j['sort_order'] as int,
        isActive: j['is_active'] as bool,
      );

  static ChaptersCompanion _chapter(Map<String, dynamic> j) =>
      ChaptersCompanion.insert(
        id: j['id'] as String,
        subjectId: j['subject_id'] as String,
        code: j['code'] as String,
        name: j['name'] as String,
        sortOrder: j['sort_order'] as int,
      );

  static SourcesCompanion _source(Map<String, dynamic> j) =>
      SourcesCompanion.insert(
        id: j['id'] as String,
        code: j['code'] as String,
        sourceType: j['source_type'] as String,
        title: j['title'] as String,
        organization: j['organization'] as String,
        year: j['year'] as int,
        license: j['license'] as String,
        sourceUrl: Value(j['source_url'] as String?),
        isSample: j['is_sample'] as bool,
      );

  static QuestionsCompanion _question(Map<String, dynamic> j) =>
      QuestionsCompanion.insert(
        id: j['id'] as String,
        sourceId: j['source_id'] as String,
        subjectId: j['subject_id'] as String,
        chapterId: Value(j['chapter_id'] as String?),
        year: j['year'] as int,
        number: j['number'] as int,
        stem: j['stem'] as String,
        answerIdx: j['answer_idx'] as int,
        choiceCount: (j['choices'] as List).length,
        isSample: j['is_sample'] as bool,
        lawBasisDate: Value(j['law_basis_date'] as String?),
        lawReviewStatus: j['law_review_status'] as String,
        contentHash: j['content_hash'] as String,
        version: j['version'] as int,
        isActive: const Value(true),
      );
}
