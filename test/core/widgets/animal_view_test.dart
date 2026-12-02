import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hop_along/core/theme/tokens.dart';
import 'package:hop_along/core/widgets/animal_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_widget.dart';

String shownAsset(WidgetTester tester) {
  final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
  return (svg.bytesLoader as SvgAssetLoader).assetName;
}

void main() {
  testWidgets('swaps frames every 450 ms', (tester) async {
    final ticker = await pumpHopWidget(
      tester,
      const AnimalView(animalId: 'frog', size: 200),
    );
    expect(ticker.every, const Duration(milliseconds: 450));
    expect(shownAsset(tester), 'assets/animals/frog_1.svg');
    ticker.fire();
    await tester.pump();
    expect(shownAsset(tester), 'assets/animals/frog_2.svg');
    ticker.fire();
    await tester.pump();
    expect(shownAsset(tester), 'assets/animals/frog_1.svg');
  });

  testWidgets('holds frame 1 under reduce motion', (tester) async {
    final ticker = await pumpHopWidget(
      tester,
      const AnimalView(animalId: 'frog', size: 200),
      disableAnimations: true,
    );
    expect(ticker.active, 0);
    ticker.fire();
    await tester.pump();
    expect(shownAsset(tester), 'assets/animals/frog_1.svg');
  });

  testWidgets('silhouette shows tinted art and a question mark', (
    tester,
  ) async {
    await pumpHopWidget(
      tester,
      const AnimalView(
        animalId: 'frog',
        size: 200,
        mode: AnimalMode.silhouette,
      ),
    );
    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(
      svg.colorFilter,
      ColorFilter.mode(HopTokens.light.silhouette, BlendMode.srcIn),
    );
    expect(find.text('?'), findsOneWidget);
  });
  testWidgets('sleep mode shows a z in textSecondary that drifts up', (
    tester,
  ) async {
    final ticker = await pumpHopWidget(
      tester,
      const AnimalView(animalId: 'frog', size: 200, mode: AnimalMode.sleep),
    );
    final z = find.text('z');
    expect(z, findsOneWidget);
    expect(tester.widget<Text>(z).style!.color, HopTokens.light.textSecondary);
    final y0 = tester.getTopLeft(z).dy;
    ticker.fire();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(z).dy, lessThan(y0));
  });

  testWidgets('the z stays still under reduce motion', (tester) async {
    final ticker = await pumpHopWidget(
      tester,
      const AnimalView(animalId: 'frog', size: 200, mode: AnimalMode.sleep),
      disableAnimations: true,
    );
    final z = find.text('z');
    expect(z, findsOneWidget);
    expect(ticker.active, 0);
    final y0 = tester.getTopLeft(z).dy;
    ticker.fire();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(z).dy, y0);
  });
}
