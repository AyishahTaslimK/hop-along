import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/widgets/animal_ids.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';

import '../../../helpers/pump_app.dart';

/// Taps Go and skips all five moves.
Future<void> skipAll(WidgetTester tester) async {
  await tester.tap(find.text('Go'));
  await tester.pumpAndSettle();
  for (var i = 0; i < 5; i++) {
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
  }
}

/// Taps Go and does all five moves.
Future<void> doAll(WidgetTester tester, Fakes fakes) async {
  await tester.tap(find.text('Go'));
  await tester.pumpAndSettle();
  for (var i = 0; i < 5; i++) {
    await tester.tap(find.text('Start'));
    await tester.pump();
    fakes.clock.advance(const Duration(seconds: 20));
    fakes.ticker.fire();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('back from all-done goes home', (tester) async {
    await pumpHopApp(tester);
    await skipAll(tester);
    expect(find.text('Well done'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Hop Along'), findsOneWidget);
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('too few moves done shows the good try message', (tester) async {
    final fakes = await pumpHopApp(tester);
    await skipAll(tester);
    expect(
      find.text('Good try. Try again later for a sticker.'),
      findsOneWidget,
    );
    expect(
      fakes.speech.spoken.last,
      'Good try. Try again later for a sticker.',
    );
    expect(find.text('Bye'), findsOneWidget);
    await tester.tap(find.text('Bye'));
    await tester.pumpAndSettle();
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('five moves done shows a new sticker', (tester) async {
    final fakes = await pumpHopApp(tester);
    await doAll(tester, fakes);
    expect(find.textContaining('You got the'), findsOneWidget);
    expect(find.textContaining('sticker'), findsWidgets);
    expect(fakes.speech.spoken.last, startsWith('You got the'));
    await tester.tap(find.text('Bye'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget); // sticker count badge
  });

  testWidgets('book complete shows the complete message', (tester) async {
    final doc = ProgressDoc(
      stickers: [for (final id in kAnimalIds) Sticker(id, '2026-12-01')],
    );
    final fakes = await pumpHopApp(tester, doc: doc);
    await doAll(tester, fakes);
    expect(
      find.text('Sticker book complete. You have all 30 animals.'),
      findsOneWidget,
    );
    expect(find.textContaining('You got the'), findsNothing);
  });

  testWidgets('last sticker says the book is full', (tester) async {
    final doc = ProgressDoc(
      stickers: [
        for (final id in kAnimalIds)
          if (id != 'zebra') Sticker(id, '2026-12-01'),
      ],
    );
    final fakes = await pumpHopApp(tester, doc: doc);
    await doAll(tester, fakes);
    expect(find.text('You got the Zebra sticker'), findsOneWidget);
    expect(find.text('Your sticker book is full.'), findsOneWidget);
  });
}
