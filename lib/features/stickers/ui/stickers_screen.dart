import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/animal_view.dart';
import '../../moves/domain/moves.dart';
import '../../progress/data/progress_providers.dart';

const _empty = "No stickers yet. Do today's moves to get one.";
const _full = 'All 30 animals. Well done.';

/// The sticker book: 30 cells, earned ones in colour, the rest as "?" shapes.
class StickersScreen extends ConsumerWidget {
  const StickersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = ref.watch(progressDocProvider).value;
    final owned = {for (final s in doc?.stickers ?? const []) s.animalId};
    final big = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final count = '${owned.length} of ${kMoves.length}';
    final columns = big ? 2 : 3;
    final width = MediaQuery.sizeOf(context).width - HopSpace.screenMargin * 2;
    final cell = (width - HopSpace.m * (columns - 1)) / columns;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: HopSpace.s),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    iconSize: HopSize.stopButton / 2,
                    constraints: const BoxConstraints(
                      minWidth: HopSize.stopButton,
                      minHeight: HopSize.stopButton,
                    ),
                    onPressed: () =>
                        context.canPop() ? context.pop() : context.go('/'),
                    icon: Icon(Icons.adaptive.arrow_back),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Sticker book', style: context.type.title),
                        if (big) Text(count, style: context.type.headline),
                      ],
                    ),
                  ),
                  if (!big) Text(count, style: context.type.headline),
                  const SizedBox(width: HopSpace.m),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(HopSpace.screenMargin),
                child: Column(
                  children: [
                    if (doc != null && owned.isEmpty)
                      const _Note(text: _empty)
                    else if (owned.length >= kMoves.length)
                      const _Note(text: _full),
                    Wrap(
                      spacing: HopSpace.m,
                      runSpacing: HopSpace.m,
                      children: [
                        for (final m in kMoves)
                          SizedBox(
                            width: cell,
                            child: _StickerCell(
                              animalId: m.id,
                              name: m.animal,
                              earned: owned.contains(m.id),
                              size: cell * 0.8,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: HopSpace.l),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.type.headline,
    ),
  );
}

class _StickerCell extends ConsumerStatefulWidget {
  const _StickerCell({
    required this.animalId,
    required this.name,
    required this.earned,
    required this.size,
  });

  final String animalId;
  final String name;
  final bool earned;
  final double size;

  @override
  ConsumerState<_StickerCell> createState() => _StickerCellState();
}

class _StickerCellState extends ConsumerState<_StickerCell> {
  static const _loopOnce = Duration(milliseconds: 900);

  Timer? _playing;
  int _wiggles = 0;

  @override
  void dispose() {
    _playing?.cancel();
    super.dispose();
  }

  void _tap() {
    if (widget.earned) {
      _playing?.cancel();
      setState(() {
        _playing = Timer(_loopOnce, () => setState(() => _playing = null));
      });
      ref.read(speechProvider).speak(widget.name);
    } else {
      setState(() => _wiggles++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final mode = !widget.earned
        ? AnimalMode.silhouette
        : _playing != null
        ? AnimalMode.normal
        : AnimalMode.still;
    Widget art = AnimalView(
      animalId: widget.animalId,
      size: widget.size,
      mode: mode,
    );
    if (!widget.earned && _wiggles > 0 && !reduce) {
      art = TweenAnimationBuilder<double>(
        key: ValueKey(_wiggles),
        tween: Tween(begin: 0, end: 1),
        duration: HopMotion.pressUp * 2,
        builder: (context, v, child) => Transform.rotate(
          angle: math.sin(v * math.pi * 4) * 0.08,
          child: child,
        ),
        child: art,
      );
    }
    return Semantics(
      button: true,
      label: widget.earned ? '${widget.name} sticker' : 'Not earned yet',
      excludeSemantics: true,
      onTap: _tap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: HopSize.stickerCellMin),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(HopRadius.card),
              border: Border.all(color: t.ringTrack, width: HopSize.hairline),
            ),
            child: Padding(
              padding: const EdgeInsets.all(HopSpace.s),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  art,
                  const SizedBox(height: HopSpace.xs),
                  if (widget.earned)
                    Text(
                      widget.name,
                      textAlign: TextAlign.center,
                      style: context.type.caption.copyWith(color: t.text),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
