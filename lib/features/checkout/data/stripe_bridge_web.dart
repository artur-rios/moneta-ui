import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import '../domain/checkout.dart';
import 'script_loader.dart';
import 'stripe_bridge.dart';

StripeBridge createStripeBridge(ScriptLoader loader) => _StripeBridge(loader);

@JS('Stripe')
external _Stripe _newStripe(String publishableKey, JSObject options);

extension type _Stripe._(JSObject _) implements JSObject {
  external _Elements elements(JSObject options);

  external JSPromise<JSObject> createConfirmationToken(JSObject options);

  external JSPromise<JSObject> handleNextAction(JSObject options);
}

extension type _Elements._(JSObject _) implements JSObject {
  external _PaymentElement create(String type);

  external JSPromise<JSObject> submit();

  external void update(JSObject options);
}

extension type _PaymentElement._(JSObject _) implements JSObject {
  external void mount(web.HTMLElement host);

  external void destroy();
}

class _StripeBridge implements StripeBridge {
  _StripeBridge(this._loader);

  final ScriptLoader _loader;
  _Stripe? _stripe;
  _Elements? _elements;
  _PaymentElement? _element;

  /// The appearance the Element is, or is about to be, drawn in: the latest asked for.
  Map<String, Object?>? _appearance;

  @override
  Future<void> mount(
    Object host,
    CardEntry entry,
    String locale,
    Map<String, Object?> appearance,
  ) async {
    _appearance = appearance;
    try {
      await _loader.load(stripeJs);
    } on ScriptLoadException catch (error) {
      throw CardFieldsException(error.message, true);
    }

    final stripe = _newStripe(
      entry.clientKey,
      {'locale': locale == 'pt' ? 'pt-BR' : 'en'}.jsify()! as JSObject,
    );
    // The theme may have changed while Stripe.js loaded.
    final elements = stripe.elements(
      _options(entry.clientData, _appearance ?? appearance),
    );
    final element = elements.create('payment');
    element.mount(host as web.HTMLElement);
    _stripe = stripe;
    _elements = elements;
    _element = element;
  }

  /// The Element's options as the API gave them (mode, currency, amount, whether the card is kept): strings, with the
  /// amount a number and the payment method types a list; and the page's [appearance] beside them.
  static JSObject _options(
    Map<String, String> data,
    Map<String, Object?> appearance,
  ) {
    final options = <String, Object?>{'appearance': appearance};
    for (final MapEntry(:key, :value) in data.entries) {
      options[key] = switch (key) {
        'amount' => int.parse(value),
        'paymentMethodTypes' => value.split(','),
        _ => value,
      };
    }
    return options.jsify()! as JSObject;
  }

  @override
  void updateAppearance(Map<String, Object?> appearance) {
    _appearance = appearance;
    // Nothing to redraw before the Element is mounted or once it is destroyed.
    _elements?.update({'appearance': appearance}.jsify()! as JSObject);
  }

  @override
  Future<String> createConfirmationToken() async {
    final (stripe, elements) = (_stripe, _elements);
    if (stripe == null || elements == null) {
      throw const CardFieldsException('the card fields are not loaded', true);
    }

    // The Element checks the card first and shows what is missing in its own fields.
    _throwIfError(await elements.submit().toDart);
    final options = JSObject()..setProperty('elements'.toJS, elements);
    final result = await stripe.createConfirmationToken(options).toDart;
    _throwIfError(result);
    final token = result.getProperty<JSObject?>('confirmationToken'.toJS);
    final id = token?.getProperty<JSString?>('id'.toJS)?.toDart;
    if (id == null) {
      throw const CardFieldsException();
    }
    return id;
  }

  @override
  Future<void> handleNextAction(String clientSecret) async {
    final stripe = _stripe;
    if (stripe == null) {
      throw const CardFieldsException('the card fields are not loaded', true);
    }
    // A failed or abandoned step is read back from the API as a decline (AF-08); nothing to throw here.
    await stripe
        .handleNextAction({'clientSecret': clientSecret}.jsify()! as JSObject)
        .toDart;
  }

  static void _throwIfError(JSObject result) {
    final error = result.getProperty<JSObject?>('error'.toJS);
    if (error != null) {
      throw CardFieldsException(
        error.getProperty<JSString?>('message'.toJS)?.toDart,
      );
    }
  }

  @override
  void destroy() {
    _element?.destroy();
    _stripe = null;
    _elements = null;
    _element = null;
    _appearance = null;
  }
}
