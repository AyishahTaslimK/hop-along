import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/widgets/animal_ids.dart';
import 'package:hop_along/features/progress/domain/sticker_rule.dart';

void main() {
  test('3 done gives exactly one unowned sticker', () {
    for (var seed = 0; seed < 30; seed++) {
      final pick = StickerRule.pick(
        ['frog', 'owl', 'cat'],
        {'frog', 'bear'},
        Random(seed),
      );
      expect(pick, isNotNull);
      expect(['owl', 'cat'], contains(pick));
    }
  });

  test('2 done gives none', () {
    expect(StickerRule.pick(['frog', 'owl'], <String>{}, Random(1)), isNull);
  });

  test('prefers an animal done in the session', () {
    for (var seed = 0; seed < 30; seed++) {
      final pick = StickerRule.pick(
        ['frog', 'owl', 'cat', 'bear'],
        {'frog', 'owl', 'cat'},
        Random(seed),
      );
      expect(pick, 'bear');
    }
  });

  test('picks any unowned animal when all done ones are owned', () {
    final owned = {...kAnimalIds}..remove('zebra');
    final pick = StickerRule.pick(['frog', 'owl', 'cat'], owned, Random(1));
    expect(pick, 'zebra');
  });

  test('all 30 owned gives none', () {
    expect(
      StickerRule.pick(['frog', 'owl', 'cat'], {...kAnimalIds}, Random(1)),
      isNull,
    );
  });
}
