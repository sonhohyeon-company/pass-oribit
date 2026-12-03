import 'package:drift/drift.dart';

// ─────────────────────────── 콘텐츠 (번들에서 가져옴) ───────────────────────────
// 서버(Supabase)의 같은 이름 테이블과 컬럼을 맞춘다. 로컬에서는 가져오기를 단순하게
// 유지하려고 외래키 제약을 두지 않는다(무결성은 파이프라인과 서버 DB가 보장).

class ExamTypes extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class ExamVersions extends Table {
  TextColumn get id => text()();
  TextColumn get examTypeId => text()();
  TextColumn get code => text()();
  IntColumn get validFromYear => integer()();
  IntColumn get validToYear => integer().nullable()();
  IntColumn get totalMinutes => integer()();
  IntColumn get choicesPerQuestion => integer()();

  /// `[{subject_code, subject_name, question_count, kind}]`
  TextColumn get structureJson => text()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get sourceNote => text().nullable()();
  BoolColumn get verified => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

class ExamSessions extends Table {
  TextColumn get id => text()();
  TextColumn get examTypeId => text()();
  IntColumn get year => integer()();
  TextColumn get name => text()();

  /// `YYYY-MM-DD`
  TextColumn get writtenExamDate => text().nullable()();
  TextColumn get dateStatus => text()();
  TextColumn get sourceUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Subjects extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();
  BoolColumn get isActive => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_chapters_subject', columns: {#subjectId})
class Chapters extends Table {
  TextColumn get id => text()();
  TextColumn get subjectId => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class Sources extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();

  /// `official_exam` | `mock_composed` | `sample`
  TextColumn get sourceType => text()();
  TextColumn get title => text()();
  TextColumn get organization => text()();
  IntColumn get year => integer()();
  TextColumn get license => text()();
  TextColumn get sourceUrl => text().nullable()();
  BoolColumn get isSample => boolean()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_questions_subject', columns: {#subjectId, #chapterId})
@TableIndex(name: 'idx_questions_source', columns: {#sourceId})
class Questions extends Table {
  TextColumn get id => text()();
  TextColumn get sourceId => text()();
  TextColumn get subjectId => text()();
  TextColumn get chapterId => text().nullable()();
  IntColumn get year => integer()();
  IntColumn get number => integer()();
  TextColumn get stem => text()();

  /// 정답 선지 번호(1부터).
  IntColumn get answerIdx => integer()();
  IntColumn get choiceCount => integer()();

  /// 실제 기출이 아닌 테스트용 샘플 문항.
  BoolColumn get isSample => boolean()();

  /// 출제 당시 법령 기준일 `YYYY-MM-DD`.
  TextColumn get lawBasisDate => text().nullable()();
  TextColumn get lawReviewStatus => text()();
  TextColumn get contentHash => text()();
  IntColumn get version => integer()();

  /// 새 번들에서 빠진 문항은 지우지 않고 비활성화한다(풀이 기록 보존).
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_choices_question', columns: {#questionId})
class QuestionChoices extends Table {
  TextColumn get id => text()();
  TextColumn get questionId => text()();
  IntColumn get idx => integer()();
  TextColumn get body => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_explanations_question', columns: {#questionId})
class Explanations extends Table {
  TextColumn get id => text()();
  TextColumn get questionId => text()();
  TextColumn get body => text()();

  /// `official` | `editor` | `ai_draft` | `sample`
  TextColumn get origin => text()();

  /// `unreviewed` | `reviewed`
  TextColumn get reviewStatus => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// ─────────────────────────── 사용자 학습 데이터 ───────────────────────────
// 시각은 모두 epoch milliseconds(UTC), 날짜는 epoch day 정수로 저장한다.
// `dirty` 는 아직 서버에 올리지 않은 행을 뜻한다.

/// 학습 목표. 기기에는 항상 한 행(`id = 'me'`)만 있다.
class UserGoals extends Table {
  TextColumn get id => text()();
  TextColumn get examTypeId => text()();

  /// 응시 예정 시험일(epoch day).
  IntColumn get examDay => integer().nullable()();

  /// 선택 과목 id 의 JSON 배열.
  TextColumn get subjectIdsJson => text()();
  IntColumn get dailyMinutes => integer()();
  IntColumn get targetScore => integer()();
  TextColumn get level => text()();
  IntColumn get onboardedAt => integer().nullable()();
  IntColumn get updatedAt => integer()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class StudySessions extends Table {
  TextColumn get id => text()();
  TextColumn get mode => text()();
  TextColumn get title => text()();
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();
  IntColumn get questionCount => integer()();
  IntColumn get answeredCount => integer().withDefault(const Constant(0))();
  IntColumn get correctCount => integer().withDefault(const Constant(0))();
  IntColumn get totalElapsedMs => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_attempts_question', columns: {#questionId, #attemptedAt})
@TableIndex(name: 'idx_attempts_day', columns: {#studyDay})
class QuestionAttempts extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().nullable()();
  TextColumn get questionId => text()();

  /// 고른 선지 번호. "모르겠어요"로 넘긴 경우 null.
  IntColumn get selectedIdx => integer().nullable()();
  BoolColumn get isCorrect => boolean()();

  /// [Confidence.code]
  IntColumn get confidence => integer()();
  IntColumn get elapsedMs => integer()();

  /// 이 풀이에 매겨진 FSRS 등급.
  IntColumn get rating => integer()();
  IntColumn get attemptedAt => integer()();
  IntColumn get studyDay => integer()();

  /// 이 문항을 처음 푼 풀이인지(오늘의 "신규" 진도 계산용).
  BoolColumn get wasFirstAttempt => boolean()();

  /// 복습 예정일이 된 문항을 푼 풀이인지(오늘의 "복습" 진도 계산용).
  BoolColumn get wasDue => boolean()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// 학습 항목별 복습 상태. `itemType` 은 지금은 `question` 만 쓰고,
/// 선지별 OX 학습(Phase 2)에서 `statement` 를 추가한다.
@TableIndex(name: 'idx_review_due', columns: {#dueDay})
class ReviewItems extends Table {
  TextColumn get itemType => text()();
  TextColumn get itemId => text()();
  RealColumn get stability => real()();
  RealColumn get difficulty => real()();
  IntColumn get dueDay => integer()();
  IntColumn get lastReviewDay => integer()();
  IntColumn get lastReviewedAt => integer()();
  IntColumn get reps => integer()();
  IntColumn get lapses => integer()();
  IntColumn get wrongCount => integer()();
  IntColumn get consecutiveCorrect => integer()();
  IntColumn get lastRating => integer()();
  IntColumn get lastConfidence => integer()();
  BoolColumn get lastCorrect => boolean()();
  IntColumn get updatedAt => integer()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {itemType, itemId};
}

/// 복습 로그(추가 전용). 일정 계산을 재현하고, 나중에 FSRS 파라미터를
/// 개인화할 때 학습 데이터로 쓴다.
@TableIndex(name: 'idx_review_logs_item', columns: {#itemType, #itemId})
class ReviewLogs extends Table {
  TextColumn get id => text()();
  TextColumn get itemType => text()();
  TextColumn get itemId => text()();
  TextColumn get attemptId => text()();
  IntColumn get rating => integer()();
  IntColumn get elapsedDays => integer()();
  IntColumn get scheduledDays => integer()();
  RealColumn get stabilityBefore => real().nullable()();
  RealColumn get difficultyBefore => real().nullable()();
  RealColumn get stabilityAfter => real()();
  RealColumn get difficultyAfter => real()();
  RealColumn get retrievabilityBefore => real().nullable()();
  RealColumn get desiredRetention => real()();
  IntColumn get reviewedAt => integer()();
  IntColumn get studyDay => integer()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class Bookmarks extends Table {
  TextColumn get questionId => text()();
  IntColumn get createdAt => integer()();

  /// 해제한 북마크. 동기화를 위해 행을 지우지 않고 표시만 한다.
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {questionId};
}

/// 하루치 학습 계획(기기 로컬 전용, 동기화하지 않음).
@DataClassName('DailyPlanRow')
class DailyPlans extends Table {
  IntColumn get studyDay => integer()();
  IntColumn get capacity => integer()();
  IntColumn get reviewTarget => integer()();
  IntColumn get newTarget => integer()();
  IntColumn get deferredReviews => integer()();
  IntColumn get requiredNewPerDay => integer().nullable()();
  IntColumn get secondsPerQuestion => integer()();
  TextColumn get intensity => text()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {studyDay};
}

/// 문항 오류 신고.
class ContentReports extends Table {
  TextColumn get id => text()();
  TextColumn get questionId => text()();
  TextColumn get reportType => text()();
  TextColumn get message => text()();
  IntColumn get createdAt => integer()();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// 간단한 키-값 설정(테마, 글자 크기, 콘텐츠 버전, 동기화 커서 등).
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
