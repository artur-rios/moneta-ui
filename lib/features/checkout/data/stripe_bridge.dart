import '../domain/checkout.dart';
import 'script_loader.dart';
import 'stripe_bridge_stub.dart'
    if (dart.library.js_interop) 'stripe_bridge_web.dart'
    as platform;

/// Stripe.js, loaded from Stripe's own address.
final stripeJs = Uri.parse('https://js.stripe.com/v3/');

/// Stripe's Payment Element in the page (BR-27): it takes the card in Stripe's own frame and turns it into a
/// confirmation token, the only thing the page sends the API; it runs the bank's step when Stripe asks for one.
abstract interface class StripeBridge {
  /// Loads Stripe.js and mounts the Payment Element for [entry] into [host], a page element, in [locale].
  Future<void> mount(Object host, CardEntry entry, String locale);

  /// The confirmation token for the card typed; throws [CardFieldsException] when the Element refuses it.
  Future<String> createConfirmationToken();

  /// Runs 3-D Secure or another step Stripe asks for, by the PaymentIntent's or SetupIntent's client secret.
  Future<void> handleNextAction(String clientSecret);

  void destroy();
}

StripeBridge createStripeBridge(ScriptLoader loader) =>
    platform.createStripeBridge(loader);
