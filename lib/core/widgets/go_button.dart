import 'package:flutter/widgets.dart';

import '../theme/hop_theme.dart';
import '../theme/tokens.dart';

/// The big round Go button: 168 pt circle with a ringTrack halo.
class GoButton extends StatefulWidget {
  const GoButton({
    super.key,
    required this.onPressed,
    this.label = 'Go',
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final String label;
  final String? semanticLabel;

  @override
  State<GoButton> createState() => _GoButtonState();
}

class _GoButtonState extends State<GoButton> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      label: widget.semanticLabel ?? widget.label,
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
            width: HopSize.goButton + HopSize.goHalo * 2,
            height: HopSize.goButton + HopSize.goHalo * 2,
            decoration: BoxDecoration(
              color: t.ringTrack,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Container(
              width: HopSize.goButton,
              height: HopSize.goButton,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.accent,
                shape: BoxShape.circle,
                border: Border.all(color: t.accentEdge, width: HopSize.lip),
              ),
              child: Text(
                widget.label,
                style: context.type.largeTitle.copyWith(color: t.onAccent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
