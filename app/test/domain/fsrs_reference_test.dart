import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pass_orbit/domain/models.dart';
import 'package:pass_orbit/domain/srs/fsrs.dart';

/// Dart FSRS 구현이 공식 참조 구현(py-fsrs)과 같은 값을 내는지 검증한다.
/// 기준 벡터는 `tool/gen_fsrs_vectors.py` 로 생성한다.
void main() {
  final fixture =
      jsonDecode(
            File('test/fixtures/fsrs_reference_vectors.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final cases = (fixture['cases'] as List).cast<Map<String, dynamic>>();

  test('기준 벡터가 충분히 들어 있다', () {
    expect(fixture['generator'], 'py-fsrs');
    expect(cases.length, greaterThanOrEqualTo(30));
  });

  for (final c in cases) {
    test('py-fsrs ${fixture['version']} 와 일치: ${c['name']}', () {
      const fsrs = Fsrs();
      final retention = (c['desired_retention'] as num).toDouble();
      MemoryState? state;

      for (final step in (c['steps'] as List).cast<Map<String, dynamic>>()) {
        final gap = step['gap_days'] as int;
        final rating = Rating.fromCode(step['rating'] as int);
        final expectedR = step['retrievability_before'] as num?;

        if (state == null) {
          expect(expectedR, isNull);
          state = fsrs.initial(rating);
        } else {
          final r = fsrs.retrievability(
            elapsedDays: gap,
            stability: state.stability,
          );
          expect(r, closeTo(expectedR!.toDouble(), 1e-9));
          state = fsrs.next(state, rating, elapsedDays: gap);
        }

        expect(
          state.stability,
          closeTo((step['stability'] as num).toDouble(), 1e-7),
        );
        expect(
          state.difficulty,
          closeTo((step['difficulty'] as num).toDouble(), 1e-9),
        );
        expect(
          fsrs.nextInterval(
            stability: state.stability,
            desiredRetention: retention,
          ),
          step['scheduled_days'],
        );
      }
    });
  }
}
