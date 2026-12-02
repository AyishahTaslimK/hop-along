import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/parent/domain/gate_sum.dart';

void main() {
  test('sums are 10-19 plus 2-9', () {
    final random = Random(7);
    final seen = <int>{};
    for (var i = 0; i < 500; i++) {
      final s = GateSum.next(random);
      expect(s.a, inInclusiveRange(10, 19));
      expect(s.b, inInclusiveRange(2, 9));
      expect(s.answer, s.a + s.b);
      expect(s.prompt, 'What is ${s.a} + ${s.b}?');
      seen.add(s.a);
    }
    expect(seen, hasLength(10));
  });

  test('the same seed gives the same sums', () {
    final a = GateSum.next(Random(3));
    final b = GateSum.next(Random(3));
    expect(a.prompt, b.prompt);
  });

  test('a new sum differs from the one before', () {
    final random = Random(1);
    var last = GateSum.next(random);
    for (var i = 0; i < 200; i++) {
      final next = GateSum.next(random, not: last);
      expect(next.prompt, isNot(last.prompt));
      last = next;
    }
  });
}
