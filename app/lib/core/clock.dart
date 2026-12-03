/// 현재 시각 공급자. 테스트에서 고정 시각으로 바꿔 끼울 수 있다.
abstract class Clock {
  /// 기기 현지 시각.
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// 테스트·시뮬레이션용 시계.
class FixedClock implements Clock {
  FixedClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;

  void advance(Duration duration) => current = current.add(duration);
}

/// 날짜를 정수(epoch day)로 다루기 위한 유틸.
///
/// "학습일"은 새벽 4시에 넘어간다. 자정을 넘겨 공부해도 같은 날 분량으로 쳐서
/// 오늘의 학습과 연속 학습일이 밤중에 초기화되지 않게 한다.
abstract final class StudyCalendar {
  static const int rolloverHour = 4;

  /// 달력 날짜 → 1970-01-01 기준 일수.
  static int epochDay(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// 새벽 4시 기준으로 넘어가는 학습일.
  static int studyDay(DateTime now) =>
      epochDay(now.subtract(const Duration(hours: rolloverHour)));

  /// epoch day → (UTC 자정으로 표현한) 날짜.
  static DateTime dateOf(int epochDay) =>
      DateTime.utc(1970, 1, 1).add(Duration(days: epochDay));
}
