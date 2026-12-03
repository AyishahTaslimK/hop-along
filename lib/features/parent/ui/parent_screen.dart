import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/sheets.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../progress/data/progress_providers.dart';
import '../../progress/domain/progress_doc.dart';
import 'settings_controls.dart';

const _saveFailed = "Couldn't save. Please try again.";
const _deleteFailed = "Couldn't delete. Please try again.";

/// The Grown-ups screen: a grouped list. Each setting saves at once.
class ParentScreen extends ConsumerStatefulWidget {
  const ParentScreen({super.key});

  @override
  ConsumerState<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends ConsumerState<ParentScreen> {
  /// True from the Delete row tap until the alert and the delete are over:
  /// a second tap does nothing.
  bool _deleting = false;

  /// This screen's own messenger: a notice closes with the screen and never
  /// follows the parent back to a child screen.
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  /// A short notice at the bottom of this screen. SnackBar is a live
  /// region, so screen readers announce it.
  void _notice(String words) {
    final messenger = _messenger.currentState;
    if (!mounted || messenger == null) return;
    final t = context.tokens;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: t.text,
          content: Text(
            words,
            style: context.type.body.copyWith(color: t.background),
          ),
        ),
      );
  }

  Future<void> _deleteAll() async {
    if (_deleting) return;
    _deleting = true;
    try {
      final confirmed = await showAdaptiveDialog<bool>(
        context: context,
        builder: (context) => const _DeleteAlert(),
      );
      if (!(confirmed ?? false) || !mounted) return;
      final deleted = await ref.read(progressRepositoryProvider).deleteAll();
      if (!mounted) return;
      if (deleted) {
        context.go('/');
      } else {
        // Refused (read-only): nothing changed, stay here.
        _notice(_deleteFailed);
      }
    } on Object catch (e) {
      debugPrint('delete all progress failed: $e');
      _notice(_deleteFailed);
    } finally {
      _deleting = false;
    }
  }

  /// Saves a settings change at once, behind any delete in progress.
  Future<void> _save(Settings Function(Settings) change) async {
    try {
      final saved = await ref
          .read(progressRepositoryProvider)
          .updateSettings(change, strict: true);
      if (!saved) _notice(_saveFailed);
    } on Object catch (e) {
      debugPrint('saving a setting failed: $e');
      _notice(_saveFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(progressDocProvider).value?.settings ?? const Settings();
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Grown-ups', style: context.type.headline),
          backgroundColor: context.tokens.background,
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(HopSpace.screenMargin),
            children: [
              const _Group('Space'),
              SegmentChoice<Space>(
                options: const {
                  Space.small: 'Small room',
                  Space.big: 'Big room or outdoors',
                },
                value: settings.space,
                onChanged: (v) => unawaited(_save((s) => s.copyWith(space: v))),
              ),
              const _Helper('Small room leaves out running and big jumps.'),
              const _Group("Today's moves"),
              const _Label('Sessions per day'),
              SegmentChoice<int>(
                group: 'Sessions per day',
                options: const {1: '1', 2: '2', 3: '3'},
                value: settings.sessionsPerDay,
                onChanged: (v) =>
                    unawaited(_save((s) => s.copyWith(sessionsPerDay: v))),
              ),
              const _Helper(
                'After this many, the animals rest until tomorrow.',
              ),
              const _Group('Sound'),
              SwitchRow(
                label: 'Music during moves',
                value: settings.musicOn,
                onChanged: (v) =>
                    unawaited(_save((s) => s.copyWith(musicOn: v))),
              ),
              const _Group('Safety'),
              _Row(
                label: 'Read the safety note',
                onTap: () => openSafetyNote(context, locked: false),
              ),
              const _Group('Progress'),
              _Row(
                label: 'Delete all progress',
                destructive: true,
                onTap: _deleteAll,
              ),
              const SizedBox(height: HopSpace.xl),
              Text(
                'No data leaves this phone. No accounts, no ads.',
                style: context.type.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: HopSpace.xl, bottom: HopSpace.s),
      child: Semantics(
        header: true,
        child: Text(title, style: context.type.caption),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: HopSize.rowMin),
          padding: const EdgeInsets.symmetric(
            horizontal: HopSpace.l,
            vertical: HopSpace.m,
          ),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(HopRadius.control),
          ),
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: context.type.body.copyWith(
              color: destructive ? t.destructive : t.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// "Delete all progress?" Cancel is the default action, Delete destructive.
class _DeleteAlert extends StatelessWidget {
  const _DeleteAlert();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final cancel = Text('Cancel', style: context.type.headline);
    final delete = Text(
      'Delete',
      style: context.type.headline.copyWith(color: t.destructive),
    );
    return AlertDialog.adaptive(
      title: Text('Delete all progress?', style: context.type.title),
      content: Text(
        'All stickers will be removed. This cannot be undone.',
        style: context.type.body,
      ),
      actions: ios
          ? [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () => Navigator.of(context).pop(false),
                child: cancel,
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.of(context).pop(true),
                child: delete,
              ),
            ]
          : [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: cancel,
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: delete,
              ),
            ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: HopSpace.s),
    child: ExcludeSemantics(child: Text(text, style: context.type.body)),
  );
}

class _Helper extends StatelessWidget {
  const _Helper(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: HopSpace.s),
    child: Text(
      text,
      style: context.type.caption.copyWith(color: context.tokens.textSecondary),
    ),
  );
}
