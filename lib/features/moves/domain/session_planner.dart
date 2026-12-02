import 'dart:math';

import '../../progress/domain/progress_doc.dart';
import 'moves.dart';

/// Picks today's five moves. Pure: randomness comes in as [Random].
abstract final class SessionPlanner {
  /// One move from each skill group, in a shuffled order. Big-space moves
  /// are left out in a small room. Moves in [lastMoveIds] are avoided while
  /// other moves of the group exist.
  static List<String> plan(
    Settings settings,
    List<String> lastMoveIds,
    Random random,
  ) {
    final picks = <String>[];
    for (final group in SkillGroup.values) {
      var pool = kMoves
          .where(
            (m) =>
                m.group == group &&
                (settings.space == Space.big || !m.bigSpace),
          )
          .toList();
      final fresh = pool.where((m) => !lastMoveIds.contains(m.id)).toList();
      if (fresh.isNotEmpty) pool = fresh;
      picks.add(pool[random.nextInt(pool.length)].id);
    }
    picks.shuffle(random);
    return picks;
  }
}
