import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/features/session/ui/move_card_screen.dart';

import '../features/session/ui/move_card_screen_test.dart' show finishMove;
import '../helpers/pump_app.dart';

void main() {
  // R1 (review final): when the new session cannot be saved, Go still goes on
  // to the move card (ARCHITECTURE "Errors": keep it in memory, log it).
  testWidgets('R1: Go still opens /move when the session cannot be saved', (
    tester,
  ) async {
    final fakes = await pumpHopApp(tester);
    fakes.store.failWrites = true;
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(find.byType(MoveCardScreen), findsOneWidget);
    expect(fakes.speech.spoken, hasLength(1));
  });

  testWidgets('R1: the unsaved session is saved by the next good write', (
    tester,
  ) async {
    final fakes = await pumpHopApp(tester);
    fakes.store.failWrites = true;
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(fakes.store.text!.contains('"sessions":[]'), isTrue);
    fakes.store.failWrites = false;
    await finishMove(tester, fakes);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(fakes.store.text!.contains('"sessions":[]'), isFalse);
    expect(RegExp('"moves"').allMatches(fakes.store.text!), hasLength(1));
    expect(fakes.store.text!.contains('"done"'), isTrue);
  });
}
