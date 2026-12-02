import 'dart:convert';
import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show Scaffold, TargetPlatform, Text;
import 'package:hop_along/features/moves/domain/moves.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';

import 'package:hop_along/features/session/ui/move_card_screen.dart'
    show stopAlertKey;

import '../../../helpers/pump_app.dart';

String promptOf(Fakes fakes, int index) {
  final saved = jsonDecode(fakes.store.text!) as Map<String, dynamic>;
  final moves = (saved['sessions'] as List).last['moves'] as List;
  return moveById(moves[index]['moveId'] as String).prompt;
}

/// Taps Start and lets the 20 s run out.
Future<void> finishMove(WidgetTester tester, Fakes fakes) async {
  await tester.tap(find.text('Start'));
  await tester.pump();
  fakes.clock.advance(const Duration(seconds: 20));
  fakes.ticker.fire();
  await tester.pump();
}

void main() {
  testWidgets('prompt spoken once and cheer at the end', (tester) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(fakes.speech.spoken, [promptOf(fakes, 0)]);
    await finishMove(tester, fakes);
    expect(fakes.sound.played.where((p) => p == 'cheer'), hasLength(1));
    expect(find.text('Well done'), findsOneWidget);
    expect(fakes.speech.spoken, hasLength(1));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(fakes.speech.spoken, [promptOf(fakes, 0), promptOf(fakes, 1)]);
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('wake lock and music follow the move', (tester) async {
    final fakes = await pumpHopApp(tester);
    expect(fakes.wakeLock.enabled, isFalse);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(fakes.wakeLock.enabled, isTrue);
    expect(fakes.sound.musicOn, isFalse);
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(fakes.sound.musicOn, isTrue);
    fakes.clock.advance(const Duration(seconds: 20));
    fakes.ticker.fire();
    await tester.pump();
    expect(fakes.sound.musicOn, isFalse);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('music stays off when music is off in settings', (tester) async {
    final fakes = await pumpHopApp(
      tester,
      doc: const ProgressDoc(settings: Settings(musicOn: false)),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(fakes.sound.musicOn, isFalse);
    expect(fakes.sound.played, isNot(contains('music')));
  });

  testWidgets('music off still speaks and cheers', (tester) async {
    final fakes = await pumpHopApp(
      tester,
      doc: const ProgressDoc(settings: Settings(musicOn: false)),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(fakes.speech.spoken, [promptOf(fakes, 0)]);
    await finishMove(tester, fakes);
    expect(fakes.sound.played, ['cheer']);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(fakes.speech.spoken, [promptOf(fakes, 0), promptOf(fakes, 1)]);
  });

  testWidgets('paused when the app goes to background', (tester) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    fakes.clock.advance(const Duration(seconds: 5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pump();
    expect(find.text('Paused'), findsOneWidget);
    expect(fakes.sound.musicOn, isFalse);
    fakes.clock.advance(const Duration(minutes: 1));
    fakes.ticker.fire();
    await tester.pump();
    expect(find.text('Well done'), findsNothing);
    expect(find.text('15'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('Paused'), findsNothing);
    fakes.clock.advance(const Duration(seconds: 15));
    fakes.ticker.fire();
    await tester.pump();
    expect(find.text('Well done'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('sound off banner on the first card', (tester) async {
    final fakes = await pumpHopApp(tester);
    fakes.volume.level = 0;
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    const banner = 'Turn the sound up so you can hear the animals.';
    expect(find.text(banner), findsOneWidget);
    await finishMove(tester, fakes);
    expect(find.text('Well done'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text(banner), findsNothing);
  });

  testWidgets("skip moves on without the cheer", (tester) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text("Go"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Skip"));
    await tester.pumpAndSettle();
    expect(fakes.sound.played, isNot(contains("cheer")));
    expect(fakes.speech.spoken, [promptOf(fakes, 0), promptOf(fakes, 1)]);
    expect(find.text(promptOf(fakes, 1)), findsOneWidget);
    expect(find.text("Start"), findsOneWidget);
  });

  testWidgets('R21: iOS stop alert uses Cupertino actions, Keep moving is '
      'the default', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await pumpHopApp(tester);
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    final actions = tester
        .widgetList<CupertinoDialogAction>(find.byType(CupertinoDialogAction))
        .toList();
    expect(actions, hasLength(2));
    final keep = actions.firstWhere(
      (a) => (a.child as Text).data == 'Keep moving',
    );
    final stop = actions.firstWhere((a) => (a.child as Text).data == 'Stop');
    expect(keep.isDefaultAction, isTrue);
    expect(stop.isDestructiveAction, isTrue);
  });

  testWidgets("stop alert pauses and keep moving resumes paused", (
    tester,
  ) async {
    final fakes = await pumpHopApp(tester);
    await tester.tap(find.text("Go"));
    await tester.pumpAndSettle();
    await tester.tap(find.text("Start"));
    await tester.pump();
    fakes.clock.advance(const Duration(seconds: 5));
    await tester.tap(find.text("Stop"));
    await tester.pumpAndSettle();
    expect(find.text("Stop today's moves?"), findsOneWidget);
    expect(find.text("Moves you finished are kept."), findsOneWidget);
    expect(fakes.sound.musicOn, isFalse);
    fakes.clock.advance(const Duration(minutes: 1));
    fakes.ticker.fire();
    await tester.tap(find.text("Keep moving"));
    await tester.pumpAndSettle();
    expect(find.text("Stop today's moves?"), findsNothing);
    expect(find.text("Paused"), findsOneWidget);
    expect(find.text("15"), findsOneWidget);
    await tester.tap(
      find.descendant(of: find.byType(Scaffold), matching: find.text("Stop")),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(stopAlertKey),
        matching: find.text("Stop"),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Hop Along"), findsOneWidget);
    expect(fakes.wakeLock.enabled, isFalse);
  });

  testWidgets("system back opens the stop alert", (tester) async {
    await pumpHopApp(tester);
    await tester.tap(find.text("Go"));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text("Stop today's moves?"), findsOneWidget);
    expect(find.text("Keep moving"), findsOneWidget);
  });
}
