import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSlidingSegmentedControl;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';

/// A settings choice that saves at once: a sliding segmented control on iOS,
/// segmented buttons with a check on Android. The group name is the screen
/// reader label.
class SegmentChoice<T extends Object> extends StatelessWidget {
  const SegmentChoice({
    super.key,
    this.group,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  /// Screen reader label; null when a header just above already says it.
  final String? group;

  /// Value to label, in display order.
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ios = Theme.of(context).platform == TargetPlatform.iOS;
    final Widget control = ios
        ? CupertinoSlidingSegmentedControl<T>(
            groupValue: value,
            backgroundColor: t.surfaceSunk,
            thumbColor: t.surface,
            onValueChanged: (v) {
              if (v != null) onChanged(v);
            },
            children: {
              for (final e in options.entries)
                e.key: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: HopSize.rowMin),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HopSpace.s,
                      ),
                      child: Text(e.value, style: context.type.body),
                    ),
                  ),
                ),
            },
          )
        : SegmentedButton<T>(
            showSelectedIcon: true,
            segments: [
              for (final e in options.entries)
                ButtonSegment<T>(
                  value: e.key,
                  label: Text(e.value, style: context.type.body),
                ),
            ],
            selected: {value},
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(HopSize.rowMin, HopSize.rowMin),
              ),
            ),
            onSelectionChanged: (s) => onChanged(s.first),
          );
    return Semantics(
      container: true,
      label: group,
      child: SizedBox(width: double.infinity, child: control),
    );
  }
}

/// A row with a label and an adaptive switch; one control for screen readers.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: HopSize.rowMin),
        padding: const EdgeInsets.symmetric(
          horizontal: HopSpace.l,
          vertical: HopSpace.s,
        ),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(HopRadius.control),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label, style: context.type.body)),
            Switch.adaptive(
              value: value,
              activeTrackColor: t.accent,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
