import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/core/app_info.dart';

void main() {
  test('앱에 표시하는 버전이 pubspec.yaml 과 같다', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([0-9.]+)',
      multiLine: true,
    ).firstMatch(pubspec)![1];
    expect(AppInfo.version, version);
  });
}
