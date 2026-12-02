import 'package:material_ui/material_ui.dart';

import '../theme/hop_theme.dart';
import '../theme/tokens.dart';
import 'animal_ids.dart';
import 'animal_view.dart';
import 'child_button.dart';
import 'countdown_ring.dart';
import 'go_button.dart';

/// Debug-only: every colour role, the type ramp, child controls and all
/// 30 animals. Not routed in release builds.
class DesignGalleryScreen extends StatelessWidget {
  const DesignGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final ramp = context.type;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: t.background,
        title: Text('Design gallery', style: ramp.headline),
      ),
      body: ListView(
        padding: const EdgeInsets.all(HopSpace.screenMargin),
        children: [
          const _Heading('Colours'),
          Wrap(
            spacing: HopSpace.s,
            runSpacing: HopSpace.s,
            children: [
              for (final e in t.roles.entries) _Swatch(e.key, e.value),
            ],
          ),
          const _Heading('Type'),
          Text('display 96', style: ramp.display),
          Text('largeTitle 40', style: ramp.largeTitle),
          Text('title 28', style: ramp.title),
          Text('headline 22', style: ramp.headline),
          Text('body 18', style: ramp.body),
          Text('callout 16', style: ramp.callout),
          Text('caption 14', style: ramp.caption),
          const _Heading('Child controls'),
          Center(child: GoButton(onPressed: () {})),
          const SizedBox(height: HopSpace.l),
          Center(
            child: ChildButton(label: 'Start', onPressed: () {}),
          ),
          const SizedBox(height: HopSpace.m),
          Center(
            child: ChildButton(
              label: 'Skip',
              secondary: true,
              onPressed: () {},
            ),
          ),
          const SizedBox(height: HopSpace.l),
          Center(
            child: CountdownRing(
              remaining: 0.6,
              child: Text('12', style: ramp.display),
            ),
          ),
          const _Heading('Animals'),
          Wrap(
            spacing: HopSpace.s,
            runSpacing: HopSpace.m,
            children: [
              for (final id in kAnimalIds)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimalView(animalId: id, size: 96),
                    Text(id, style: ramp.caption),
                  ],
                ),
            ],
          ),
          const SizedBox(height: HopSpace.m),
          const Wrap(
            spacing: HopSpace.s,
            children: [
              AnimalView(
                animalId: 'frog',
                size: 96,
                mode: AnimalMode.silhouette,
              ),
              AnimalView(animalId: 'frog', size: 96, mode: AnimalMode.sleep),
            ],
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: HopSpace.xl, bottom: HopSpace.m),
    child: Text(text, style: context.type.title),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.color);
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(HopRadius.control),
              border: Border.all(color: context.tokens.textSecondary),
            ),
          ),
          Text(name, style: context.type.caption),
        ],
      ),
    );
  }
}
