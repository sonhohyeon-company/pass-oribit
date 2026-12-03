import 'clock.dart';

/// 화면 표시용 문자열 포맷 모음(한국어).
abstract final class Fmt {
  static const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

  /// `2027년 3월 27일 (토)`
  static String fullDate(int epochDay) {
    final d = StudyCalendar.dateOf(epochDay);
    return '${d.year}년 ${d.month}월 ${d.day}일 (${_weekdays[d.weekday - 1]})';
  }

  /// `3월 27일`
  static String monthDay(int epochDay) {
    final d = StudyCalendar.dateOf(epochDay);
    return '${d.month}월 ${d.day}일';
  }

  /// `3/27`
  static String shortDate(int epochDay) {
    final d = StudyCalendar.dateOf(epochDay);
    return '${d.month}/${d.day}';
  }

  /// 요일 한 글자.
  static String weekday(int epochDay) =>
      _weekdays[StudyCalendar.dateOf(epochDay).weekday - 1];

  /// `D-114`, `D-DAY`, `D+3`
  static String dDay(int daysLeft) {
    if (daysLeft == 0) return 'D-DAY';
    return daysLeft > 0 ? 'D-$daysLeft' : 'D+${-daysLeft}';
  }

  /// `오늘`, `내일`, `3일 뒤`, `2일 전`
  static String relativeDay(int epochDay, int today) {
    final diff = epochDay - today;
    if (diff == 0) return '오늘';
    if (diff == 1) return '내일';
    if (diff == -1) return '어제';
    return diff > 0 ? '$diff일 뒤' : '${-diff}일 전';
  }

  /// `1시간 30분`, `45분`
  static String minutes(int minutes) {
    if (minutes < 60) return '$minutes분';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '$h시간' : '$h시간 $m분';
  }

  /// `1:05` (분:초) 타이머 표기.
  static String timer(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// `42초`, `1분 5초`
  static String seconds(int ms) {
    final total = (ms / 1000).round();
    if (total < 60) return '$total초';
    final s = total % 60;
    return s == 0 ? '${total ~/ 60}분' : '${total ~/ 60}분 $s초';
  }

  /// `87%`. null 이면 `–`.
  static String percent(double? ratio) =>
      ratio == null ? '–' : '${(ratio * 100).round()}%';

  /// `YYYY-MM-DD` → epoch day. 형식이 틀리면 null.
  static int? parseIsoDate(String? iso) {
    if (iso == null) return null;
    final d = DateTime.tryParse(iso);
    return d == null ? null : StudyCalendar.epochDay(d);
  }

  /// 긴 지문을 목록용 한 줄로 줄인다.
  static String oneLine(String text) =>
      text.replaceAll(RegExp(r'\s+'), ' ').trim();
}
