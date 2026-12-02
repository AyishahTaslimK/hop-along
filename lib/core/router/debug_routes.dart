import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/moves/domain/moves.dart';
import '../../features/progress/data/progress_providers.dart';
import '../../features/progress/data/progress_repository.dart';
import '../../features/progress/domain/progress_doc.dart';
import '../../features/session/ui/all_done_screen.dart';
import '../../features/session/ui/session_controller.dart';
import '../../features/stickers/ui/stickers_screen.dart';

/// Pins a session state so a screen can be shown without playing a session.
class _FixedSession extends SessionController {
  _FixedSession(this.fixed);

  final SessionState fixed;

  @override
  SessionState? build() => fixed;
}

SessionState _done(FinishOutcome outcome) => SessionState(
  sessionId: 'debug',
  moveIds: outcome.animalIds,
  results: List.filled(5, null),
  complete: true,
  outcome: outcome,
);

const _five = ['frog', 'flamingo', 'bear', 'giraffe', 'duck'];

FinishOutcome _outcome(String kind) => switch (kind) {
  'earned' => const FinishOutcome(
    sticker: 'frog',
    doneCount: 5,
    bookWasComplete: false,
    bookNowComplete: false,
    animalIds: _five,
  ),
  'full' => const FinishOutcome(
    sticker: 'zebra',
    doneCount: 5,
    bookWasComplete: false,
    bookNowComplete: true,
    animalIds: _five,
  ),
  'complete' => const FinishOutcome(
    sticker: null,
    doneCount: 5,
    bookWasComplete: true,
    bookNowComplete: false,
    animalIds: _five,
  ),
  _ => const FinishOutcome(
    sticker: null,
    doneCount: 1,
    bookWasComplete: false,
    bookNowComplete: false,
    animalIds: _five,
  ),
};

Widget _scoped(List<Override> overrides, Widget child) =>
    ProviderScope(overrides: overrides, child: child);

/// Debug builds only: seeded screens for screenshots.
List<GoRoute> debugRoutes() => [
  GoRoute(
    path: '/debug/done/:kind',
    builder: (context, state) => _scoped([
      sessionControllerProvider.overrideWith(
        () => _FixedSession(_done(_outcome(state.pathParameters['kind']!))),
      ),
    ], const AllDoneScreen()),
  ),
  GoRoute(
    path: '/debug/stickers/:count',
    builder: (context, state) {
      final n = int.parse(state.pathParameters['count']!);
      final doc = ProgressDoc(
        stickers: [for (final m in kMoves.take(n)) Sticker(m.id, '2026-12-01')],
      );
      return _scoped([
        progressDocProvider.overrideWith((ref) => Stream.value(doc)),
      ], const StickersScreen());
    },
  ),
];
