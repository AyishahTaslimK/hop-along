import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/hop_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/animal_view.dart';
import '../../moves/domain/moves.dart';
import 'session_controller.dart';

class MoveCardScreen extends ConsumerWidget {
  const MoveCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    if (session == null) return const Scaffold();
    final move = moveById(session.moveId);
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(HopSpace.screenMargin),
          child: Column(
            children: [
              AnimalView(animalId: move.id, size: width * 0.58),
              const SizedBox(height: HopSpace.l),
              Text(
                move.prompt,
                textAlign: TextAlign.center,
                style: context.type.title,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
