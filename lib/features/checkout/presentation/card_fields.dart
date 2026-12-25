import 'dart:convert';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/script_loader.dart';
import '../data/stripe_bridge.dart';
import '../domain/checkout.dart';
import 'stripe_appearance.dart';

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

/// Builds the page element a company's fields are mounted into, and calls [onCreated] with it once it exists.
typedef ElementHost = Widget Function(void Function(Object element) onCreated);

/// Stripe's Payment Element, mounted in an element of the page, drawn in the page's theme (`stripeAppearance`).
class StripeCardFields implements CardFields {
  /// [host] builds the page element; a `div` of the page by default.
  StripeCardFields(this._bridge, {ElementHost? host})
    : _host = host ?? _pageElement;

  final StripeBridge _bridge;
  final ElementHost _host;
  Future<void>? _mounted;

  /// The appearance Stripe was last given, at the mount or since, as JSON.
  String? _given;

  static Widget _pageElement(void Function(Object element) onCreated) =>
      HtmlElementView.fromTagName(tagName: 'div', onElementCreated: onCreated);

  @override
  Widget view(CardEntry entry, String languageCode) => SizedBox(
    // The Element grows with what it asks; this leaves it room for the card, its expiry, CVC and country.
    height: 320,
    child: _ThemedElement(
      host: _host,
      onCreated: (host, appearance) {
        if (_mounted == null) {
          _given = jsonEncode(appearance);
          _mounted = _bridge.mount(host, entry, languageCode, appearance);
        }
      },
      onThemeSettled: _redraw,
    ),
  );

  /// Gives Stripe the theme's new [appearance] once the fields are mounted; the Element is redrawn, not mounted again,
  /// so what the customer typed stays.
  void _redraw(Map<String, Object?> appearance) {
    final json = jsonEncode(appearance);
    if (_mounted == null || json == _given) {
      return;
    }
    _given = json;
    _bridge.updateAppearance(appearance);
  }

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
    _given = null;
  }
}

/// The page element, and the theme's appearance for Stripe: [onCreated] gets the element and the appearance of the
/// moment; [onThemeSettled] the appearance of each theme the page settles on.
///
/// The app animates a change of theme, passing through the colours in between; Stripe is given only the theme it ends
/// on, once a frame draws what the one before it drew, rather than one redraw of its frame per step.
class _ThemedElement extends StatefulWidget {
  const _ThemedElement({
    required this.host,
    required this.onCreated,
    required this.onThemeSettled,
  });

  final ElementHost host;
  final void Function(Object element, Map<String, Object?> appearance)
  onCreated;
  final void Function(Map<String, Object?> appearance) onThemeSettled;

  @override
  State<_ThemedElement> createState() => _ThemedElementState();
}

class _ThemedElementState extends State<_ThemedElement> {
  late Map<String, Object?> _appearance;
  String? _json;

  /// What the last frame that was watched drew, as JSON.
  String? _drawn;
  bool _watching = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final appearance = stripeAppearance(Theme.of(context));
    final json = jsonEncode(appearance);
    if (json == _json) {
      return;
    }
    _appearance = appearance;
    _json = json;
    if (!_watching) {
      _watching = true;
      SchedulerBinding.instance.addPostFrameCallback(_frameDrawn);
    }
  }

  void _frameDrawn(Duration _) {
    if (!mounted) {
      return;
    }
    if (_drawn == _json) {
      _watching = false;
      widget.onThemeSettled(_appearance);
      return;
    }
    // One more frame tells whether the theme is still changing.
    _drawn = _json;
    SchedulerBinding.instance
      ..addPostFrameCallback(_frameDrawn)
      ..scheduleFrame();
  }

  @override
  Widget build(BuildContext context) =>
      widget.host((element) => widget.onCreated(element, _appearance));
}
