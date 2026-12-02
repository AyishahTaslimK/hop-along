import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/hop_theme.dart';
import 'package:hop_along/core/theme/tokens.dart';
import 'package:hop_along/core/widgets/animal_ids.dart';
import 'package:hop_along/core/widgets/animal_view.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';
import 'package:material_ui/material_ui.dart' show Icon, Icons, Scaffold;

import '../../helpers/pump_app.dart';

List<AnimalView> views(WidgetTester tester, AnimalMode mode) => tester
    .widgetList<AnimalView>(find.byType(AnimalView))
    .where((v) => v.mode == mode)
    .toList();

void main() {
  testWidgets('earned in colour, others silhouette with question mark', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final fakes = await pumpHopApp(
      tester,
      path: '/stickers',
      doc: const ProgressDoc(
        stickers: [Sticker('frog', '2026-12-01'), Sticker('owl', '2026-12-01')],
      ),
    );
    expect(find.text('Sticker book'), findsOneWidget);
    expect(find.text('2 of 30'), findsOneWidget);
    expect(find.text('Frog'), findsOneWidget);
    expect(find.text('Owl'), findsOneWidget);
    expect(views(tester, AnimalMode.silhouette), hasLength(28));
    expect(find.text('?'), findsNWidgets(28));
    expect(find.bySemanticsLabel('Frog sticker'), findsOneWidget);
    expect(find.bySemanticsLabel('Not earned yet'), findsNWidgets(28));
    expect(
      find.text('No stickers yet. Do today\'s moves to get one.'),
      findsNothing,
    );
    await tester.tap(find.text('Frog'));
    await tester.pump();
    expect(fakes.speech.spoken, ['Frog']);
    await tester.pump(const Duration(seconds: 2));
    handle.dispose();
  });

  testWidgets('empty book shows the empty message', (tester) async {
    await pumpHopApp(tester, path: '/stickers');
    expect(
      find.text('No stickers yet. Do today\'s moves to get one.'),
      findsOneWidget,
    );
    expect(find.text('0 of 30'), findsOneWidget);
    expect(views(tester, AnimalMode.silhouette), hasLength(30));
  });

  testWidgets('full book shows the banner', (tester) async {
    await pumpHopApp(
      tester,
      path: '/stickers',
      doc: ProgressDoc(
        stickers: [for (final id in kAnimalIds) Sticker(id, '2026-12-01')],
      ),
    );
    expect(find.text('All 30 animals. Well done.'), findsOneWidget);
    expect(find.text('30 of 30'), findsOneWidget);
    expect(views(tester, AnimalMode.silhouette), isEmpty);
  });

  testWidgets('back chevron returns home', (tester) async {
    await pumpHopApp(tester);
    await tester.tap(find.text('Stickers'));
    await tester.pumpAndSettle();
    expect(find.text('Sticker book'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Go'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('R6: every cell is a surface card with a border', (tester) async {
    await pumpHopApp(tester, path: '/stickers');
    final surface = tester.element(find.byType(Scaffold)).tokens.surface;
    final cards = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where((d) {
          final deco = d.decoration;
          return deco is BoxDecoration &&
              deco.color == surface &&
              deco.border != null &&
              deco.borderRadius == BorderRadius.circular(HopRadius.card);
        });
    expect(cards, hasLength(30));
  });

  testWidgets('R17: back icon follows the platform', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await pumpHopApp(tester, path: '/stickers');
    final icon = tester.widget<Icon>(
      find.descendant(of: find.byTooltip('Back'), matching: find.byType(Icon)),
    );
    expect(icon.icon, Icons.arrow_back);
  });
}
