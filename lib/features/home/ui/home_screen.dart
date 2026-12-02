import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/animal_view.dart';
import '../../../core/widgets/child_button.dart';
import '../../../core/widgets/go_button.dart';
import '../../moves/domain/moves.dart';
import '../../moves/domain/session_planner.dart';
import '../../progress/data/progress_providers.dart';
import '../../session/ui/session_controller.dart';

/// Today's five moves, planned from the settings and the last session.
/// Null until the progress doc has loaded.
final todaysPlanProvider = Provider<List<String>?>((ref) {
  final doc = ref.watch(progressDocProvider).value;
  if (doc == null) return null;
  final last = doc.sessions.isEmpty
      ? const <String>[]
      : [for (final m in doc.sessions.last.moves) m.moveId];
  return SessionPlanner.plan(doc.settings, last, ref.read(randomProvider));
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const _largeText = 1.5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(todaysPlanProvider);
    final doc = ref.watch(progressDocProvider).value;
    final big = MediaQuery.textScalerOf(context).scale(1) >= _largeText;
    final shown = plan == null ? const <String>[] : plan.take(big ? 3 : 5);
    final names = [
      for (final id in plan ?? const <String>[])
        moveById(id).animal.toLowerCase(),
    ];
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(HopSpace.screenMargin),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (kDebugMode)
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: () => context.push('/gallery'),
                                child: Text(
                                  'Design gallery',
                                  style: context.type.callout.copyWith(
                                    color: context.tokens.accentText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        // Opens the gate sheet in S-009.
                        TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              HopSize.grownUpsTarget,
                              HopSize.grownUpsTarget,
                            ),
                          ),
                          onPressed: () {},
                          child: Text(
                            'Grown-ups',
                            style: context.type.callout.copyWith(
                              color: context.tokens.accentText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text('Hop Along', style: context.type.largeTitle),
                    Expanded(
                      child: Center(
                        child: Semantics(
                          label: "Today's animals: ${names.join(', ')}",
                          excludeSemantics: true,
                          child: _Parade(ids: shown.toList()),
                        ),
                      ),
                    ),
                    GoButton(
                      semanticLabel: "Go, start today's moves",
                      onPressed: plan == null
                          ? null
                          : () async {
                              await ref
                                  .read(sessionControllerProvider.notifier)
                                  .start(plan);
                              if (context.mounted) context.push('/move');
                            },
                    ),
                    const SizedBox(height: HopSpace.xl),
                    ChildButton(
                      label: 'Stickers',
                      secondary: true,
                      badge: '${doc?.stickers.length ?? 0}',
                      onPressed: () => context.push('/stickers'),
                    ),
                    const SizedBox(height: HopSpace.l),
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

class _Parade extends StatelessWidget {
  const _Parade({required this.ids});

  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    if (ids.isEmpty) return const SizedBox.shrink();
    final gaps = HopSpace.s * (ids.length - 1);
    final width = MediaQuery.sizeOf(context).width - HopSpace.screenMargin * 2;
    final size = (width - gaps) / ids.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: HopSpace.s,
      children: [for (final id in ids) AnimalView(animalId: id, size: size)],
    );
  }
}
