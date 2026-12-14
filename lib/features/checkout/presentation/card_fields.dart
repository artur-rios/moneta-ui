import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/script_loader.dart';
import '../data/stripe_bridge.dart';
import '../domain/checkout.dart';

/// One company's card fields in the page (FR-CK-11, FR-CK-33): the card is typed into the company's own fields, and the
/// page sees only the company's token.
abstract interface class CardFields {
  /// The company's fields for [entry], in [languageCode]'s language.
  Widget view(CardEntry entry, String languageCode);

  /// The token for the card typed; throws [CardFieldsException] when the card is incomplete or refused.
  Future<String> tokenize();

  /// Takes the customer through their bank's step (FR-CK-12); the outcome is read back from the API.
  Future<void> handleCustomerAction(String action);

  /// Removes the fields, so the next entry starts afresh.
  void dispose();
}

/// The page's script loader: each company's library is loaded at most once (IR-15).
final scriptLoaderProvider = Provider<ScriptLoader>((ref) => ScriptLoader());

/// The card fields of a company, one widget per company (FR-CK-33): Stripe's Payment Element in the first release;
/// null for a company the page has no widget for.
final cardFieldsProvider = Provider<CardFields? Function(String company)>(
  (ref) =>
      (company) => switch (company) {
        'stripe' => StripeCardFields(
          createStripeBridge(ref.read(scriptLoaderProvider)),
        ),
        _ => null,
      },
);

/// Stripe's Payment Element, mounted in an element of the page.
class StripeCardFields implements CardFields {
  StripeCardFields(this._bridge);

  final StripeBridge _bridge;
  Future<void>? _mounted;

  @override
  Widget view(CardEntry entry, String languageCode) => SizedBox(
    // The Element grows with what it asks; this leaves it room for the card, its expiry, CVC and country.
    height: 320,
    child: HtmlElementView.fromTagName(
      tagName: 'div',
      onElementCreated: (host) =>
          _mounted ??= _bridge.mount(host, entry, languageCode),
    ),
  );

  @override
  Future<String> tokenize() async {
    final mounted = _mounted;
    if (mounted == null) {
      throw const CardFieldsException('the card fields are not loaded', true);
    }
    await mounted;
    return _bridge.createConfirmationToken();
  }

  @override
  Future<void> handleCustomerAction(String action) =>
      _bridge.handleNextAction(action);

  @override
  void dispose() {
    _bridge.destroy();
    _mounted = null;
  }
}
