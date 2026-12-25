import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/session/customer_session_controller.dart';
import '../../../shared/widgets/notice.dart';
import '../../checkout/domain/checkout.dart';
import '../../checkout/presentation/card_fields.dart';
import '../data/api_customer_area_repository.dart';
import '../domain/card_setup.dart';
import '../domain/customer_records.dart';
import '../domain/session_opening.dart';
import 'card_text.dart';
import 'customer_area_screen.dart';

/// UC-31 steps 1, 2 and 5: the customer types a card for one of their subscriptions into the payment company's own
/// fields, and it is saved as the company's token, after their bank's step when it asks for one (AF-09).
class AddCardScreen extends ConsumerStatefulWidget {
  const AddCardScreen({required this.subscriptionId, super.key});

  final String subscriptionId;

  @override
  ConsumerState<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends ConsumerState<AddCardScreen> {
  String? _setupId;
  CustomerMethod? _saved;
  bool _loading = true;
  bool _busy = false;
  bool _processing = false;
  bool _cardFieldsFailed = false;
  CardSetupProblem? _problem;
  CardEntry? _entry;
  CardFields? _fields;

  CustomerAreaRepository get _repository =>
      ref.read(customerAreaRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  @override
  void dispose() {
    _fields?.dispose();
    super.dispose();
  }

  // Steps 1 and 2.
  Future<void> _start() async {
    final answer = await _repository.startCardSetup(widget.subscriptionId);
    if (!mounted) {
      return;
    }
    _setupId = answer.setupId;
    setState(() => _loading = false);
    _show(answer);
  }

  void _dropCard() {
    _fields?.dispose();
    _fields = null;
    _entry = null;
  }

  /// Takes the API's answer: the card fields to show, the card saved, or the problem.
  void _show(CardSetupAnswer answer) {
    final entry = answer.cardEntry;
    final fields = entry == null
        ? null
        : ref.read(cardFieldsProvider)(entry.company);
    setState(() {
      _setupId = answer.setupId ?? _setupId;
      _problem = answer.problem;
      _processing = answer.processing;
      _saved = answer.saved ?? _saved;
      if (entry != null) {
        _dropCard();
        if (fields == null) {
          _problem = CardSetupProblem.cardUnavailable;
        } else {
          _entry = entry;
          _fields = fields;
        }
      }
      if (_saved != null) {
        _dropCard();
      }
    });
    if (answer.problem == CardSetupProblem.sessionEnded) {
      unawaited(ref.read(customerSessionProvider.notifier).end());
    }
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

  /// AF-01: the card fields again, from the next account.
  Future<void> _reload() async {
    final setupId = _setupId;
    if (setupId == null) {
      return;
    }
    final problem = _problem;
    final answer = await _repository.prepareSetupCard(setupId);
    if (!mounted) {
      return;
    }
    _show(answer);
    if (_problem == null) {
      setState(() => _problem = problem);
    }
  }

  // Step 5.
  Future<void> _save() => _run(() async {
    final (setupId, fields) = (_setupId, _fields);
    if (setupId == null || fields == null) {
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
    await _settle(await _repository.saveCard(setupId, token));
  });

  Future<void> _settle(CardSetupAnswer answer) async {
    if (!mounted) {
      return;
    }
    if (answer.customerAction case final action?) {
      try {
        await _fields?.handleCustomerAction(action);
      } on CardFieldsException {
        // The outcome is read back all the same.
      }
      return _settle(await _repository.refreshCardSetup(_setupId!));
    }
    _show(answer);
    switch (answer.problem) {
      // AF-02, AF-08: another card; AF-01: the card again, at the next account.
      case CardSetupProblem.declined ||
          CardSetupProblem.cardAccountFailed ||
          CardSetupProblem.cardCurrencyMismatch:
        await _reload();
      case null:
        if (answer.processing) {
          _dropCard();
        }
      default:
        _dropCard();
    }
  }

  void _back() {
    ref
      ..invalidate(customerSubscriptionsProvider)
      ..invalidate(customerMethodsProvider);
    final router = GoRouter.of(context);
    router.canPop() ? router.pop() : router.go(customerAreaPath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final (entry, fields, saved) = (_entry, _fields, _saved);
    return ResponsivePage(
      kind: PageKind.focused,
      width: PageWidth.form,
      title: l10n.addCardTitle,
      children: [
        const SizedBox(height: BifrostSpace.s24),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (saved != null)
          Notice(
            key: const Key('add-card-saved'),
            message: l10n.addCardSaved(cardText(l10n, saved)),
            tone: BifrostTone.success,
          )
        else if (_processing)
          Notice(
            key: const Key('add-card-processing'),
            message: l10n.addCardProcessing,
            tone: BifrostTone.info,
          )
        else ...[
          if (_message(l10n) case final message?) ...[
            Notice(key: const Key('add-card-notice'), message: message),
            const SizedBox(height: BifrostSpace.s24),
          ],
          if (entry != null && fields != null) ...[
            Text(l10n.addCardIntro),
            const SizedBox(height: BifrostSpace.s24),
            KeyedSubtree(
              key: ObjectKey(fields),
              child: fields.view(entry, language),
            ),
            const SizedBox(height: BifrostSpace.s24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('add-card-save'),
                onPressed: _busy ? null : _save,
                child: Text(l10n.addCardSave),
              ),
            ),
          ],
        ],
        const SizedBox(height: BifrostSpace.s16),
        Center(
          child: TextButton(
            key: const Key('add-card-back'),
            onPressed: _back,
            child: Text(l10n.addCardBack),
          ),
        ),
      ],
    );
  }

  String? _message(AppLocalizations l10n) {
    if (_cardFieldsFailed) {
      return l10n.checkoutCardFieldsUnavailable;
    }
    return switch (_problem) {
      null => null,
      CardSetupProblem.notFound => l10n.addCardNotFound,
      CardSetupProblem.canceled => l10n.addCardCanceled,
      CardSetupProblem.cardNotOffered => l10n.checkoutCardNotOffered,
      CardSetupProblem.cardAccountFailed => l10n.checkoutCardAccountFailed,
      CardSetupProblem.cardUnavailable => l10n.checkoutCardUnavailable,
      CardSetupProblem.declined => l10n.checkoutDeclined,
      CardSetupProblem.cardCurrencyMismatch => l10n.addCardCurrencyMismatch,
      CardSetupProblem.alreadySaved => l10n.addCardAlreadySaved,
      CardSetupProblem.sessionEnded => l10n.customerAreaNoSession,
      CardSetupProblem.unreachable => l10n.requestUnavailable,
    };
  }
}
