import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../progress/data/progress_providers.dart';

/// The safety note as a modal sheet. [locked] is the first-run form: it
/// cannot be swiped, tapped or backed away, only closed with OK, which
/// saves `safetyNoteSeen`. Opened from Grown-ups it closes every way.
Future<void> showSafetyNoteSheet(
  BuildContext context, {
  required bool locked,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  isDismissible: !locked,
  enableDrag: !locked,
  backgroundColor: context.tokens.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(HopRadius.sheet)),
  ),
  builder: (context) => SafetyNoteSheet(locked: locked),
);

class SafetyNoteSheet extends ConsumerStatefulWidget {
  const SafetyNoteSheet({super.key, required this.locked});

  final bool locked;

  @override
  ConsumerState<SafetyNoteSheet> createState() => _SafetyNoteSheetState();
}

class _SafetyNoteSheetState extends ConsumerState<SafetyNoteSheet> {
  /// Set on the first OK tap: a second tap does nothing.
  bool _closing = false;

  Future<void> _ok() async {
    if (_closing) return;
    _closing = true;
    final navigator = Navigator.of(context);
    if (widget.locked) {
      try {
        await ref
            .read(progressRepositoryProvider)
            .updateSettings((s) => s.copyWith(safetyNoteSeen: true));
      } on Object catch (e) {
        // The note is seen for this run; the child never sees a save error.
        debugPrint('saving safetyNoteSeen failed: $e');
      }
    }
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return PopScope(
      canPop: !widget.locked,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: 'Before you start',
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height,
          ),
          child: Padding(
            padding: const EdgeInsets.all(HopSpace.screenMargin),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Before you start', style: context.type.title),
                        const SizedBox(height: HopSpace.xl),
                        const _Line(Icons.crop_free, 'Clear a space.'),
                        const _Line(Icons.smartphone, 'Prop the phone up.'),
                        const _Line(Icons.escalator_warning, 'Stay nearby.'),
                        const SizedBox(height: HopSpace.s),
                        Text(
                          'Every move is safe on a hard floor with bare feet '
                          'or socks with grip.',
                          style: context.type.caption,
                        ),
                        const SizedBox(height: HopSpace.l),
                      ],
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'OK',
                  excludeSemantics: true,
                  onTap: _ok,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _ok,
                    child: Container(
                      height: HopSize.safetyOkHeight,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.accent,
                        borderRadius: BorderRadius.circular(HopRadius.full),
                        border: Border.all(
                          color: t.accentEdge,
                          width: HopSize.lip,
                        ),
                      ),
                      child: Text(
                        'OK',
                        style: context.type.headline.copyWith(
                          color: t.onAccent,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: HopSpace.l),
      child: Row(
        children: [
          Icon(icon, size: HopSize.noteIcon, color: context.tokens.accentText),
          const SizedBox(width: HopSpace.l),
          Expanded(child: Text(text, style: context.type.headline)),
        ],
      ),
    );
  }
}
