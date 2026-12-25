import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/dates.dart';
import '../../../shared/language.dart';
import '../../../shared/money.dart';
import '../../../shared/widgets/notice.dart';
import '../../checkout/domain/checkout.dart';
import '../../checkout/presentation/card_fields.dart';
import '../../checkout/presentation/checkout_screen.dart';
import '../data/api_bill_repository.dart';
import '../domain/bill_page.dart';

/// An overdue bill's page (UC-30), which the pay link in the customer's email opens, without signing in: the bill, and
/// the payment company's own card fields to pay it with. A paid bill makes its subscription active again.
class BillScreen extends ConsumerStatefulWidget {
  const BillScreen({required this.billId, super.key});

  final String billId;

  @override
  ConsumerState<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends ConsumerState<BillScreen> {
  BillPage? _page;
  bool _loading = true;
  bool _busy = false;
  bool _processing = false;
  bool _cardFieldsFailed = false;
  BillProblem? _problem;
  CardEntry? _entry;
  CardFields? _fields;
  Timer? _poll;

  BillRepository get _repository => ref.read(billRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _poll?.cancel();
    _fields?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final answer = await _repository.load(widget.billId);
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      _page = answer.page;
      _problem = answer.problem;
    });
  }

  void _take(BillAnswer answer) {
    setState(() {
      _page = answer.page ?? _page;
      _problem = answer.problem;
      _processing = answer.processing;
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

  // Step 2.
  Future<void> _prepareCard() => _run(_loadCardFields);

  Future<void> _loadCardFields() async {
    _dropCard();
    _cardFieldsFailed = false;
    final answer = await _repository.prepareCard(widget.billId);
    if (!mounted) {
      return;
    }
    _take(answer);
    final entry = answer.cardEntry;
    if (entry == null) {
      return;
    }
    final fields = ref.read(cardFieldsProvider)(entry.company);
    setState(() {
      if (fields == null) {
        _problem = BillProblem.cardUnavailable;
        return;
      }
      _entry = entry;
      _fields = fields;
    });
  }

  // Steps 3 and 4.
  Future<void> _pay() => _run(() async {
    final fields = _fields;
    if (fields == null) {
      return;
    }
    final String token;
    try {
      token = await fields.tokenize();
    } on CardFieldsException catch (error) {
      // An incomplete card is shown by the company's own fields.
      if (error.unavailable && mounted) {
        setState(() => _cardFieldsFailed = true);
      }
      return;
    }
    await _settle(await _repository.pay(widget.billId, token));
  });

  /// What a payment came to: paid, the bank's step, still being confirmed, or a problem to show.
  Future<void> _settle(BillAnswer answer) async {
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
      return _settle(await _repository.refresh(widget.billId));
    }

    switch (answer.problem) {
      // AF-03: another card; AF-04: the card again, at the next account.
      case BillProblem.declined ||
          BillProblem.cardAccountFailed ||
          BillProblem.cardCurrencyMismatch:
        final problem = answer.problem;
        await _loadCardFields();
        if (mounted && _problem == null) {
          setState(() => _problem = problem);
        }
      case null:
        break;
      default:
        _dropCard();
    }

    if (_page?.state == 'Paid') {
      _dropCard();
    } else if (answer.processing) {
      _dropCard();
      _startPolling();
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(checkoutPollInterval, (_) async {
      final answer = await _repository.refresh(widget.billId);
      if (!mounted || answer.processing) {
        return;
      }
      _poll?.cancel();
      _take(answer);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final page = _page;
    // While it can be paid, paying sits beside the bill; a state that is only its message keeps a column a form wide,
    // the message first and the bill under it.
    final payable =
        page != null &&
        page.state != 'Paid' &&
        page.state != 'Void' &&
        !_processing &&
        page.payable;
    return ResponsivePage(
      kind: PageKind.focused,
      width: payable ? PageWidth.reading : PageWidth.form,
      title: l10n.billPageTitle,
      actions: const [LanguageSwitch()],
      aside: payable ? _Summary(key: _summaryKey, page: page) : null,
      children: [
        const SizedBox(height: BifrostSpace.s24),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (page == null) ...[
          Notice(
            key: const Key('bill-missing'),
            message: _problem == BillProblem.notFound
                ? l10n.billPageNotFound
                : l10n.checkoutUnreachable,
          ),
          if (_problem != BillProblem.notFound) ...[
            const SizedBox(height: BifrostSpace.s24),
            _Primary(
              FilledButton(
                onPressed: _load,
                child: Text(l10n.checkoutTryAgain),
              ),
            ),
          ],
        ] else ...[
          ..._body(l10n, page),
          if (!payable) ...[
            const SizedBox(height: BifrostSpace.s24),
            _Summary(key: _summaryKey, page: page),
          ],
        ],
      ],
    );
  }

  static const _summaryKey = Key('bill-summary');

  List<Widget> _body(AppLocalizations l10n, BillPage page) {
    final language = Localizations.localeOf(context).languageCode;
    switch (page.state) {
      case 'Paid':
        return [
          Notice(
            key: const Key('bill-paid'),
            message: l10n.billPagePaid,
            tone: BifrostTone.success,
          ),
        ];
      case 'Void':
        return [
          Notice(
            key: const Key('bill-void'),
            message: l10n.billPageNoLongerPayable,
          ),
        ];
    }
    if (_processing) {
      return [
        Notice(
          key: const Key('bill-processing'),
          message: l10n.checkoutProcessing,
          tone: BifrostTone.neutral,
          busy: true,
        ),
      ];
    }
    if (!page.payable) {
      return [
        Notice(
          key: const Key('bill-not-overdue'),
          message: l10n.billPageNotOverdue,
          tone: BifrostTone.info,
        ),
      ];
    }

    final (entry, fields) = (_entry, _fields);
    return [
      if (_message(l10n) case final message?) ...[
        Notice(key: const Key('bill-notice'), message: message),
        const SizedBox(height: BifrostSpace.s24),
      ],
      if (entry == null || fields == null) ...[
        if (_problem != BillProblem.cardUnavailable &&
            _problem != BillProblem.cardNotOffered &&
            _problem != BillProblem.sellerCannotTakePayments)
          _Primary(
            FilledButton.icon(
              key: const Key('bill-pay-by-card'),
              onPressed: _busy ? null : _prepareCard,
              icon: const Icon(Icons.credit_card),
              label: Text(l10n.checkoutPayByCard),
            ),
          ),
      ] else ...[
        KeyedSubtree(
          key: ObjectKey(fields),
          child: fields.view(entry, language),
        ),
        const SizedBox(height: BifrostSpace.s24),
        _Primary(
          FilledButton(
            key: const Key('bill-pay'),
            onPressed: _busy ? null : _pay,
            child: Text(
              l10n.checkoutPay(
                formatMoney(entry.amount, entry.currency, language),
              ),
            ),
          ),
        ),
      ],
    ];
  }

  String? _message(AppLocalizations l10n) {
    if (_cardFieldsFailed) {
      return l10n.checkoutCardFieldsUnavailable;
    }
    return switch (_problem) {
      null => null,
      BillProblem.notFound => l10n.billPageNotFound,
      BillProblem.alreadyPaid => l10n.billPagePaid,
      BillProblem.noLongerPayable => l10n.billPageNoLongerPayable,
      BillProblem.notOverdue => l10n.billPageNotOverdue,
      BillProblem.settling => l10n.billPageSettling,
      BillProblem.cardNotOffered => l10n.checkoutCardNotOffered,
      BillProblem.sellerCannotTakePayments => l10n.checkoutSellerSuspended,
      BillProblem.cardAccountFailed => l10n.checkoutCardAccountFailed,
      BillProblem.cardUnavailable => l10n.checkoutCardUnavailable,
      BillProblem.declined => l10n.checkoutDeclined,
      BillProblem.cardCurrencyMismatch => l10n.billPageCardCurrencyMismatch,
      BillProblem.unreachable => l10n.checkoutUnreachable,
    };
  }
}

/// The seller, what the bill is for, when it was due, its lines and its total, on a card: the total its last and
/// strongest line.
class _Summary extends StatelessWidget {
  const _Summary({required this.page, super.key});

  final BillPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final language = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final muted = TextStyle(color: BifrostColors.of(context).muted);
    final (start, end) = (page.periodStart, page.periodEnd);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(BifrostSpace.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.checkoutSoldBy(page.sellerName),
              style: text.labelSmall?.copyWith(color: muted.color),
            ),
            const SizedBox(height: BifrostSpace.s4),
            Text(page.productName, style: text.headlineMedium),
            const SizedBox(height: BifrostSpace.s4),
            if (start != null && end != null)
              Text(
                l10n.billPagePeriod(
                  formatDate(start, locale),
                  formatDate(end, locale),
                ),
                style: muted,
              ),
            Text(
              l10n.customerAreaBillDue(formatDate(page.dueAt, locale)),
              style: muted,
            ),
            const SizedBox(height: BifrostSpace.s12),
            for (final line in page.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: BifrostSpace.s4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        line.quantity > 1
                            ? '${line.description} × ${line.quantity}'
                            : line.description,
                        style: muted,
                      ),
                    ),
                    const SizedBox(width: BifrostSpace.s16),
                    Text(
                      formatMoney(line.amount, page.currency, language),
                      style: muted,
                    ),
                  ],
                ),
              ),
            const Divider(height: BifrostSpace.s24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(l10n.checkoutTotal, style: text.titleMedium),
                ),
                const SizedBox(width: BifrostSpace.s16),
                Text(
                  formatMoney(page.total, page.currency, language),
                  key: const Key('bill-total'),
                  style: text.headlineMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A step's primary button, across its column.
class _Primary extends StatelessWidget {
  const _Primary(this.button);

  final Widget button;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: double.infinity, child: button);
}
