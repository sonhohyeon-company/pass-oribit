/// 앱 이름과 버전. 버전은 `pubspec.yaml` 의 `version` 과 맞춘다
/// (`test/app_info_test.dart` 가 두 값이 같은지 확인한다).
abstract final class AppInfo {
  static const name = '합격궤도';
  static const englishName = 'PASS ORBIT';
  static const version = '0.1.0';
}
