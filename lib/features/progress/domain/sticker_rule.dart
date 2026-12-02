import 'dart:math';

import '../../moves/domain/moves.dart';

/// Decides the sticker for a finished session. Pure.
abstract final class StickerRule {
  static const movesNeeded = 3;

  /// The animal id earned, or null. [doneMoveIds] are the moves done in the
  /// session (a move id is its animal id). Needs 3 or more done and at least
  /// one animal not in [owned]; prefers an unowned animal done in the session.
  static String? pick(
    List<String> doneMoveIds,
    Set<String> owned,
    Random random,
  ) {
    if (doneMoveIds.length < movesNeeded) return null;
    final unowned = [
      for (final m in kMoves)
        if (!owned.contains(m.id)) m.id,
    ];
    if (unowned.isEmpty) return null;
    final fromSession = [
      for (final id in doneMoveIds)
        if (unowned.contains(id)) id,
    ];
    final pool = fromSession.isEmpty ? unowned : fromSession;
    return pool[random.nextInt(pool.length)];
  }
}
