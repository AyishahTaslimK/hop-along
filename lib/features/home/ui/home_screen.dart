import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/hop_theme.dart';

/// Placeholder until the core loop (M1) replaces it.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Hop Along', style: context.type.largeTitle),
              if (kDebugMode)
                TextButton(
                  onPressed: () => context.push('/gallery'),
                  child: Text(
                    'Design gallery',
                    style: context.type.callout.copyWith(
                      color: context.tokens.accentText,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
