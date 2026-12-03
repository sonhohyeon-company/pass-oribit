import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/data/content/content_importer.dart';
import 'package:pass_orbit/data/db/database.dart';
import 'package:pass_orbit/data/repositories/content_repository.dart';
import 'package:pass_orbit/domain/exam_config.dart';

/// 앱에 실제로 포함되는 `assets/content/bundle.json`(파이프라인 산출물) 검증.
void main() {
  late AppDatabase db;
  late Map<String, dynamic> bundle;
  late ContentRepository content;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    bundle = jsonDecode(
      File('assets/content/bundle.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    await ContentImporter(db).importBundle(bundle);
    content = ContentRepository(db);
  });

  tearDown(() => db.close());

  test('번들을 그대로 가져올 수 있고 모든 문항이 풀 수 있는 형태다', () async {
    final questions = await db.select(db.questions).get();
    expect(questions, isNotEmpty);
    expect(questions, hasLength((bundle['questions'] as List).length));

    for (final q in questions) {
      final detail = (await content.question(q.id))!;
      expect(detail.choices, hasLength(q.choiceCount), reason: q.id);
      expect(
        detail.choices.map((c) => c.idx),
        contains(q.answerIdx),
        reason: '정답 번호가 선지에 있어야 한다: ${q.id}',
      );
      expect(detail.question.stem.trim(), isNotEmpty);
      expect(detail.chapter, isNotNull, reason: '단원 분류 누락: ${q.id}');
    }
  });

  test('샘플 문항과 검수 전 해설은 그 사실이 표시된다', () async {
    final info = await content.contentInfo();
    final questions = await db.select(db.questions).get();
    final sample = questions.where((q) => q.isSample).toList();
    // 샘플이 하나라도 있으면 번들 전체에 표시가 있어야 한다.
    expect(info.containsSample, sample.isNotEmpty);

    final sources = {
      for (final s in await db.select(db.sources).get()) s.id: s,
    };
    for (final q in sample) {
      expect(sources[q.sourceId]!.isSample, isTrue, reason: q.id);
      expect(sources[q.sourceId]!.sourceType, 'sample');
    }
    for (final e in await db.select(db.explanations).get()) {
      if (e.origin == 'sample') {
        expect(e.reviewStatus, 'unreviewed', reason: e.id);
      }
    }
  });

  test('시험 구성은 응시 연도에 따라 달라진다 (2027년 개편 반영)', () async {
    final versions = await content.examVersions();
    final types = await content.examTypes();
    expect(types, isNotEmpty);

    for (final type in types) {
      final v2026 = resolveExamVersion(
        versions,
        examTypeId: type.id,
        year: 2026,
      )!;
      final v2027 = resolveExamVersion(
        versions,
        examTypeId: type.id,
        year: 2027,
      )!;
      expect(v2026.id, isNot(v2027.id), reason: type.code);
      expect(v2026.totalQuestions, 100);
      expect(v2027.totalQuestions, 100);
      expect(
        v2026.structure.map((s) => s.subjectCode),
        contains('korean-history'),
      );
      expect(
        v2027.structure.map((s) => s.subjectCode),
        isNot(contains('korean-history')),
      );
      // 공식 공고문과 직접 대조하지 못한 값은 확인 전으로 표시한다.
      expect(v2027.verified, isFalse);
    }
  });

  test('같은 번들을 다시 가져오면 건너뛴다', () async {
    final again = await ContentImporter(db).importBundle(bundle);
    expect(again.imported, isFalse);
  });
}
