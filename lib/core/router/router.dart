import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/ui/home_screen.dart';

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    ...debugRoutes(),
  ],
);

/// Routes that exist only in debug builds; extended by the gallery story.
List<RouteBase> debugRoutes() {
  if (!kDebugMode) return const [];
  return extraDebugRoutes;
}

final List<RouteBase> extraDebugRoutes = [];
