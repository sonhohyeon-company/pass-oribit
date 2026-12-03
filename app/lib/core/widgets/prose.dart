import 'package:material_ui/material_ui.dart';

/// 단어 안에서 줄이 바뀌지 않게 하는 보이지 않는 문자(WORD JOINER).
const _wordJoiner = '⁠';

/// 이보다 긴 낱말(URL 등)은 화면을 넘칠 수 있으므로 중간 줄바꿈을 허용한다.
const _maxJoinedLength = 12;

final _word = RegExp(r'\S+');

/// 한국어 문장이 낱말 중간에서 끊기지 않고 띄어쓰기에서만 줄바꿈되게 한다.
///
/// Flutter 는 한글을 글자 단위로 줄바꿈해 "기\n출문제" 처럼 끊긴다.
/// 낱말 안의 글자 사이에 WORD JOINER 를 넣어 CSS `word-break: keep-all` 과 같은 결과를 낸다.
String keepAll(String text) => text.replaceAllMapped(_word, (m) {
  final runes = m[0]!.runes;
  if (runes.length < 2 || runes.length > _maxJoinedLength) return m[0]!;
  return runes.map(String.fromCharCode).join(_wordJoiner);
});

/// 읽는 글(지문·선지·해설·안내문)용 텍스트. 낱말 단위로 줄바꿈한다.
///
/// 화면 낭독기에는 원래 문장을 그대로 전달한다.
class Prose extends StatelessWidget {
  const Prose(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      keepAll(text),
      semanticsLabel: text,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
