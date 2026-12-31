import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/bills/presentation/bill_screen.dart';
import '../features/catalogue/presentation/catalogue_screen.dart';
import '../features/catalogue/presentation/coupons_screen.dart';
import '../features/checkout/presentation/checkout_screen.dart';
import '../features/customer_area/presentation/add_card_screen.dart';
import '../features/customer_area/presentation/customer_area_screen.dart';
import '../features/customer_area/presentation/customer_link_screen.dart';
import '../features/customer_area/presentation/customer_sign_in_screen.dart';
import '../features/customers/presentation/customer_screen.dart';
import '../features/customers/presentation/customers_screen.dart';
import '../features/disputes/presentation/disputes_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/integrations/presentation/deliveries_screen.dart';
import '../features/integrations/presentation/integrations_screen.dart';
import '../features/manual_pix_payments/presentation/manual_pix_payments_screen.dart';
import '../features/payment_accounts/presentation/connect_payment_account_screen.dart';
import '../features/payment_accounts/presentation/manual_pix_screen.dart';
import '../features/payment_accounts/presentation/payment_accounts_screen.dart';
import '../features/payment_accounts/presentation/payment_orders_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/sellers/presentation/invitation_screen.dart';
import '../features/sellers/presentation/platform_sellers_screen.dart';
import '../features/sellers/presentation/seller_home_screen.dart';
import '../features/sellers/presentation/seller_invitations_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/team/presentation/team_screen.dart';
import '../shared/session/auth_repository.dart';
import '../shared/session/password_screens.dart';
import '../shared/session/session.dart';
import '../shared/session/session_controller.dart';
import '../shared/session/sign_in_screen.dart';
import 'home_screen.dart';
import 'not_found_screen.dart';
import 'public_home.dart';

/// Where the app opens: the browser's address, which go_router reads itself. Overridden in tests.
final initialLocationProvider = Provider<String?>((ref) => null);

/// The app's home for someone signed in: their sellers and, for the platform admin, the platform pages. `/` is the
/// public home page (IR-28), which nginx serves.
const homePath = '/home';

/// The sign-in page, which returns to `from` once signed in.
const signInPath = '/sign-in';

/// Platform → Seller invitations (UC-01).
const sellerInvitationsPath = '/platform/seller-invitations';

/// Platform → Sellers (UC-03).
const platformSellersPath = '/platform/sellers';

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
      // Reached only from inside the app (a full load of / gets the public page from nginx): signed in, the redirect
      // goes to /home; signed out, the public page is loaded.
      GoRoute(path: '/', builder: (context, state) => const PublicHomeLoader()),
      GoRoute(path: homePath, builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: signInPath,
        builder: (context, state) => SignInScreen(
          email: state.uri.queryParameters['email'],
          notice: SignInNotice.parse(state.uri.queryParameters['notice']),
          challenge: switch (state.extra) {
            final ChallengeIssued challenge => challenge,
            _ => null,
          },
        ),
      ),
      // UC-45: password recovery, open to anyone, like the sign-in page.
      GoRoute(
        path: forgotPasswordPath,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: resetPasswordPath,
        builder: (context, state) =>
            ResetPasswordScreen(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: sellerInvitationsPath,
        builder: (context, state) => const SellerInvitationsScreen(),
      ),
      GoRoute(
        path: platformSellersPath,
        builder: (context, state) => const PlatformSellersScreen(),
      ),
      // UC-20: the checkout page, open to anyone holding its address (FR-AU-13).
      GoRoute(
        path: '/checkout/:checkoutId',
        builder: (context, state) =>
            CheckoutScreen(checkoutId: state.pathParameters['checkoutId']!),
      ),
      // UC-30: an overdue bill's page, open to anyone holding its pay link.
      GoRoute(
        path: '/bills/:billId',
        builder: (context, state) =>
            BillScreen(billId: state.pathParameters['billId']!),
      ),
      GoRoute(
        path: '/customer-area/link/:token',
        builder: (context, state) => CustomerLinkScreen(
          token: state.pathParameters['token']!,
          sellerId: state.uri.queryParameters['seller'],
        ),
      ),
      // UC-38: the seller's customer area sign-in page.
      GoRoute(
        path: '/customer-area/sign-in/:sellerId',
        builder: (context, state) =>
            CustomerSignInScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: customerAreaPath,
        builder: (context, state) => const CustomerAreaScreen(),
      ),
      // UC-31: adding a card for one of the session's subscriptions.
      GoRoute(
        path: '$customerAreaPath/subscriptions/:subscriptionId/cards/new',
        builder: (context, state) => AddCardScreen(
          subscriptionId: state.pathParameters['subscriptionId']!,
        ),
      ),
      GoRoute(
        path: '/invitations/:token',
        builder: (context, state) =>
            InvitationScreen(token: state.pathParameters['token']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId',
        builder: (context, state) =>
            SellerHomeScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/settings',
        builder: (context, state) =>
            SettingsScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/payment-accounts',
        builder: (context, state) =>
            PaymentAccountsScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/payment-accounts/connect/:company',
        builder: (context, state) => ConnectPaymentAccountScreen(
          sellerId: state.pathParameters['sellerId']!,
          company: state.pathParameters['company']!,
        ),
      ),
      GoRoute(
        path: '/sellers/:sellerId/payment-accounts/:accountId/credentials',
        builder: (context, state) => ReplaceCredentialsScreen(
          sellerId: state.pathParameters['sellerId']!,
          accountId: state.pathParameters['accountId']!,
        ),
      ),
      GoRoute(
        path: '/sellers/:sellerId/payment-orders',
        builder: (context, state) =>
            PaymentOrdersScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/manual-pix',
        builder: (context, state) =>
            ManualPixScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/manual-pix-payments',
        builder: (context, state) => ManualPixPaymentsScreen(
          sellerId: state.pathParameters['sellerId']!,
        ),
      ),
      GoRoute(
        path: '/sellers/:sellerId/coupons',
        builder: (context, state) =>
            CouponsScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/integrations',
        builder: (context, state) =>
            IntegrationsScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/integrations/:integrationId/deliveries',
        builder: (context, state) => DeliveriesScreen(
          sellerId: state.pathParameters['sellerId']!,
          integrationId: state.pathParameters['integrationId']!,
        ),
      ),
      GoRoute(
        path: '/sellers/:sellerId/catalogue',
        builder: (context, state) =>
            CatalogueScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/members',
        builder: (context, state) =>
            TeamScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/disputes',
        builder: (context, state) =>
            DisputesScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/history',
        builder: (context, state) =>
            HistoryScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/reports',
        builder: (context, state) =>
            ReportsScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/customers',
        builder: (context, state) =>
            CustomersScreen(sellerId: state.pathParameters['sellerId']!),
      ),
      GoRoute(
        path: '/sellers/:sellerId/customers/:customerId',
        builder: (context, state) => CustomerScreen(
          sellerId: state.pathParameters['sellerId']!,
          customerId: state.pathParameters['customerId']!,
        ),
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
/// AF-02), a seller's area needs a sign-in, and both ask for one first (UC-01 AF-01). An invitation's link is open to
/// anyone (UC-02 AF-04).
@visibleForTesting
String? redirectFor(Session? session, Uri uri) {
  // A seller's area is its members' (FR-AU-04); the API refuses anyone else's requests in it.
  if (uri.path.startsWith('/sellers/') && session == null) {
    return _signInFirst(uri);
  }
  if (uri.path == '/' && session != null) {
    return homePath;
  }
  if (uri.path.startsWith('/platform')) {
    if (session == null) {
      return _signInFirst(uri);
    }
    return session.isPlatformAdmin ? null : homePath;
  }
  if (uri.path == signInPath && session != null) {
    return _sameSite(uri.queryParameters['from']) ??
        (session.isPlatformAdmin ? sellerInvitationsPath : homePath);
  }
  return null;
}

/// The sign-in page, returning to [uri] once signed in.
String _signInFirst(Uri uri) =>
    Uri(path: signInPath, queryParameters: {'from': uri.toString()}).toString();

/// [from] when it is a path of this app, never another site's address.
String? _sameSite(String? from) =>
    from != null && from.startsWith('/') && !from.startsWith('//')
    ? from
    : null;
