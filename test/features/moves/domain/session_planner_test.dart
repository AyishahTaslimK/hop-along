import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/moves/domain/moves.dart';
import 'package:hop_along/features/moves/domain/session_planner.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';

void main() {
  test('five moves, one per skill group', () {
    for (var seed = 0; seed < 20; seed++) {
      final plan = SessionPlanner.plan(
        const Settings(),
        const [],
        Random(seed),
      );
      expect(plan, hasLength(5));
      final groups = plan.map((id) => moveById(id).group).toSet();
      expect(groups, SkillGroup.values.toSet());
    }
  });

  test('small room never picks big-space moves', () {
    for (var seed = 0; seed < 50; seed++) {
      final plan = SessionPlanner.plan(
        const Settings(space: Space.small),
        const [],
        Random(seed),
      );
      expect(plan.map((id) => moveById(id).bigSpace), everyElement(isFalse));
      expect(plan, hasLength(5));
      expect(
        plan.map((id) => moveById(id).group).toSet(),
        SkillGroup.values.toSet(),
      );
    }
  });

  test("avoids last session's moves when others exist", () {
    final first = SessionPlanner.plan(const Settings(), const [], Random(3));
    for (var seed = 0; seed < 50; seed++) {
      final next = SessionPlanner.plan(const Settings(), first, Random(seed));
      expect(next.toSet().intersection(first.toSet()), isEmpty);
    }
  });
}
