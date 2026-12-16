import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'customer_session.dart';

/// Where the customer session is kept; replaced in tests.
final customerSessionStoreProvider = Provider<CustomerSessionStore>(
  (ref) => const SecureCustomerSessionStore(),
);

/// The customer session read back before the first frame (`main`).
final initialCustomerSessionProvider = Provider<CustomerSession?>(
  (ref) => null,
);

/// The customer's session in the customer area, or null. It is apart from a member's session: one browser may hold
/// both, and each is sent only to its own part of the API.
final customerSessionProvider =
    NotifierProvider<CustomerSessionController, CustomerSession?>(
      CustomerSessionController.new,
    );

class CustomerSessionController extends Notifier<CustomerSession?> {
  @override
  CustomerSession? build() => ref.read(initialCustomerSessionProvider);

  /// Starts [session] and keeps it for the next visit.
  Future<void> grant(CustomerSession session) async {
    state = session;
    await ref.read(customerSessionStoreProvider).write(session);
  }

  /// Forgets the session, as when the API refuses its token.
  Future<void> end() async {
    state = null;
    await ref.read(customerSessionStoreProvider).clear();
  }
}
