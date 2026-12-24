import 'dart:math' as math;

import 'package:ml_linalg/dtype.dart';
import 'package:ml_linalg/vector.dart';
import 'package:test/test.dart';

import '../dtype_to_title.dart';
import '../mutable_vector/mutable_vector_test_helpers.dart';

void main() {
  for (final dtype in [DType.float32, DType.float64]) {
    group(dtypeToVectorTestTitle[dtype], () {
      test('sum ignores padding after centering and squaring', () {
        final x = Vector.fromList([1, 2, 3], dtype: dtype);
        final centered = x - x.mean();

        expect(centered.pow(2).sum(), 2);
        expect(centered.sum(), 0);
      });

      test('sum ignores padding copied into a mutable vector', () {
        final x = Vector.fromList([1, 2, 3], dtype: dtype);
        final centered = x - x.mean();
        final mutable = centered.toMutable()..multiply(centered);
        final squared = mutable.toVector();

        expect(squared.toList(), [1, 0, 1]);
        expect(squared.sum(), 2);
      });

      test('division padding does not discard earlier contributions', () {
        final x = Vector.fromList([1, 2, 3, 4, 5], dtype: dtype);
        final ones = x / x;

        expect(ones.sum(), 5);
        expect(ones.sum(skipCaching: true), 5);
        expect(ones.mean(), 1);
        expect(ones.dot(ones), 5);
      });

      test('dot ignores padding in both operands', () {
        final x = Vector.fromList([1, 2, 3], dtype: dtype) - 2;
        final y = Vector.fromList([2, 3, 4], dtype: dtype) + 1;

        expect(x.dot(y), 2);
      });

      test('equal elements compare equal regardless of padding', () {
        final x = Vector.fromList([1, 2, 3], dtype: dtype) - 2;
        final y = Vector.fromList([-1, 0, 1], dtype: dtype);

        expect(x == y, isTrue);
        expect(x.hashCode, y.hashCode);
        expect(x.distanceTo(y), 0);
      });

      test('hashed collections find equal vectors with different padding', () {
        final x = Vector.filled(1, 2, dtype: dtype);
        final y = Vector.fromList([2], dtype: dtype);

        expect(x.hashCode, y.hashCode);
        expect({x}.contains(y), isTrue);
      });

      test('filled vectors only contribute their logical elements', () {
        for (var n = 1; n <= 9; n++) {
          final x = Vector.filled(n, 2, dtype: dtype);

          expect(x.sum(), 2 * n);
          expect(x.dot(x), 4 * n);
          expect(x.norm(), closeTo(2 * math.sqrt(n), 1e-6));
        }
      });

      test('reductions ignore nonzero padding in shared SIMD storage', () {
        final x = vectorWithPaddedTail(
          [1, 2, 3, 4, 5],
          dtype: dtype,
          paddingValue: 123,
        );

        expect(x.sum(), 15);
        expect(x.dot(x), 55);
      });
    });
  }
}
