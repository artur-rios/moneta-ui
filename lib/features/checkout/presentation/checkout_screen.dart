import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/countries.dart';
import '../../../shared/language.dart';
import '../../../shared/leave.dart';
import '../../../shared/money.dart';
import '../data/api_checkout_repository.dart';
import '../domain/checkout.dart';
import 'card_fields.dart';

/// How often a payment being confirmed is asked about again.
const checkoutPollInterval = Duration(seconds: 3);

/// The checkout page (UC-20), open to anyone holding its address (FR-AU-13): the customer gives their details, which
/// set the currency, then types their card into the payment company's own fields, and returns to the app once paid.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({required this.checkoutId, super.key});

  final String checkoutId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _taxNumber = TextEditingController();
  final _coupon = TextEditingController();
  final _code = TextEditingController();
  String? _country;

  CheckoutPage? _page;
  bool _loading = true;
  bool _busy = false;
  bool _editingDetails = true;
  CheckoutProblem? _problem;
  Set<CheckoutField> _invalid = const {};
  CardEntry? _entry;
  CardFields? _fields;
  Timer? _poll;

  CheckoutRepository get _repository => ref.read(checkoutRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _fields?.dispose();
    for (final controller in [_email, _name, _taxNumber, _coupon, _code]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final answer = await _repository.load(widget.checkoutId);
    if (!mounted) {
      return;
    }
    final page = answer.page;
    setState(() {
      _loading = false;
      _problem = answer.problem;
      _page = page;
      if (page != null) {
        _email.text = page.email ?? '';
        _name.text = page.customerName ?? '';
        _country = page.billingCountry;
        _editingDetails = page.currency == null;
      }
    });
    if (page?.state == CheckoutStatus.processing) {
      _startPolling();
    }
  }

  /// Takes the API's answer: the page as it now stands, and the problem, if any.
  void _take(CheckoutAnswer answer) {
    setState(() {
      _page = answer.page ?? _page;
      _problem = answer.problem;
      _invalid = answer.fields;
    });
  }

  void _dropCard() {
    _fields?.dispose();
    _fields = null;
    _entry = null;
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await work();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  // Steps 2 and 3.
  Future<void> _saveDetails() => _run(() async {
    final answer = await _repository.setCustomer(
      widget.checkoutId,
      email: _email.text.trim(),
      name: _name.text.trim(),
      country: _country ?? '',
      taxNumber: _country == 'BR' && _taxNumber.text.trim().isNotEmpty
          ? _taxNumber.text.trim()
          : null,
    );
    _dropCard();
    _take(answer);
    if (answer.problem == null) {
      _code.clear();
      setState(() => _editingDetails = false);
    }
  });

  // AF-18 (FR-CK-37): the code sent to a customer's email; a new one comes from giving the details again.
  Future<void> _confirmCode() => _run(() async {
    final answer = await _repository.confirmEmail(
      widget.checkoutId,
      _code.text.trim(),
    );
    _take(answer);
    if (answer.problem == null) {
      _code.clear();
    }
  });

  // Step 4 (FR-CP-08).
  Future<void> _applyCoupon() => _run(() async {
    final answer = await _repository.applyCoupon(
      widget.checkoutId,
      _coupon.text.trim(),
    );
    _dropCard();
    _take(answer);
    if (answer.problem == null) {
      _coupon.clear();
    }
  });

  Future<void> _removeCoupon() => _run(() async {
    final answer = await _repository.removeCoupon(widget.checkoutId);
    _dropCard();
    _take(answer);
  });

  // Step 5: the first card account that has not failed this checkout (FR-CK-10).
  Future<void> _prepareCard() => _run(_loadCardFields);

  Future<void> _loadCardFields() async {
    _dropCard();
    _cardFieldsFailed = false;
    final answer = await _repository.prepareCard(widget.checkoutId);
    _take(answer);
    final entry = answer.cardEntry;
    if (entry == null) {
      return;
    }
    final fields = ref.read(cardFieldsProvider)(entry.company);
    setState(() {
      if (fields == null) {
        _problem = CheckoutProblem.cardUnavailable;
        return;
      }
      _entry = entry;
      _fields = fields;
    });
  }

  // Steps 6 to 8.
  Future<void> _pay() => _run(() async {
    final String token;
    final fields = _fields;
    if (fields == null) {
      // A one-off product a coupon makes free is had without a card.
      token = '';
    } else {
      try {
        token = await fields.tokenize();
      } on CardFieldsException catch (error) {
        // An incomplete card is shown by the company's own fields.
        if (error.unavailable && mounted) {
          setState(() => _cardFieldsFailed = true);
        }
        return;
      }
    }
    await _settle(await _repository.pay(widget.checkoutId, token));
  });

  bool _cardFieldsFailed = false;

  /// What a payment came to: paid, the bank's step, still being confirmed, or a problem to show.
  Future<void> _settle(CheckoutAnswer answer) async {
    if (!mounted) {
      return;
    }
    _take(answer);

    if (answer.customerAction case final action?) {
      try {
        await _fields?.handleCustomerAction(action);
      } on CardFieldsException {
        // The outcome is read back all the same.
      }
      return _settle(await _repository.refresh(widget.checkoutId));
    }

    switch (answer.problem) {
      // AF-08: another card, at the same account; AF-06: the card again, at the next account.
      case CheckoutProblem.declined || CheckoutProblem.cardAccountFailed:
        final problem = answer.problem;
        await _loadCardFields();
        if (mounted && _problem == null) {
          setState(() => _problem = problem);
        }
      // AF-15 (FR-CK-32): Brazil, in reais.
      case CheckoutProblem.cardCurrencyMismatch:
        _dropCard();
        setState(() => _editingDetails = true);
      case CheckoutProblem.cardUnavailable:
        _dropCard();
      default:
        break;
    }

    switch (_page?.state) {
      case CheckoutStatus.paid:
        _dropCard();
        await _returnToApp();
      case CheckoutStatus.processing when answer.problem == null:
        _startPolling();
      default:
        break;
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(checkoutPollInterval, (_) async {
      final answer = await _repository.refresh(widget.checkoutId);
      if (!mounted || answer.page?.state == CheckoutStatus.processing) {
        return;
      }
      _poll?.cancel();
      _take(answer);
      if (answer.page?.state == CheckoutStatus.paid) {
        await _returnToApp();
      }
    });
  }

  /// Step 14 (FR-CK-27).
  Future<void> _returnToApp() async {
    final address = Uri.tryParse(_page?.successUrl ?? '');
    if (address != null) {
      await ref.read(leaveProvider)(address);
    }
  }

  /// AF-12 (FR-CK-27).
  Future<void> _leave() async {
    final address = Uri.tryParse(_page?.cancelUrl ?? '');
    if (address != null) {
      await ref.read(leaveProvider)(address);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final page = _page;
    return ResponsivePage(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.checkoutTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const LanguageSwitch(),
          ],
        ),
        const SizedBox(height: 24),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (page == null)
          ..._missing(l10n)
        else ...[
          _Summary(page: page),
          const SizedBox(height: 24),
          ..._body(l10n, page),
        ],
      ],
    );
  }

  List<Widget> _missing(AppLocalizations l10n) => [
    Text(
      _problem == CheckoutProblem.notFound
          ? l10n.checkoutNotFound
          : l10n.checkoutUnreachable,
    ),
    if (_problem != CheckoutProblem.notFound) ...[
      const SizedBox(height: 16),
      FilledButton(onPressed: _load, child: Text(l10n.checkoutTryAgain)),
    ],
  ];

  List<Widget> _body(AppLocalizations l10n, CheckoutPage page) {
    switch (page.state) {
      case CheckoutStatus.paid:
        return [
          Text(l10n.checkoutPaid, key: const Key('checkout-paid')),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _returnToApp,
            child: Text(l10n.checkoutBackToApp),
          ),
        ];
      case CheckoutStatus.expired:
        return [Text(l10n.checkoutExpired)];
      case CheckoutStatus.canceled:
        return [Text(l10n.checkoutCanceled)];
      case CheckoutStatus.processing:
        return [
          Row(
            children: [
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Text(l10n.checkoutProcessing),
            ],
          ),
        ];
      case CheckoutStatus.open || CheckoutStatus.failed:
        break;
    }

    if (page.sellerSuspended) {
      return [Text(l10n.checkoutSellerSuspended), ..._leaveButton(l10n)];
    }

    return [
      if (_message(l10n) case final message?) ...[
        _Notice(message: message),
        const SizedBox(height: 16),
      ],
      ..._details(l10n, page),
      if (!_editingDetails && page.currency != null && page.emailCodeSent) ...[
        const SizedBox(height: 24),
        ..._emailCode(l10n, page),
      ] else if (!_editingDetails && page.currency != null) ...[
        if (page.couponCodesAllowed) ...[
          const SizedBox(height: 24),
          ..._couponField(l10n, page),
        ],
        const SizedBox(height: 24),
        ..._payment(l10n, page),
      ],
      ..._leaveButton(l10n),
    ];
  }

  String? _message(AppLocalizations l10n) {
    if (_cardFieldsFailed) {
      return l10n.checkoutCardFieldsUnavailable;
    }
    return switch (_problem) {
      null || CheckoutProblem.invalid => null,
      CheckoutProblem.notFound => l10n.checkoutNotFound,
      CheckoutProblem.notPayable => l10n.checkoutNotPayable,
      CheckoutProblem.noAmountInCurrency => l10n.checkoutNoAmountInCurrency,
      CheckoutProblem.cardNotOffered => l10n.checkoutCardNotOffered,
      CheckoutProblem.cardAccountFailed => l10n.checkoutCardAccountFailed,
      CheckoutProblem.cardUnavailable => l10n.checkoutCardUnavailable,
      CheckoutProblem.declined => l10n.checkoutDeclined,
      CheckoutProblem.cardCurrencyMismatch => l10n.checkoutCardCurrencyMismatch,
      CheckoutProblem.couponRejected => l10n.checkoutCouponRejected,
      CheckoutProblem.sellerCannotTakePayments => l10n.checkoutSellerSuspended,
      CheckoutProblem.emailFixed => l10n.checkoutEmailFixedRefused,
      CheckoutProblem.emailCodeWrong => l10n.checkoutCodeWrong(
        _page?.emailCodeTriesLeft ?? 0,
      ),
      CheckoutProblem.emailCodeSpent => l10n.checkoutCodeSpent,
      CheckoutProblem.emailCodeRequired => l10n.checkoutCodeRequired,
      CheckoutProblem.tooManyCodes => l10n.checkoutTooManyCodes,
      CheckoutProblem.unreachable => l10n.checkoutUnreachable,
    };
  }

  List<Widget> _details(AppLocalizations l10n, CheckoutPage page) {
    final language = Localizations.localeOf(context).languageCode;
    if (!_editingDetails) {
      return [
        Text(
          l10n.checkoutDetailsTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(
          [
            page.customerName,
            page.email,
            if (page.billingCountry case final country?)
              countryName(country, language),
          ].whereType<String>().join(' · '),
        ),
        TextButton(
          onPressed: _busy
              ? null
              : () => setState(() {
                  _dropCard();
                  _editingDetails = true;
                }),
          child: Text(l10n.checkoutChangeDetails),
        ),
      ];
    }

    String? error(CheckoutField field, String message) =>
        _invalid.contains(field) ? message : null;

    return [
      Text(
        l10n.checkoutDetailsTitle,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      // FR-CK-38: an email the app gave is shown, never changed here.
      TextField(
        key: const Key('checkout-email'),
        controller: _email,
        readOnly: page.emailFixed,
        keyboardType: TextInputType.emailAddress,
        autofillHints: page.emailFixed ? null : const [AutofillHints.email],
        decoration: InputDecoration(
          labelText: l10n.checkoutEmail,
          helperText: page.emailFixed ? l10n.checkoutEmailFixed : null,
          errorText: error(CheckoutField.email, l10n.checkoutEmailInvalid),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('checkout-name'),
        controller: _name,
        autofillHints: const [AutofillHints.name],
        decoration: InputDecoration(
          labelText: l10n.checkoutName,
          errorText: error(CheckoutField.name, l10n.checkoutNameInvalid),
        ),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        key: const Key('checkout-country'),
        initialValue: _country,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: l10n.checkoutCountry,
          helperText: l10n.checkoutCountryHint,
          errorText: error(CheckoutField.country, l10n.checkoutCountryInvalid),
        ),
        items: [
          for (final country in countriesIn(language))
            DropdownMenuItem(value: country.code, child: Text(country.name)),
        ],
        onChanged: (code) => setState(() => _country = code),
      ),
      if (_country == 'BR') ...[
        const SizedBox(height: 12),
        TextField(
          key: const Key('checkout-tax-number'),
          controller: _taxNumber,
          decoration: InputDecoration(
            labelText: l10n.checkoutTaxNumber,
            errorText:
                error(
                  CheckoutField.taxNumberMissing,
                  l10n.checkoutTaxNumberMissing,
                ) ??
                error(
                  CheckoutField.taxNumberInvalid,
                  l10n.checkoutTaxNumberInvalid,
                ),
          ),
        ),
      ],
      const SizedBox(height: 16),
      FilledButton(
        key: const Key('checkout-continue'),
        onPressed: _busy ? null : _saveDetails,
        child: Text(l10n.checkoutContinue),
      ),
    ];
  }

  /// AF-18 (FR-CK-38): the code sent to the email, before the payment can join that customer.
  List<Widget> _emailCode(AppLocalizations l10n, CheckoutPage page) => [
    Text(l10n.checkoutCodeSent(page.email ?? '')),
    const SizedBox(height: 12),
    TextField(
      key: const Key('checkout-email-code'),
      controller: _code,
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.oneTimeCode],
      maxLength: 6,
      decoration: InputDecoration(labelText: l10n.checkoutCode),
      onSubmitted: (_) => _busy ? null : _confirmCode(),
    ),
    const SizedBox(height: 8),
    Row(
      children: [
        FilledButton(
          key: const Key('checkout-confirm-code'),
          onPressed: _busy ? null : _confirmCode,
          child: Text(l10n.checkoutConfirmCode),
        ),
        const SizedBox(width: 12),
        TextButton(
          key: const Key('checkout-new-code'),
          onPressed: _busy ? null : _saveDetails,
          child: Text(l10n.checkoutNewCode),
        ),
      ],
    ),
  ];

  List<Widget> _couponField(AppLocalizations l10n, CheckoutPage page) {
    if (page.couponCode case final code?) {
      return [
        TextButton.icon(
          onPressed: _busy ? null : _removeCoupon,
          icon: const Icon(Icons.close),
          label: Text(l10n.checkoutRemoveCoupon(code)),
        ),
      ];
    }
    return [
      Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('checkout-coupon'),
              controller: _coupon,
              decoration: InputDecoration(labelText: l10n.checkoutCoupon),
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: _busy ? null : _applyCoupon,
            child: Text(l10n.checkoutApplyCoupon),
          ),
        ],
      ),
    ];
  }

  List<Widget> _payment(AppLocalizations l10n, CheckoutPage page) {
    final language = Localizations.localeOf(context).languageCode;
    final total = page.total ?? 0;

    if (!page.isPlan && total == 0) {
      return [
        FilledButton(
          onPressed: _busy ? null : _pay,
          child: Text(l10n.checkoutGetFree),
        ),
      ];
    }
    if (!page.cardOffered) {
      return [Text(l10n.checkoutCardNotOffered)];
    }
    if (_problem == CheckoutProblem.cardUnavailable) {
      return const [];
    }

    final (entry, fields) = (_entry, _fields);
    if (entry == null || fields == null) {
      return [
        FilledButton.icon(
          key: const Key('checkout-pay-by-card'),
          onPressed: _busy ? null : _prepareCard,
          icon: const Icon(Icons.credit_card),
          label: Text(l10n.checkoutPayByCard),
        ),
      ];
    }

    final saving = entry.mode == 'Save';
    return [
      KeyedSubtree(key: ObjectKey(fields), child: fields.view(entry, language)),
      if (saving && (page.trialDays ?? 0) > 0) ...[
        const SizedBox(height: 8),
        Text(l10n.checkoutTrialNote),
      ],
      const SizedBox(height: 16),
      FilledButton(
        key: const Key('checkout-pay'),
        onPressed: _busy ? null : _pay,
        child: Text(
          !saving
              ? l10n.checkoutPay(
                  formatMoney(entry.amount, entry.currency, language),
                )
              : (page.trialDays ?? 0) > 0
              ? l10n.checkoutStartTrial
              : l10n.checkoutSaveCard,
        ),
      ),
    ];
  }

  List<Widget> _leaveButton(AppLocalizations l10n) => [
    const SizedBox(height: 24),
    TextButton(
      key: const Key('checkout-leave'),
      onPressed: _leave,
      child: Text(l10n.checkoutLeave),
    ),
  ];
}

/// The product, the price, the quantity, the discount and the total (FR-CK-06).
class _Summary extends StatelessWidget {
  const _Summary({required this.page});

  final CheckoutPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final currency = page.currency;

    String money(int amount, String currency) =>
        formatMoney(amount, currency, language);

    // Before the country is known, the price in each currency it has.
    final price = currency != null && page.amounts[currency] != null
        ? money(page.amounts[currency]!, currency)
        : [
            for (final MapEntry(:key, :value) in page.amounts.entries)
              money(value, key),
          ].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(page.productName, style: theme.textTheme.titleLarge),
            Text(l10n.checkoutSoldBy(page.sellerName)),
            if (page.productDescription case final description?) ...[
              const SizedBox(height: 8),
              Text(description),
            ],
            const SizedBox(height: 12),
            Text(switch (page.interval) {
              'Monthly' => l10n.checkoutMonthly(price),
              'Yearly' => l10n.checkoutYearly(price),
              _ => price,
            }),
            if ((page.trialDays ?? 0) > 0)
              Text(l10n.checkoutTrial(page.trialDays!)),
            if (page.quantity > 1) Text(l10n.checkoutQuantity(page.quantity)),
            if (currency != null) ...[
              const Divider(height: 24),
              if ((page.discount ?? 0) > 0) ...[
                _Line(
                  l10n.checkoutSubtotal,
                  money(page.subtotal ?? 0, currency),
                ),
                _Line(
                  '${l10n.checkoutDiscount}${page.couponCode == null ? '' : ' (${page.couponCode})'}',
                  '-${money(page.discount!, currency)}',
                ),
              ],
              _Line(
                l10n.checkoutTotal,
                money(page.total ?? 0, currency),
                key: const Key('checkout-total'),
                strong: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.strong = false, super.key});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('checkout-notice'),
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: TextStyle(color: scheme.onErrorContainer)),
    );
  }
}
