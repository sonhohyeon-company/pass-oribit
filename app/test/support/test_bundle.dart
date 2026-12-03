/// 테스트용 합성 콘텐츠 번들. 파이프라인 산출물(bundle.json)과 같은 형식.
Map<String, dynamic> buildTestBundle({
  int questionsPerChapter = 5,
  String version = 'test-1',
  int? examValidToYear,
}) {
  const subjects = [
    ('sub-law', 'admin-law', '행정법총론', 1),
    ('sub-pa', 'public-admin', '행정학개론', 2),
  ];
  final chapters = <Map<String, dynamic>>[];
  final questions = <Map<String, dynamic>>[];
  for (final (subjectId, code, _, _) in subjects) {
    var number = 0;
    for (var c = 1; c <= 2; c++) {
      final chapterId = '$subjectId-ch$c';
      chapters.add({
        'id': chapterId,
        'subject_id': subjectId,
        'code': 'ch$c',
        'name': '$code 단원 $c',
        'sort_order': c,
      });
      for (var i = 0; i < questionsPerChapter; i++) {
        number++;
        final id = '$subjectId-q${number.toString().padLeft(2, '0')}';
        final answer = (number - 1) % 4 + 1;
        questions.add({
          'id': id,
          'source_id': 'src-sample',
          'subject_id': subjectId,
          'chapter_id': chapterId,
          'year': 2026,
          'number': number,
          'stem': '$code 테스트 문항 $number: 옳은 것은?',
          'choices': [
            for (var k = 1; k <= 4; k++)
              {
                'id': '$id-c$k',
                'idx': k,
                'body': '선지 $k${k == answer ? ' (정답)' : ''}',
              },
          ],
          'answer_idx': answer,
          'explanation': {
            'id': '$id-ex',
            'body': '정답은 $answer번입니다.',
            'origin': 'sample',
            'review_status': 'unreviewed',
          },
          'is_sample': true,
          'law_basis_date': null,
          'law_review_status': 'not_applicable',
          'content_hash': 'hash-$id',
          'version': 1,
        });
      }
    }
  }
  return {
    'schema_version': 1,
    'content_version': version,
    'content_hash': 'hash-$version',
    'contains_sample': true,
    'exam_types': [
      {
        'id': 'exam-national',
        'code': 'national-9-general-admin',
        'name': '국가직 9급 · 일반행정',
        'sort_order': 1,
      },
      {
        'id': 'exam-local',
        'code': 'local-9-general-admin',
        'name': '지방직 9급 · 일반행정',
        'sort_order': 2,
      },
    ],
    'exam_versions': [
      {
        'id': 'ver-2025',
        'exam_type_id': 'exam-national',
        'code': 'national-2025',
        'valid_from_year': 2025,
        'valid_to_year': examValidToYear,
        'total_minutes': 110,
        'choices_per_question': 4,
        'structure': [
          for (final (code, name) in [
            ('korean', '국어'),
            ('english', '영어'),
            ('korean-history', '한국사'),
            ('admin-law', '행정법총론'),
            ('public-admin', '행정학개론'),
          ])
            {
              'subject_code': code,
              'subject_name': name,
              'question_count': 20,
              'kind': 'common',
            },
        ],
        'source_url': null,
        'source_note': '테스트',
        'verified': false,
      },
    ],
    'exam_sessions': [
      {
        'id': 'ses-2027',
        'exam_type_id': 'exam-national',
        'year': 2027,
        'name': '2027 국가직 9급 필기',
        'written_exam_date': '2027-03-27',
        'date_status': 'tentative',
        'source_url': null,
      },
    ],
    'subjects': [
      for (final (id, code, name, sort) in subjects)
        {
          'id': id,
          'code': code,
          'name': name,
          'sort_order': sort,
          'is_active': true,
        },
      {
        'id': 'sub-kor',
        'code': 'korean',
        'name': '국어',
        'sort_order': 3,
        'is_active': false,
      },
    ],
    'chapters': chapters,
    'sources': [
      {
        'id': 'src-sample',
        'code': 'sample-2026',
        'source_type': 'sample',
        'title': '테스트 샘플 세트',
        'organization': 'PASS ORBIT',
        'year': 2026,
        'license': '자체 제작 테스트 데이터',
        'source_url': null,
        'is_sample': true,
      },
    ],
    'questions': questions,
  };
}
