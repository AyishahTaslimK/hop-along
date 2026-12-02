import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/progress/data/progress_providers.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';
import 'package:hop_along/features/session/domain/move_timer.dart';
import 'package:hop_along/features/session/ui/session_controller.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

/// Records what the store held when the cheer played.
class RecordingSound extends FakeSoundPlayer {
  RecordingSound(this.storeText);

  final String? Function() storeText;
  String? textAtCheer;

  @override
  Future<void> playCheer() async {
    textAtCheer = storeText();
    await super.playCheer();
  }
}

void main() {
  test('result is saved before the cheer', () async {
    late Fakes fakes;
    final sound = RecordingSound(() => fakes.store.text);
    fakes = Fakes(sound: sound);
    final container = ProviderContainer(overrides: fakeOverrides(fakes));
    addTearDown(container.dispose);
    await container.read(progressRepositoryProvider).load();
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.start(['frog', 'owl', 'cat', 'bear', 'duck']);
    controller.startMove();
    fakes.clock.advance(const Duration(seconds: 20));
    fakes.ticker.fire();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(sound.played, contains('cheer'));
    expect(sound.textAtCheer, contains('"result":"done"'));
    expect(
      container.read(sessionControllerProvider)!.phase,
      MovePhase.finished,
    );
  });

  test("skipped move is saved as skipped", () async {
    final fakes = Fakes();
    final container = ProviderContainer(overrides: fakeOverrides(fakes));
    addTearDown(container.dispose);
    await container.read(progressRepositoryProvider).load();
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.start(["frog", "owl", "cat", "bear", "duck"]);
    await controller.skip();
    final state = container.read(sessionControllerProvider)!;
    expect(state.index, 1);
    expect(state.results.first, MoveResult.skipped);
    expect(fakes.store.text, contains('"result":"skipped"'));
    expect(fakes.store.text, isNot(contains('"result":"done"')));
    expect(fakes.sound.played, isNot(contains("cheer")));
  });

  test("stopped session keeps results and gives no sticker", () async {
    final fakes = Fakes();
    final container = ProviderContainer(overrides: fakeOverrides(fakes));
    addTearDown(container.dispose);
    final repo = container.read(progressRepositoryProvider);
    await repo.load();
    final controller = container.read(sessionControllerProvider.notifier);
    await controller.start(["frog", "owl", "cat", "bear", "duck"]);
    controller.startMove();
    fakes.clock.advance(const Duration(seconds: 20));
    fakes.ticker.fire();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    await controller.stop();
    expect(container.read(sessionControllerProvider), isNull);
    final session = repo.doc.sessions.single;
    expect(session.moves.first.result, MoveResult.done);
    expect(session.finishedAt, isNull);
    expect(repo.doc.stickers, isEmpty);
    expect(fakes.ticker.active, 0);
    expect(fakes.sound.musicOn, isFalse);
  });
}
