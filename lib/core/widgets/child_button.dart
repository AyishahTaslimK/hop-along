import 'package:flutter/widgets.dart';

import '../theme/hop_theme.dart';
import '../theme/tokens.dart';

/// Pill button for children: at least 72 pt tall, with a 3 pt lip that
/// sinks when pressed. [secondary] is surface fill with an accentEdge border.
class ChildButton extends StatefulWidget {
  const ChildButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.secondary = false,
    this.badge,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool secondary;

  /// Small count shown after the label, for example the sticker count.
  final String? badge;

  @override
  State<ChildButton> createState() => _ChildButtonState();
}

class _ChildButtonState extends State<ChildButton> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fill = widget.secondary ? t.surface : t.accent;
    final labelColor = widget.secondary ? t.text : t.onAccent;
    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      label: widget.badge == null
          ? widget.label
          : '${widget.label}, ${widget.badge}',
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          // Reduce Motion: no press scale (M4 R7).
          scale: _down && !MediaQuery.disableAnimationsOf(context)
              ? HopMotion.pressScale
              : 1,
          duration: _down ? HopMotion.pressDown : HopMotion.pressUp,
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: HopSize.childMinHeight,
              minWidth: HopSize.childMinHeight,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: HopSpace.xxl,
              vertical: HopSpace.m,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(HopRadius.full),
              border: Border.all(color: t.accentEdge, width: HopSize.lip),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: context.type.headline.copyWith(color: labelColor),
                  ),
                ),
                if (widget.badge != null) ...[
                  const SizedBox(width: HopSpace.s),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HopSpace.s,
                      vertical: HopSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: t.accent,
                      borderRadius: BorderRadius.circular(HopRadius.full),
                    ),
                    child: Text(
                      widget.badge!,
                      style: context.type.callout.copyWith(color: t.onAccent),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
