import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:moneta_ui/app/app.dart';
import 'package:moneta_ui/app/router.dart';

/// The app in a real browser: it starts, speaks the browser's language (English in the CI's headless Chrome), and
/// gets from an unknown address back to the home page. The use cases' journeys (the checkout, the customer area and
/// the seller area) join this file's neighbours as they arrive, against a stubbed API.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'given an unknown address, when the reader goes home, then the home page shows',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [initialLocationProvider.overrideWithValue('/nowhere')],
          child: const MonetaApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Page not found'), findsOneWidget);

      await tester.tap(find.text('Go to the home page'));
      await tester.pumpAndSettle();

      expect(find.text('Payments for small sellers'), findsOneWidget);
    },
  );
}
