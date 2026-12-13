import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/session/sellers.dart';
import '../data/api_payment_accounts_repository.dart';
import '../domain/payment_accounts.dart';
import 'payment_accounts_screen.dart';

/// The API's refusals the page words itself; any other (a credential the company's package finds malformed) is shown
/// as the API wrote it.
String connectRefusal(
  AppLocalizations l10n,
  String message,
) => switch (message) {
  'This seller already has an account at this company. Replace its credentials instead.' =>
    l10n.connectCompanyTaken,
  'The company rejected these credentials.' => l10n.connectRejected,
  "These are live credentials. Outside production, connect the company's sandbox or test account." =>
    l10n.connectLiveOutsideProduction,
  "These are sandbox or test credentials. In production, connect the company's live account." =>
    l10n.connectSandboxInProduction,
  'Moneta cannot take payments through this account: it takes no cards in BRL or USD.' =>
    l10n.connectNothingToServe,
  'The company could not be reached. Try again later.' =>
    l10n.connectCompanyUnavailable,
  _ => message,
};

/// UC-08 steps 2 to 7: the credentials a company asks for, secrets hidden as they are typed, sent once each is filled.
class ConnectPaymentAccountScreen extends ConsumerStatefulWidget {
  const ConnectPaymentAccountScreen({
    required this.sellerId,
    required this.company,
    super.key,
  });

  final String sellerId;
  final String company;

  @override
  ConsumerState<ConnectPaymentAccountScreen> createState() =>
      _ConnectPaymentAccountScreenState();
}

class _ConnectPaymentAccountScreenState
    extends ConsumerState<ConnectPaymentAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{};
  String? _problem;
  bool _sending = false;

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  TextEditingController _field(String name) =>
      _fields.putIfAbsent(name, TextEditingController.new);

  Future<void> _connect(PaymentCompany company) async {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _sending = true;
      _problem = null;
    });
    final l10n = AppLocalizations.of(context);
    final result = await ref.read(paymentAccountsRepositoryProvider).connect(
      widget.sellerId,
      company.company,
      {
        for (final field in company.fields)
          field.name: _field(field.name).text.trim(),
      },
    );
    if (!mounted) {
      return;
    }
    switch (result) {
      case Connected():
        ref.invalidate(paymentAccountsProvider(widget.sellerId));
        context.go('/sellers/${widget.sellerId}/payment-accounts');
      case ConnectRefused(:final message):
        setState(() => _problem = connectRefusal(l10n, message));
      case ConnectUnavailable():
        setState(() => _problem = l10n.requestUnavailable);
    }
    if (mounted) {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == widget.sellerId).firstOrNull,
      _ => null,
    };
    final company = switch (ref.watch(paymentCompaniesProvider)) {
      AsyncData(:final value) =>
        value.where((c) => c.company == widget.company).firstOrNull,
      _ => null,
    };

    return ResponsivePage(
      children: [
        Text(
          l10n.connectTitle(companyName(widget.company)),
          style: text.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(l10n.connectSecretsNote),
        const SizedBox(height: 16),
        if (membership != null && !canManagePaymentAccounts(membership))
          Text(l10n.paymentAccountsReadOnly)
        else if (company == null)
          const Center(child: CircularProgressIndicator())
        else
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final field in company.fields) ...[
                  TextFormField(
                    key: Key('credential-${field.name}'),
                    controller: _field(field.name),
                    obscureText: field.secret,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(labelText: field.label),
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? l10n.fieldRequired
                        : null,
                  ),
                  const SizedBox(height: 12),
                ],
                if (_problem case final problem?) ...[
                  Text(
                    problem,
                    style: text.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => context.go(
                        '/sellers/${widget.sellerId}/payment-accounts',
                      ),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      key: const Key('connect-submit'),
                      onPressed: _sending
                          ? null
                          : () => unawaited(_connect(company)),
                      child: Text(l10n.connect),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
