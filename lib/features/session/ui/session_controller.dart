import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../progress/data/progress_providers.dart';

class SessionState {
  const SessionState({
    required this.sessionId,
    required this.moveIds,
    this.index = 0,
  });

  final String sessionId;
  final List<String> moveIds;
  final int index;

  String get moveId => moveIds[index];
}

class SessionController extends Notifier<SessionState?> {
  @override
  SessionState? build() => null;

  /// Saves a new open session, then shows its first move.
  Future<void> start(List<String> moveIds) async {
    final session = await ref
        .read(progressRepositoryProvider)
        .startSession(moveIds);
    state = SessionState(sessionId: session.id, moveIds: moveIds);
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState?>(SessionController.new);
