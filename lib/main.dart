import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/public_home.dart';
import 'shared/preferences.dart';
import 'shared/session/customer_session.dart';
import 'shared/session/customer_session_controller.dart';
import 'shared/session/session.dart';
import 'shared/session/session_controller.dart';

Future<void> main() async {
  // Path addresses (/checkout/…), not fragments: the links in emails and the payment companies' returns use them.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  // The session is read before the first frame, so a deep link to a platform page does not flash the sign-in page.
  const store = SecureSessionStore();
  final session = await restoreSession(store, DateTime.now());
  const customerStore = SecureCustomerSessionStore();
  final customerSession = await customerStore.read();
  final preferences = await SharedPreferencesStore.open();
  runApp(
    ProviderScope(
      overrides: [
        sessionStoreProvider.overrideWithValue(store),
        initialSessionProvider.overrideWithValue(session),
        launchAddressProvider.overrideWithValue(Uri.base),
        customerSessionStoreProvider.overrideWithValue(customerStore),
        initialCustomerSessionProvider.overrideWithValue(customerSession),
        preferencesProvider.overrideWithValue(preferences),
      ],
      child: const MonetaApp(),
    ),
  );
}
