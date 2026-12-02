import 'package:material_ui/material_ui.dart';

import '../theme/hop_theme.dart';
import '../theme/tokens.dart';

enum DotState { pending, done, skipped }

/// Five dots for the moves of a session. Done is filled with a tick,
/// skipped is hollow with a dash, the current one is larger. Colour is
/// never the only signal.
class ProgressDots extends StatelessWidget {
  const ProgressDots({super.key, required this.states, required this.current});

  final List<DotState> states;
  final int current;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: 'Move ${current + 1} of ${states.length}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: HopSpace.s,
        children: [
          for (var i = 0; i < states.length; i++)
            _dot(t, states[i], i == current),
        ],
      ),
    );
  }

  Widget _dot(HopTokens t, DotState state, bool isCurrent) {
    final size = isCurrent ? HopSize.dotCurrent : HopSize.dot;
    final done = state == DotState.done;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done
            ? t.success
            : isCurrent
            ? t.surface
            : t.surfaceSunk,
        border: Border.all(
          color: isCurrent ? t.accentEdge : (done ? t.success : t.accentEdge),
          width: isCurrent ? HopSize.lip : HopSize.lip / 2,
        ),
      ),
      child: switch (state) {
        DotState.done => Icon(Icons.check, size: size * 0.7, color: t.onAccent),
        DotState.skipped => Icon(
          Icons.remove,
          size: size * 0.7,
          color: t.accentEdge,
        ),
        DotState.pending => null,
      },
    );
  }
}
