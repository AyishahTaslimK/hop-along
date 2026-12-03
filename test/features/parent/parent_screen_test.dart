import 'dart:async';
import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoDialogAction,
        CupertinoAlertDialog,
        CupertinoSlidingSegmentedControl;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hop_along/core/widgets/animal_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:hop_along/features/moves/domain/moves.dart';
import 'package:hop_along/features/parent/ui/parent_screen.dart';
import 'package:hop_along/features/progress/data/progress_providers.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';
import 'package:material_ui/material_ui.dart' show Switch, TextButton, Theme;

import '../../helpers/pump_app.dart';

const _doc = ProgressDoc(
  stickers: [Sticker('frog', '2026-12-01'), Sticker('owl', '2026-12-01')],
  sessions: [
    Session(
      id: 's-1',
      localDate: '2026-12-01',
      moves: [SessionMove('frog', MoveResult.done)],
      finishedAt: '2026-12-01T09:00:00',
    ),
  ],
);

Future<Fakes> _openParent(WidgetTester tester) async {
  final fakes = await pumpHopApp(tester, doc: _doc);
  unawaited(GoRouter.of(tester.element(find.text('Go'))).push('/parent'));
  await tester.pumpAndSettle();
  expect(find.byType(ParentScreen), findsOneWidget);
  return fakes;
}

Future<void> _tapDelete(WidgetTester tester) async {
  await tester.tap(find.text('Delete all progress'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('R7: Space and Sessions per day are each read once', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _openParent(tester);
    expect(find.bySemanticsLabel('Space'), findsOneWidget);
    expect(find.bySemanticsLabel('Sessions per day'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('delete confirm shows the exact words', (tester) async {
    await _openParent(tester);
    expect(find.text('Progress'), findsOneWidget);
    await _tapDelete(tester);
    expect(find.text('Delete all progress?'), findsOneWidget);
    expect(
      find.text('All stickers will be removed. This cannot be undone.'),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    for (final label in ['Cancel', 'Delete']) {
      expect(
        find.ancestor(of: find.text(label), matching: find.byType(TextButton)),
        findsOneWidget,
      );
    }
  });

  testWidgets(
    'on iOS the alert is Cupertino: Cancel default, Delete destructive',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await _openParent(tester);
      await _tapDelete(tester);
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      final actions = tester
          .widgetList<CupertinoDialogAction>(find.byType(CupertinoDialogAction))
          .toList();
      expect(actions, hasLength(2));
      expect(actions[0].isDefaultAction, isTrue);
      expect(actions[0].isDestructiveAction, isFalse);
      expect(actions[1].isDestructiveAction, isTrue);
      expect(actions[1].isDefaultAction, isFalse);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    },
  );

  testWidgets('cancel keeps progress, delete goes home with the note', (
    tester,
  ) async {
    final fakes = await _openParent(tester);
    await _tapDelete(tester);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentScreen), findsOneWidget);
    expect(find.text('Delete all progress?'), findsNothing);
    var saved = jsonDecode(fakes.store.text!) as Map<String, dynamic>;
    expect((saved['stickers'] as List), hasLength(2));
    expect((saved['sessions'] as List), hasLength(1));

    await _tapDelete(tester);
    await tester.tap(find.text('Delete'));
    // A second tap while the alert closes does nothing.
    await tester.tap(find.text('Delete'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(ParentScreen), findsNothing);
    expect(find.text('Before you start'), findsOneWidget);
    saved = jsonDecode(fakes.store.text!) as Map<String, dynamic>;
    expect(saved['stickers'], isEmpty);
    expect(saved['sessions'], isEmpty);
    expect(saved['settings']['safetyNoteSeen'], false);
    expect(saved['settings']['musicOn'], true);
    // The locked note: OK is the only way out, then Go and zero stickers.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Before you start'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Go'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('a failed delete keeps everything and stays on Grown-ups', (
    tester,
  ) async {
    final fakes = await _openParent(tester);
    fakes.store.failWrites = true;
    await _tapDelete(tester);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentScreen), findsOneWidget);
    expect(find.text('Before you start'), findsNothing);
    final saved = jsonDecode(fakes.store.text!) as Map<String, dynamic>;
    expect(saved['stickers'], hasLength(2));
  });

  testWidgets('the Delete row is destructive colour', (tester) async {
    await _openParent(tester);
    final text = tester.widget<Text>(find.text('Delete all progress'));
    final theme = Theme.of(tester.element(find.byType(ParentScreen)));
    expect(text.style!.color, isNot(theme.colorScheme.onSurface));
    expect(text.style!.color, theme.colorScheme.error);
  });

  Map<String, dynamic> savedSettings(Fakes fakes) =>
      (jsonDecode(fakes.store.text!) as Map<String, dynamic>)['settings']
          as Map<String, dynamic>;

  testWidgets('space choice saves at once', (tester) async {
    final fakes = await _openParent(tester);
    expect(find.text('Space'), findsOneWidget);
    expect(find.text('Small room'), findsOneWidget);
    expect(find.text('Big room or outdoors'), findsOneWidget);
    expect(
      find.text('Small room leaves out running and big jumps.'),
      findsOneWidget,
    );
    expect(savedSettings(fakes)['space'], 'big');
    await tester.tap(find.text('Small room'));
    await tester.pump();
    expect(savedSettings(fakes)['space'], 'small');
    await tester.pumpAndSettle();
    // Back on home the parade has no big-space moves.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final ids = [
      for (final v in tester.widgetList<AnimalView>(find.byType(AnimalView)))
        v.animalId,
    ];
    expect(ids, hasLength(5));
    expect(ids.map((id) => moveById(id).bigSpace), everyElement(isFalse));
    // And back to big again.
    unawaited(GoRouter.of(tester.element(find.text('Go'))).push('/parent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Big room or outdoors'));
    await tester.pumpAndSettle();
    expect(savedSettings(fakes)['space'], 'big');
  });

  testWidgets('on iOS space and sessions are sliding segmented controls', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final fakes = await _openParent(tester);
    expect(
      find.byType(CupertinoSlidingSegmentedControl<Space>),
      findsOneWidget,
    );
    expect(find.byType(CupertinoSlidingSegmentedControl<int>), findsOneWidget);
    await tester.tap(find.text('Small room'));
    await tester.pumpAndSettle();
    expect(savedSettings(fakes)['space'], 'small');
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    expect(savedSettings(fakes)['sessionsPerDay'], 3);
  });

  testWidgets('sessions per day saves at once', (tester) async {
    final fakes = await _openParent(tester);
    expect(find.text("Today's moves"), findsOneWidget);
    expect(find.text('Sessions per day'), findsOneWidget);
    expect(
      find.text('After this many, the animals rest until tomorrow.'),
      findsOneWidget,
    );
    expect(savedSettings(fakes)['sessionsPerDay'], 2);
    await tester.tap(find.text('3'));
    await tester.pump();
    expect(savedSettings(fakes)['sessionsPerDay'], 3);
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(savedSettings(fakes)['sessionsPerDay'], 1);
    // The only finished session in _doc is dated yesterday, so
    // home still has Go.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('lowering sessions per day to the finished count rests home', (
    tester,
  ) async {
    final fakes = await pumpHopApp(
      tester,
      doc: const ProgressDoc(
        sessions: [
          Session(
            id: 's-1',
            localDate: '2026-12-02',
            moves: [SessionMove('frog', MoveResult.done)],
            finishedAt: '2026-12-02T08:00:00',
          ),
        ],
      ),
    );
    expect(find.text('Go'), findsOneWidget);
    unawaited(GoRouter.of(tester.element(find.text('Go'))).push('/parent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(savedSettings(fakes)['sessionsPerDay'], 1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Go'), findsNothing);
    expect(
      find.text('The animals are resting. Come back tomorrow.'),
      findsOneWidget,
    );
    unawaited(
      GoRouter.of(tester.element(find.text('Stickers'))).push('/parent'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Go'), findsOneWidget);
  });

  testWidgets('music switch saves at once', (tester) async {
    final handle = tester.ensureSemantics();
    final fakes = await _openParent(tester);
    expect(find.text('Sound'), findsOneWidget);
    expect(find.text('Music during moves'), findsOneWidget);
    expect(savedSettings(fakes)['musicOn'], true);
    final sw = find.byType(Switch);
    expect(tester.widget<Switch>(sw).value, isTrue);
    await tester.tap(sw);
    await tester.pump();
    expect(savedSettings(fakes)['musicOn'], false);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(sw).value, isFalse);
    expect(find.bySemanticsLabel('Music during moves'), findsOneWidget);
    await tester.tap(sw);
    await tester.pumpAndSettle();
    expect(savedSettings(fakes)['musicOn'], true);
    handle.dispose();
  });

  group('M3 R3: parent notices', () {
    const saveFailed = "Couldn't save. Please try again.";
    const deleteFailed = "Couldn't delete. Please try again.";

    Settings stored(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(ParentScreen)))
            .read(progressDocProvider)
            .requireValue
            .settings;

    Future<Fakes> openReadOnlyParent(WidgetTester tester) async {
      final fakes = await pumpHopApp(tester, unreadable: true);
      // The first-run note stays in memory when it cannot be saved.
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      unawaited(GoRouter.of(tester.element(find.text('Go'))).push('/parent'));
      await tester.pumpAndSettle();
      expect(find.byType(ParentScreen), findsOneWidget);
      return fakes;
    }

    testWidgets('a failed settings save shows the notice and keeps the value', (
      tester,
    ) async {
      final fakes = await _openParent(tester);
      expect(find.text(saveFailed), findsNothing);
      fakes.store.failWrites = true;
      await tester.tap(find.text('Small room'));
      await tester.pumpAndSettle();
      expect(find.text(saveFailed), findsOneWidget);
      expect(stored(tester).space, Space.big);
      expect(find.byType(ParentScreen), findsOneWidget);
    });

    testWidgets('a settings change refused in read-only mode shows it', (
      tester,
    ) async {
      await openReadOnlyParent(tester);
      await tester.tap(find.text('Small room'));
      await tester.pumpAndSettle();
      expect(find.text(saveFailed), findsOneWidget);
      expect(stored(tester).space, Space.big);
    });

    testWidgets('a good save shows no notice', (tester) async {
      await _openParent(tester);
      await tester.tap(find.text('Small room'));
      await tester.pumpAndSettle();
      expect(find.text(saveFailed), findsNothing);
      expect(stored(tester).space, Space.small);
    });

    testWidgets('the notice never follows the parent back to home', (
      tester,
    ) async {
      final fakes = await _openParent(tester);
      fakes.store.failWrites = true;
      await tester.tap(find.text('Small room'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(saveFailed), findsOneWidget);
      // Back to home while the notice is still showing.
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ParentScreen), findsNothing);
      expect(find.text('Go'), findsOneWidget);
      expect(find.text(saveFailed), findsNothing);
      await tester.pumpAndSettle(const Duration(seconds: 10));
    });

    testWidgets('a failed delete shows the notice and changes nothing', (
      tester,
    ) async {
      final fakes = await _openParent(tester);
      expect(find.text(deleteFailed), findsNothing);
      fakes.store.failWrites = true;
      await _tapDelete(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text(deleteFailed), findsOneWidget);
      expect(find.byType(ParentScreen), findsOneWidget);
      expect(find.text('Before you start'), findsNothing);
      expect(stored(tester).safetyNoteSeen, isTrue);
      final saved = jsonDecode(fakes.store.text!) as Map<String, dynamic>;
      expect(saved['stickers'], hasLength(2));
    });

    testWidgets('a delete refused in read-only mode shows the notice', (
      tester,
    ) async {
      await openReadOnlyParent(tester);
      await _tapDelete(tester);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text(deleteFailed), findsOneWidget);
      expect(find.byType(ParentScreen), findsOneWidget);
      expect(find.text('Before you start'), findsNothing);
      expect(stored(tester).safetyNoteSeen, isTrue);
    });

    testWidgets('the notice is announced by screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      final fakes = await _openParent(tester);
      fakes.store.failWrites = true;
      await tester.tap(find.text('Small room'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final node = tester.getSemantics(find.text(saveFailed));
      expect(node.label, saveFailed);
      expect(node.flagsCollection.isLiveRegion, isTrue);
      await tester.pumpAndSettle(const Duration(seconds: 10));
      handle.dispose();
    });
  });
}
