import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/widgets/animal_view.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';
import 'package:hop_along/features/session/ui/move_card_screen.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('home shows parade, Go, Stickers and Grown-ups', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHopApp(
      tester,
      doc: const ProgressDoc(
        stickers: [Sticker('frog', '2026-12-01'), Sticker('owl', '2026-12-01')],
      ),
    );
    expect(find.text('Hop Along'), findsOneWidget);
    expect(find.byType(AnimalView), findsNWidgets(5));
    expect(find.text('Go'), findsOneWidget);
    expect(find.text('Stickers'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Grown-ups'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r"^Today's animals: \w+(, \w+){4}$")),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel("Go, start today's moves"), findsOneWidget);
    handle.dispose();
  });

  testWidgets('R3: a second tap on Go while starting does nothing', (
    tester,
  ) async {
    final fakes = await pumpHopApp(tester);
    final go = find.text('Go');
    await tester.tap(go);
    await tester.tap(go, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(fakes.speech.spoken, hasLength(1));
    expect(RegExp('"finishedAt"').allMatches(fakes.store.text!), hasLength(1));
    expect(find.byType(MoveCardScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop').last);
    await tester.pumpAndSettle();
    expect(find.byType(MoveCardScreen), findsNothing);
  });

  testWidgets('R10: Go, Stickers and Grown-ups are disabled for screen readers '
      'while the first-run note is due', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHopApp(tester, firstRun: true);
    for (final label in ["Go, start today's moves", 'Stickers, 0']) {
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(
        node.getSemanticsData().flagsCollection.isEnabled,
        Tristate.isFalse,
        reason: label,
      );
    }
    final grown = tester.getSemantics(find.bySemanticsLabel('Grown-ups'));
    expect(
      grown.getSemanticsData().flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    handle.dispose();
  });
}
