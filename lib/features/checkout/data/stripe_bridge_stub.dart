import '../domain/checkout.dart';
import 'script_loader.dart';
import 'stripe_bridge.dart';

/// Outside a browser (the unit tests' VM) there is no Stripe.js.
StripeBridge createStripeBridge(ScriptLoader loader) => const _NoStripe();

class _NoStripe implements StripeBridge {
  const _NoStripe();

  static const _none = CardFieldsException('there is no page for Stripe', true);

  @override
  Future<void> mount(
    Object host,
    CardEntry entry,
    String locale,
    Map<String, Object?> appearance,
  ) => Future.error(_none);

  @override
  void updateAppearance(Map<String, Object?> appearance) {}

  @override
  Future<String> createConfirmationToken() => Future.error(_none);

  @override
  Future<void> handleNextAction(String clientSecret) => Future.error(_none);

  @override
  void destroy() {}
}
