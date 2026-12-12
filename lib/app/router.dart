import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'home_screen.dart';
import 'not_found_screen.dart';

/// Where the app opens: the browser's address, which go_router reads itself. Overridden in tests.
final initialLocationProvider = Provider<String?>((ref) => null);

/// The app's routes. Each feature adds its own under its path: the checkout, the customer area's link and the
/// invitation links arrive as deep links.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});
