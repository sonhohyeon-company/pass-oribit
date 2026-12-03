import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/core/widgets/prose.dart';

void main() {
  const wj = '⁠';

  test('낱말 안에는 줄바꿈 금지 문자를 넣고 띄어쓰기는 그대로 둔다', () {
    expect(keepAll('기출 문제'), '기$wj출 문$wj제');
  });

  test('한 글자 낱말과 공백·줄바꿈은 바꾸지 않는다', () {
    expect(keepAll('이 것\n은'), '이 것\n은');
    expect(keepAll(''), '');
  });

  test('아주 긴 낱말은 화면을 넘치지 않도록 그대로 둔다', () {
    const url = 'https://www.example.com/path';
    expect(keepAll(url), url);
  });

  test('원래 글자는 순서대로 모두 남는다', () {
    const text = '「행정기본법」 제14조 제2항은 처분 당시의 법령등에 따른다.';
    expect(keepAll(text).replaceAll(wj, ''), text);
  });
}
