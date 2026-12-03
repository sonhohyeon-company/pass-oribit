import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// 모든 테스트에 앞서 실제 글꼴을 불러온다.
///
/// 기본 테스트 글꼴은 모든 글자가 정사각형이라 줄바꿈·넘침이 실제 화면과 다르게 나온다.
/// 앱이 쓰는 Pretendard 와 Material 아이콘 글꼴을 불러와 실제에 가까운 레이아웃으로 검증한다.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final pretendard = FontLoader('Pretendard');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    pretendard.addFont(_load('assets/fonts/Pretendard-$weight.otf'));
  }
  await pretendard.load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  final icons = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (flutterRoot != null && icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')..addFont(_load(icons.path));
    await loader.load();
  }

  await testMain();
}

Future<ByteData> _load(String path) async =>
    ByteData.sublistView(await File(path).readAsBytes());
