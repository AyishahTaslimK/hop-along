import 'package:material_ui/material_ui.dart';

import '../../../core/router/sheets.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';

/// The Grown-ups screen: a grouped list. Each setting saves at once.
class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key});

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
  const _Row({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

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
          child: Text(label, style: context.type.body),
        ),
      ),
    );
  }
}
