import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../clock/ticker.dart';
import '../providers.dart';
import '../theme/hop_theme.dart';
import '../theme/tokens.dart';

enum AnimalMode { normal, still, sleep, silhouette }

/// Full-body animal art on a sun disc. Frames _1 and _2 swap every 450 ms
/// unless the OS asks for reduced motion.
class AnimalView extends ConsumerStatefulWidget {
  const AnimalView({
    super.key,
    required this.animalId,
    required this.size,
    this.mode = AnimalMode.normal,
  });

  final String animalId;
  final double size;
  final AnimalMode mode;

  @override
  ConsumerState<AnimalView> createState() => _AnimalViewState();
}

class _AnimalViewState extends ConsumerState<AnimalView> {
  TickerHandle? _handle;
  bool _second = false;

  int _zStep = 0;

  bool get _animates =>
      widget.mode == AnimalMode.normal || widget.mode == AnimalMode.sleep;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  @override
  void didUpdateWidget(AnimalView old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode) _restart();
  }

  void _restart() {
    _handle?.cancel();
    _handle = null;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!_animates || reduce) {
      _second = false;
      _zStep = 0;
      return;
    }
    if (widget.mode == AnimalMode.sleep) {
      _handle = ref
          .read(tickerProvider)
          .start(
            HopMotion.sleepZStep,
            () => setState(() => _zStep = (_zStep + 1) % HopMotion.sleepZSteps),
          );
      return;
    }
    _handle = ref
        .read(tickerProvider)
        .start(HopMotion.animalFrame, () => setState(() => _second = !_second));
  }

  @override
  void dispose() {
    _handle?.cancel();
    super.dispose();
  }

  String get _asset {
    final id = widget.animalId;
    return switch (widget.mode) {
      AnimalMode.sleep => 'assets/animals/${id}_sleep.svg',
      AnimalMode.silhouette || AnimalMode.still => 'assets/animals/${id}_1.svg',
      AnimalMode.normal =>
        _second ? 'assets/animals/${id}_2.svg' : 'assets/animals/${id}_1.svg',
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final silhouette = widget.mode == AnimalMode.silhouette;
    return SizedBox.square(
      dimension: widget.size,
      child: DecoratedBox(
        decoration: BoxDecoration(color: t.surfaceSunk, shape: BoxShape.circle),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: EdgeInsets.all(widget.size * 0.08),
              child: SvgPicture.asset(
                _asset,
                excludeFromSemantics: true,
                colorFilter: silhouette
                    ? ColorFilter.mode(t.silhouette, BlendMode.srcIn)
                    : null,
              ),
            ),
            if (widget.mode == AnimalMode.sleep)
              AnimatedPositioned(
                duration: _zStep == 0 ? Duration.zero : HopMotion.sleepZStep,
                left: widget.size * 0.72,
                top: widget.size * (0.3 - _zStep * HopMotion.sleepZRise),
                child: AnimatedOpacity(
                  duration: _zStep == 0 ? Duration.zero : HopMotion.sleepZStep,
                  opacity: 1 - _zStep / HopMotion.sleepZSteps,
                  child: Text(
                    'z',
                    style: context.type.headline.copyWith(
                      fontSize: widget.size * HopMotion.sleepZSize,
                      color: t.textSecondary,
                    ),
                  ),
                ),
              ),
            if (silhouette)
              Text(
                '?',
                style: context.type.largeTitle.copyWith(
                  fontSize: widget.size * 0.4,
                  color: t.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
