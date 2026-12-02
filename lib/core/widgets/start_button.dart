import 'package:material_ui/material_ui.dart';

import '../theme/hop_theme.dart';
import '../theme/tokens.dart';

/// The round Start button that sits inside the countdown ring (96 pt).
class StartButton extends StatelessWidget {
  const StartButton({super.key, required this.onPressed, this.label = 'Start'});

  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      onTap: onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          width: HopSize.startButton,
          height: HopSize.startButton,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.accent,
            shape: BoxShape.circle,
            border: Border.all(color: t.accentEdge, width: HopSize.lip),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(HopSpace.s),
              child: Text(
                label,
                style: context.type.headline.copyWith(color: t.onAccent),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
