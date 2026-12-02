import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart' show AppLifecycleState;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Text;
import 'package:hop_along/core/theme/tokens.dart';
import 'package:hop_along/core/widgets/animal_view.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';
import 'package:hop_along/features/stickers/ui/stickers_screen.dart';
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

  group('resting', () {
    Session done(String id) => Session(
      id: id,
      localDate: '2026-12-02',
      moves: const [SessionMove('frog', MoveResult.done)],
      finishedAt: '2026-12-02T08:00:00',
    );

    testWidgets('resting shows sleeping parade and words', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHopApp(
        tester,
        doc: ProgressDoc(sessions: [done('a'), done('b')]),
      );
      expect(
        find.text('The animals are resting. Come back tomorrow.'),
        findsOneWidget,
      );
      expect(find.text("You did all of today's moves."), findsOneWidget);
      expect(find.text('Go'), findsNothing);
      final views = tester.widgetList<AnimalView>(find.byType(AnimalView));
      expect(views, hasLength(5));
      expect(views.map((v) => v.mode), everyElement(AnimalMode.sleep));
      // Stickers still works.
      await tester.tap(find.text('Stickers'));
      await tester.pumpAndSettle();
      expect(find.byType(StickersScreen), findsOneWidget);
      handle.dispose();
    });

    testWidgets('with one session a day there is no second line', (
      tester,
    ) async {
      await pumpHopApp(
        tester,
        doc: ProgressDoc(
          settings: const Settings(sessionsPerDay: 1),
          sessions: [done('a')],
        ),
      );
      expect(
        find.text('The animals are resting. Come back tomorrow.'),
        findsOneWidget,
      );
      expect(find.text("You did all of today's moves."), findsNothing);
    });

    testWidgets('R5: resting lines use headline and a secondary colour', (
      tester,
    ) async {
      await pumpHopApp(
        tester,
        doc: ProgressDoc(sessions: [done('a'), done('b')]),
      );
      final first = tester.widget<Text>(
        find.text('The animals are resting. Come back tomorrow.'),
      );
      final second = tester.widget<Text>(
        find.text("You did all of today's moves."),
      );
      final ramp = HopTypeRamp(
        HopTokens.light.text,
        HopTokens.light.textSecondary,
      );
      expect(first.style!.fontSize, ramp.headline.fontSize);
      expect(second.style!.color, HopTokens.light.textSecondary);
    });

    testWidgets('R7: the resting parade is read once, with the resting line', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpHopApp(
        tester,
        doc: ProgressDoc(sessions: [done('a'), done('b')]),
      );
      expect(
        find.bySemanticsLabel(
          RegExp('^The animals are resting. Come back tomorrow.'),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('R8: with 2 sessions per day both lines are read once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpHopApp(
        tester,
        doc: ProgressDoc(
          settings: const Settings(sessionsPerDay: 2),
          sessions: [done('a'), done('b')],
        ),
      );
      expect(find.text("You did all of today's moves."), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp("You did all of today's moves")),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('The animals are resting')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('resume after midnight shows Go again', (tester) async {
      final fakes = await pumpHopApp(
        tester,
        doc: ProgressDoc(sessions: [done('a'), done('b')]),
      );
      expect(find.text('Go'), findsNothing);
      fakes.clock.advance(const Duration(hours: 15)); // 00:00 on Dec 3
      await tester.pump();
      expect(find.text('Go'), findsNothing); // nothing re-checked yet
      final b = tester.binding;
      b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      b.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      b.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      b.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      b.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Go'), findsOneWidget);
      expect(
        find.text('The animals are resting. Come back tomorrow.'),
        findsNothing,
      );
    });

    testWidgets('R2: home re-checks the day at the next local midnight', (
      tester,
    ) async {
      final fakes = await pumpHopApp(
        tester,
        doc: ProgressDoc(sessions: [done('a'), done('b')]),
      );
      expect(find.text('Go'), findsNothing);
      fakes.clock.advance(const Duration(hours: 15)); // 00:00 on Dec 3
      await tester.pump(const Duration(hours: 14));
      expect(find.text('Go'), findsNothing); // not midnight yet
      await tester.pump(const Duration(hours: 1));
      await tester.pump();
      expect(find.text('Go'), findsOneWidget);
    });

    testWidgets('home on top again re-checks the day', (tester) async {
      final fakes = await pumpHopApp(
        tester,
        doc: ProgressDoc(sessions: [done('a'), done('b')]),
      );
      await tester.tap(find.text('Stickers'));
      await tester.pumpAndSettle();
      fakes.clock.advance(const Duration(hours: 15));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Go'), findsOneWidget);
    });
  });
}
