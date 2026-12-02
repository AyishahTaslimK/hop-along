import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/widgets/animal_view.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';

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
}
