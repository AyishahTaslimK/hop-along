import 'dart:async';

import 'package:date_logic/date_logic.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import '../../../core/router/route_watch.dart';
import '../../../core/router/sheets.dart';
import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/animal_view.dart';
import '../../../core/widgets/child_button.dart';
import '../../../core/widgets/go_button.dart';
import '../../moves/domain/moves.dart';
import '../../moves/domain/session_planner.dart';
import '../../progress/data/progress_providers.dart';
import '../../session/session_controller.dart';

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

const _restingLine = 'The animals are resting. Come back tomorrow.';
const _doneLine = "You did all of today's moves.";

String _restingLabel(bool many) =>
    many ? '$_restingLine $_doneLine' : _restingLine;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with RouteAware {
  static const _largeText = 1.5;

  /// True from the Go tap until the move card is gone again (Stop, back, or
  /// the session ends): ignores a second tap, also during the push.
  bool _starting = false;

  /// True while the first-run safety note is open.
  bool _noteOpen = false;

  late final AppLifecycleListener _lifecycle;

  /// Shows the locked safety note once the doc says it was not seen and this
  /// screen is the one on top. No retries: if another route is on top (for
  /// example Grown-ups, after delete all progress), [didPopNext] checks
  /// again when this screen is back on top.
  void _checkNote() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _noteOpen) return;
      final doc = ref.read(progressDocProvider).value;
      if (doc == null || doc.settings.safetyNoteSeen) return;
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      _noteOpen = true;
      try {
        await openSafetyNote(context, locked: true);
      } finally {
        _noteOpen = false;
      }
      if (mounted) _checkNote();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) routeWatch.subscribe(this, route);
  }

  @override
  void didPopNext() {
    ref.invalidate(todayProvider);
    _checkNote();
  }

  @override
  void dispose() {
    routeWatch.unsubscribe(this);
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  bool _gateOpen = false;

  /// False while the doc loads or the first-run note is still due: Go,
  /// Stickers and Grown-ups then do nothing, so no other screen can be
  /// on top when the note is due.
  bool get _ready =>
      ref.read(progressDocProvider).value?.settings.safetyNoteSeen ?? false;

  /// The Grown-ups button: the gate sheet, then the parent screen. A second
  /// tap while the sheet is open does nothing.
  Future<void> _openGate() async {
    if (_gateOpen || !_ready) return;
    _gateOpen = true;
    try {
      final solved = await openParentGate(context);
      if (solved && mounted) await context.push<void>('/parent');
    } finally {
      _gateOpen = false;
    }
  }

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(todayProvider),
    );
    _armMidnight();
    _checkNote();
  }

  Timer? _midnight;

  /// One-shot timer to the next local midnight from the injected clock: the
  /// day is read again while home stays open overnight (R2), then re-armed.
  void _armMidnight() {
    _midnight?.cancel();
    final now = ref.read(clockProvider).now();
    final next = addDays(dateOnly(now), 1);
    _midnight = Timer(next.difference(now), () {
      if (!mounted) return;
      ref.invalidate(todayProvider);
      _armMidnight();
    });
  }

  Future<void> _go(List<String> plan) async {
    if (_starting || !_ready) return;
    _starting = true;
    try {
      await ref.read(sessionControllerProvider.notifier).start(plan);
      // Not awaited: the push future never completes when Stop leaves with
      // context.go('/'), which would keep Go dead (R19). The guard clears
      // when the session state goes null (see build) or the push returns.
      if (mounted) {
        unawaited(context.push<void>('/move').then((_) => _starting = false));
      } else {
        _starting = false;
      }
    } on Object {
      _starting = false;
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(progressDocProvider, (_, next) {
      if (!(next.value?.settings.safetyNoteSeen ?? true)) _checkNote();
    });
    ref.listen(sessionControllerProvider, (_, next) {
      if (next == null) _starting = false;
    });
    final plan = ref.watch(todaysPlanProvider);
    final doc = ref.watch(progressDocProvider).value;
    final ready = doc?.settings.safetyNoteSeen ?? false;
    final resting = ref.watch(restingProvider);
    final many = (doc?.settings.sessionsPerDay ?? 1) > 1;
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
                        TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size(
                              HopSize.grownUpsTarget,
                              HopSize.grownUpsTarget,
                            ),
                          ),
                          onPressed: ready ? _openGate : null,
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
                          label: resting
                              ? _restingLabel(many)
                              : "Today's animals: ${names.join(', ')}",
                          excludeSemantics: true,
                          child: _Parade(
                            ids: shown.toList(),
                            mode: resting
                                ? AnimalMode.sleep
                                : AnimalMode.normal,
                          ),
                        ),
                      ),
                    ),
                    if (resting)
                      const ExcludeSemantics(child: _RestingMessage())
                    else
                      GoButton(
                        semanticLabel: "Go, start today's moves",
                        onPressed: plan == null || !ready
                            ? null
                            : () => _go(plan),
                      ),
                    const SizedBox(height: HopSpace.xl),
                    ChildButton(
                      label: 'Stickers',
                      secondary: true,
                      badge: '${doc?.stickers.length ?? 0}',
                      onPressed: ready
                          ? () => context.push<void>('/stickers')
                          : null,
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
  const _Parade({required this.ids, this.mode = AnimalMode.normal});

  final List<String> ids;
  final AnimalMode mode;

  @override
  Widget build(BuildContext context) {
    if (ids.isEmpty) return const SizedBox.shrink();
    final gaps = HopSpace.s * (ids.length - 1);
    final width = MediaQuery.sizeOf(context).width - HopSpace.screenMargin * 2;
    final size = (width - gaps) / ids.length;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: HopSpace.s,
      children: [
        for (final id in ids) AnimalView(animalId: id, size: size, mode: mode),
      ],
    );
  }
}

/// Shown in place of Go when the daily limit is reached.
class _RestingMessage extends ConsumerWidget {
  const _RestingMessage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final many =
        (ref.watch(progressDocProvider).value?.settings.sessionsPerDay ?? 1) >
        1;
    return Column(
      children: [
        Text(
          _restingLine,
          style: context.type.headline,
          textAlign: TextAlign.center,
        ),
        if (many) ...[
          const SizedBox(height: HopSpace.s),
          Text(
            _doneLine,
            style: context.type.body.copyWith(
              color: context.tokens.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
