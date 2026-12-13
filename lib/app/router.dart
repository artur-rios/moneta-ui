import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/sellers/presentation/seller_invitations_screen.dart';
import '../shared/session/session.dart';
import '../shared/session/session_controller.dart';
import '../shared/session/sign_in_screen.dart';
import 'home_screen.dart';
import 'not_found_screen.dart';

/// Where the app opens: the browser's address, which go_router reads itself. Overridden in tests.
final initialLocationProvider = Provider<String?>((ref) => null);

/// The sign-in page, which returns to `from` once signed in.
const signInPath = '/sign-in';

/// Platform → Seller invitations (UC-01).
const sellerInvitationsPath = '/platform/seller-invitations';

/// The app's routes. Each feature adds its own under its path: the checkout, the customer area's link and the
/// invitation links arrive as deep links.
final routerProvider = Provider<GoRouter>((ref) {
  // Every change of session re-runs the redirects: signing in leaves the sign-in page, an expired or refused token
  // returns to it.
  final sessionChanges = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => sessionChanges.value++);

  final router = GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    refreshListenable: sessionChanges,
    redirect: (context, state) =>
        redirectFor(ref.read(sessionProvider), state.uri),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: signInPath,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: sellerInvitationsPath,
        builder: (context, state) => const SellerInvitationsScreen(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
});

/// Where [uri] sends [session] instead, or null to stay: the platform pages are the platform admin's alone (UC-01
/// AF-02), and they ask anyone else to sign in first (AF-01).
@visibleForTesting
String? redirectFor(Session? session, Uri uri) {
  if (uri.path.startsWith('/platform')) {
    if (session == null) {
      return Uri(
        path: signInPath,
        queryParameters: {'from': uri.toString()},
      ).toString();
    }
    return session.isPlatformAdmin ? null : '/';
  }
  if (uri.path == signInPath && session != null) {
    return _sameSite(uri.queryParameters['from']) ??
        (session.isPlatformAdmin ? sellerInvitationsPath : '/');
  }
  return null;
}

/// [from] when it is a path of this app, never another site's address.
String? _sameSite(String? from) =>
    from != null && from.startsWith('/') && !from.startsWith('//')
    ? from
    : null;
