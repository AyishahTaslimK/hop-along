import 'dart:math';

/// The grown-ups gate question: two numbers, 10 to 19 plus 2 to 9.
/// Pure: the [Random] comes in, so tests seed it.
class GateSum {
  const GateSum(this.a, this.b);

  final int a;
  final int b;

  int get answer => a + b;
  String get prompt => 'What is $a + $b?';

  /// A new sum. With [not], never the same sum again.
  static GateSum next(Random random, {GateSum? not}) {
    while (true) {
      final sum = GateSum(10 + random.nextInt(10), 2 + random.nextInt(8));
      if (not == null || sum.a != not.a || sum.b != not.b) return sum;
    }
  }
}
