import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/features/checkout/data/stripe_bridge.dart';
import 'package:moneta_ui/features/checkout/domain/checkout.dart';
import 'package:moneta_ui/features/checkout/presentation/card_fields.dart';

/// Stripe's side of the real [StripeCardFields], as the page sees it: how many page elements were created for it, what
/// Stripe was asked to mount, every appearance it was given since, and how often it was destroyed.
///
/// A page element created a second time is Stripe's frame lost: the old element, holding Stripe's iframe, has left
/// the page, and the new one stays empty, since the fields mount once.
class FakeStripe {
  /// The page elements created, one per element the browser would create.
  var hosts = 0;
  final mounts = <Map<String, Object?>>[];
  final updates = <Map<String, Object?>>[];
  var destroyed = 0;

  /// Whether the browser has created the page element yet: it creates it after the first frame.
  final ready = ValueNotifier(true);

  /// Card fields over this fake, each made afresh, as `cardFieldsProvider` makes them.
  StripeCardFields fields() => StripeCardFields(
    _Bridge(this),
    host: (onCreated) => _Host(stripe: this, onCreated: onCreated),
  );

  void dispose() => ready.dispose();
}

class _Bridge implements StripeBridge {
  _Bridge(this._stripe);

  final FakeStripe _stripe;

  @override
  Future<void> mount(
    Object host,
    CardEntry entry,
    String locale,
    Map<String, Object?> appearance,
  ) async => _stripe.mounts.add(appearance);

  @override
  void updateAppearance(Map<String, Object?> appearance) =>
      _stripe.updates.add(appearance);

  @override
  Future<String> createConfirmationToken() async => 'ctoken';

  @override
  Future<void> handleNextAction(String clientSecret) async {}

  @override
  void destroy() => _stripe.destroyed++;
}

/// The page element Stripe mounts into: counted when its state is made, as the browser creates an element per platform
/// view, and handed to the fields once the fake says the browser has created it.
class _Host extends StatefulWidget {
  const _Host({required this.stripe, required this.onCreated});

  final FakeStripe stripe;
  final void Function(Object element) onCreated;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  var _created = false;

  @override
  void initState() {
    super.initState();
    widget.stripe.hosts++;
    widget.stripe.ready.addListener(_create);
    WidgetsBinding.instance.addPostFrameCallback((_) => _create());
  }

  @override
  void dispose() {
    widget.stripe.ready.removeListener(_create);
    super.dispose();
  }

  void _create() {
    if (!_created && widget.stripe.ready.value && mounted) {
      _created = true;
      widget.onCreated(Object());
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
