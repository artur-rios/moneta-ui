import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:moneta_ui/app/app.dart';
import 'package:moneta_ui/app/router.dart';
import 'package:moneta_ui/shared/leave.dart';

/// The app in a real browser: it starts, speaks the browser's language (English in the CI's headless Chrome), and
/// sends a signed-out reader from an unknown address to the public home page (IR-28, served by nginx, so the test
/// records the page load instead of leaving the app). The use cases' journeys (the checkout, the customer area and
/// the seller area) join this file's neighbours as they arrive, against a stubbed API.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'given an unknown address, when a signed-out reader goes home, then the public home page is loaded',
    (tester) async {
      final left = <Uri>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialLocationProvider.overrideWithValue('/nowhere'),
            leaveProvider.overrideWithValue(
              (address) async => left.add(address),
            ),
          ],
          child: const MonetaApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Page not found'), findsOneWidget);

      await tester.tap(find.text('Go to the home page'));
      await tester.pumpAndSettle();

      expect(left, [Uri.base.resolve('/')]);
    },
  );
}
