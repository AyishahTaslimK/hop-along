import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/ui/home_screen.dart';
import '../widgets/design_gallery_screen.dart';

GoRouter buildRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    // Debug builds only: the gallery is not reachable in release.
    if (kDebugMode)
      GoRoute(
        path: '/gallery',
        builder: (context, state) => const DesignGalleryScreen(),
      ),
  ],
);
