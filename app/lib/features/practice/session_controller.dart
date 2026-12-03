import 'package:flutter/foundation.dart';

import '../../data/db/database.dart';
import '../../data/models.dart';
import '../../data/repositories/content_repository.dart';
import '../../data/repositories/study_repository.dart';
import '../../domain/models.dart';

/// 문제풀이 세션 설정.
class SessionConfig {
  const SessionConfig({
    required this.mode,
    required this.title,
    required this.questionIds,
  });

  final SessionMode mode;
  final String title;
  final List<String> questionIds;
}

/// 세션에서 푼 한 문항.
class AnsweredItem {
  const AnsweredItem({
    required this.question,
    required this.selectedIdx,
    required this.result,
  });

  final QuestionDetail question;
  final int? selectedIdx;
  final AttemptResult result;
}

enum SessionPhase {
  loading,

  /// 선지를 고르고 확신도를 누르기 전.
  answering,

  /// 채점 결과와 해설을 보는 중.
  graded,

  /// 모든 문항을 마침.
  finished,
  error,
}

/// 문제풀이 세션의 상태와 진행 로직. 위젯과 분리해 단위 테스트할 수 있다.
class SessionController extends ChangeNotifier {
  SessionController({
    required this.config,
    required this._content,
    required this._study,
    Stopwatch? stopwatch,
  }) : _stopwatch = stopwatch ?? Stopwatch();

  final SessionConfig config;
  final ContentRepository _content;
  final StudyRepository _study;
  final Stopwatch _stopwatch;

  SessionPhase phase = SessionPhase.loading;
  int index = 0;
  QuestionDetail? current;
  int? selectedIdx;
  AttemptResult? result;
  bool bookmarked = false;
  bool submitting = false;
  String? errorMessage;

  /// 지금 문항을 이번 풀이 전에 풀었던 기록(최근 풀이부터).
  List<QuestionAttempt> previousAttempts = const [];

  final List<AnsweredItem> answered = [];

  String? _sessionId;
  bool _disposed = false;

  int get total => config.questionIds.length;
  bool get isLast => index >= total - 1;
  Duration get elapsed => _stopwatch.elapsed;
  int get correctCount => answered.where((a) => a.result.isCorrect).length;
  int get totalElapsedMs =>
      answered.fold(0, (sum, a) => sum + a.result.elapsedMs);

  /// 다시 풀 필요가 있는 문항(오답 + 찍어서 맞힌 문항) id.
  List<String> get retryIds => [
    for (final a in answered)
      if (!a.result.outcome.countsAsLearned &&
          a.result.outcome != AttemptOutcome.shaky)
        a.question.id,
  ];

  Future<void> start() async {
    try {
      _sessionId = await _study.startSession(
        mode: config.mode,
        title: config.title,
        questionCount: total,
      );
      await _load();
    } catch (e) {
      _fail(e);
    }
  }

  /// 선지를 고른다. 같은 선지를 다시 누르면 선택을 푼다.
  void select(int idx) {
    if (phase != SessionPhase.answering || submitting) return;
    selectedIdx = selectedIdx == idx ? null : idx;
    _notify();
  }

  /// 확신도를 눌러 채점한다. "모르겠어요"는 선지를 고르지 않아도 된다.
  Future<void> submit(Confidence confidence) async {
    final question = current;
    if (phase != SessionPhase.answering || submitting || question == null) {
      return;
    }
    if (selectedIdx == null && confidence != Confidence.noIdea) return;

    submitting = true;
    _stopwatch.stop();
    _notify();
    try {
      final r = await _study.recordAttempt(
        questionId: question.id,
        selectedIdx: selectedIdx,
        confidence: confidence,
        elapsedMs: _stopwatch.elapsedMilliseconds,
        sessionId: _sessionId,
      );
      result = r;
      answered.add(
        AnsweredItem(question: question, selectedIdx: selectedIdx, result: r),
      );
      phase = SessionPhase.graded;
    } catch (e) {
      _fail(e);
    } finally {
      submitting = false;
      _notify();
    }
  }

  /// 다음 문항으로. 마지막 문항이었으면 세션을 끝낸다.
  Future<void> next() async {
    if (phase != SessionPhase.graded) return;
    if (isLast) {
      await finish();
      return;
    }
    index++;
    phase = SessionPhase.loading;
    _notify();
    try {
      await _load();
    } catch (e) {
      _fail(e);
    }
  }

  /// 세션을 끝낸다(중간에 나가는 경우 포함).
  Future<void> finish() async {
    _stopwatch.stop();
    final id = _sessionId;
    if (id != null) {
      try {
        await _study.finishSession(id);
      } catch (_) {
        // 종료 시각 기록 실패는 풀이 기록에 영향을 주지 않으므로 무시한다.
      }
    }
    phase = SessionPhase.finished;
    _notify();
  }

  Future<void> toggleBookmark() async {
    final question = current;
    if (question == null) return;
    bookmarked = await _study.toggleBookmark(question.id);
    _notify();
  }

  /// 앱이 백그라운드로 가면 풀이 시간을 멈춘다.
  void pause() {
    if (phase == SessionPhase.answering) _stopwatch.stop();
  }

  void resume() {
    if (phase == SessionPhase.answering && !submitting) _stopwatch.start();
  }

  Future<void> _load() async {
    // 번들 갱신으로 사라진 문항은 건너뛴다.
    QuestionDetail? question;
    while (index < total) {
      question = await _content.question(config.questionIds[index]);
      if (question != null && question.choices.isNotEmpty) break;
      question = null;
      index++;
    }
    if (question == null) {
      await finish();
      return;
    }
    current = question;
    previousAttempts = await _study.history(question.id);
    bookmarked = await _study.isBookmarked(question.id);
    selectedIdx = null;
    result = null;
    _stopwatch
      ..reset()
      ..start();
    phase = SessionPhase.answering;
    _notify();
  }

  void _fail(Object error) {
    _stopwatch.stop();
    errorMessage = '$error';
    phase = SessionPhase.error;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _stopwatch.stop();
    super.dispose();
  }
}
