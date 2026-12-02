import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/animal_view.dart';
import '../../../core/widgets/child_button.dart';
import '../../../core/widgets/sun_rays.dart';
import '../../moves/domain/moves.dart';
import '../../progress/data/progress_repository.dart';
import '../session_controller.dart';

const _tooFew = 'Good try. Try again later for a sticker.';
const _bookComplete = 'Sticker book complete. You have all 30 animals.';
const _bookFull = 'Your sticker book is full.';

/// The end of today's moves: a new sticker, a good try, or a full book.
class AllDoneScreen extends ConsumerStatefulWidget {
  const AllDoneScreen({super.key});

  @override
  ConsumerState<AllDoneScreen> createState() => _AllDoneScreenState();
}

class _AllDoneScreenState extends ConsumerState<AllDoneScreen> {
  @override
  void initState() {
    super.initState();
    final outcome = ref.read(sessionControllerProvider)?.outcome;
    if (outcome == null) return;
    final speech = ref.read(speechProvider);
    final sound = ref.read(soundPlayerProvider);
    if (outcome.sticker != null) sound.playCheer();
    speech.speak(_spoken(outcome));
  }

  static String _spoken(FinishOutcome o) {
    if (o.bookWasComplete) return _bookComplete;
    if (o.sticker == null) return _tooFew;
    final name = moveById(o.sticker!).animal.toLowerCase();
    return 'You got the $name sticker${o.bookNowComplete ? '. $_bookFull' : ''}';
  }

  void _home() => context.go('/');

  @override
  Widget build(BuildContext context) {
    final outcome = ref.watch(sessionControllerProvider)?.outcome;
    if (outcome == null) return const Scaffold();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(HopSpace.screenMargin),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Text('Well done', style: context.type.largeTitle),
                        const SizedBox(height: HopSpace.xl),
                        _Picture(outcome: outcome),
                        const SizedBox(height: HopSpace.xl),
                        ..._words(context, outcome),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: HopSpace.l),
                SizedBox(
                  width: double.infinity,
                  child: ChildButton(label: 'Bye', onPressed: _home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _words(BuildContext context, FinishOutcome o) {
    Widget line(String text, TextStyle style) =>
        Text(text, textAlign: TextAlign.center, style: style);
    if (o.bookWasComplete) {
      return [line(_bookComplete, context.type.title)];
    }
    if (o.sticker == null) {
      return [line(_tooFew, context.type.title)];
    }
    final name = moveById(o.sticker!).animal;
    return [
      line('You got the $name sticker', context.type.title),
      if (o.bookNowComplete) ...[
        const SizedBox(height: HopSpace.s),
        line(_bookFull, context.type.headline),
      ],
    ];
  }
}

class _Picture extends StatelessWidget {
  const _Picture({required this.outcome});

  final FinishOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width - HopSpace.screenMargin * 2;
    if (outcome.bookWasComplete) return _Burst(width: width);
    final sticker = outcome.sticker;
    if (sticker == null) return _Wave(ids: outcome.animalIds, width: width);
    final name = moveById(sticker).animal;
    return Semantics(
      label: '$name sticker',
      image: true,
      excludeSemantics: true,
      child: _PopIn(
        child: SunRays(
          size: width * 0.8,
          child: AnimalView(animalId: sticker, size: width * 0.5),
        ),
      ),
    );
  }
}

/// Spins and scales in; under reduce motion it only fades.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduce ? HopMotion.reducedFade : HopMotion.stickerPop,
      curve: reduce ? Curves.linear : Curves.easeOutBack,
      builder: (context, v, child) => reduce
          ? Opacity(opacity: v, child: child)
          : Transform.rotate(
              angle: (1 - v) * math.pi,
              child: Transform.scale(scale: v, child: child),
            ),
      child: child,
    );
  }
}

/// Too few moves: today's five animals wave, no sticker.
class _Wave extends StatelessWidget {
  const _Wave({required this.ids, required this.width});

  final List<String> ids;
  final double width;

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final shown = ids.take(big ? 3 : 5).toList();
    final gaps = HopSpace.s * (shown.length - 1);
    final size = (width - gaps) / shown.length;
    return Semantics(
      label: "Today's animals wave",
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: HopSpace.s,
        children: [
          for (final id in shown) AnimalView(animalId: id, size: size),
        ],
      ),
    );
  }
}

/// Book complete: all 30 tiny stickers in a circle.
class _Burst extends StatelessWidget {
  const _Burst({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final cell = width * 0.16;
    final radius = (width - cell) / 2;
    return Semantics(
      label: 'All 30 animal stickers',
      excludeSemantics: true,
      child: _PopIn(
        child: SizedBox.square(
          dimension: width,
          child: Stack(
            children: [
              for (var i = 0; i < kMoves.length; i++)
                Positioned(
                  left:
                      width / 2 -
                      cell / 2 +
                      radius * math.cos(2 * math.pi * i / kMoves.length),
                  top:
                      width / 2 -
                      cell / 2 +
                      radius * math.sin(2 * math.pi * i / kMoves.length),
                  child: AnimalView(
                    animalId: kMoves[i].id,
                    size: cell,
                    mode: AnimalMode.still,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
