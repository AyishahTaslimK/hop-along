import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  test('FakeClock returns the set time', () {
    final c = FakeClock(DateTime(2026, 12, 2, 23, 30));
    expect(c.now(), DateTime(2026, 12, 2, 23, 30));
    c.advance(const Duration(minutes: 45));
    expect(c.now(), DateTime(2026, 12, 3, 0, 15));
  });

  test('localDate uses the local calendar day', () {
    final c = FakeClock(DateTime(2026, 12, 2, 23, 30));
    expect(c.localDate(), '2026-12-02');
    c.advance(const Duration(minutes: 45));
    expect(c.localDate(), '2026-12-03');
  });
}
