import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'core/router/router.dart';
import 'core/theme/hop_theme.dart';

class HopApp extends StatefulWidget {
  const HopApp({super.key, this.initialLocation = '/'});

  final String initialLocation;

  @override
  State<HopApp> createState() => _HopAppState();
}

class _HopAppState extends State<HopApp> {
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Hop Along',
      debugShowCheckedModeBanner: false,
      theme: buildHopTheme(Brightness.light),
      darkTheme: buildHopTheme(Brightness.dark),
      routerConfig: _router,
    );
  }
}
