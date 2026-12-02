import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/progress/data/progress_providers.dart';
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
}
