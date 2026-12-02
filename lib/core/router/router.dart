import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/ui/home_screen.dart';
import '../../features/parent/ui/parent_screen.dart';
import '../../features/session/ui/all_done_screen.dart';
import '../../features/session/ui/move_card_screen.dart';
import '../../features/stickers/ui/stickers_screen.dart';
import 'debug_routes.dart';
import 'route_watch.dart';
import '../widgets/design_gallery_screen.dart';

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
  observers: [routeWatch],
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/move', builder: (context, state) => const MoveCardScreen()),
    GoRoute(path: '/done', builder: (context, state) => const AllDoneScreen()),
    GoRoute(
      path: '/stickers',
      builder: (context, state) => const StickersScreen(),
    ),
    GoRoute(path: '/parent', builder: (context, state) => const ParentScreen()),
    // Debug builds only: the gallery is not reachable in release.
    if (kDebugMode) ...debugRoutes(),
    if (kDebugMode)
      GoRoute(
        path: '/gallery',
        builder: (context, state) => const DesignGalleryScreen(),
      ),
  ],
);
