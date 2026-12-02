import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/sheets.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../progress/data/progress_providers.dart';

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
      // Refused (read-only) or failed to save: nothing changed, stay here.
      if (deleted && mounted) context.go('/');
    } on Object catch (e) {
      debugPrint('delete all progress failed: $e');
    } finally {
      _deleting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Grown-ups', style: context.type.headline),
        backgroundColor: context.tokens.background,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(HopSpace.screenMargin),
          children: [
            const _Group('Space'),
            const _Group("Today's moves"),
            const _Group('Sound'),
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
              color: destructive ? Theme.of(context).colorScheme.error : t.text,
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
