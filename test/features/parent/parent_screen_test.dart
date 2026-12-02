import 'dart:async';
import 'dart:convert';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDialogAction, CupertinoAlertDialog;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hop_along/features/parent/ui/parent_screen.dart';
import 'package:hop_along/features/progress/domain/progress_doc.dart';
import 'package:material_ui/material_ui.dart' show TextButton, Theme;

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
    expect(find.byType(TextButton), findsNWidgets(2));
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
}
