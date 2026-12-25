import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../shared/countries.dart';
import '../../../shared/layout/page_layout.dart';
import '../../../shared/session/customer_session_controller.dart';
import '../data/api_customer_area_repository.dart';
import '../domain/customer_records.dart';

/// UC-39 step 3: the session's customer's billing details as stored.
final customerDetailsProvider = FutureProvider.autoDispose<CustomerDetails>((
  ref,
) {
  ref.watch(customerSessionProvider);
  return ref.watch(customerAreaRepositoryProvider).details();
});

/// UC-39 step 3 (FR-CA-06): the customer corrects their name, billing country and CPF or CNPJ. A field the API
/// refuses says why (AF-02); the currency of their subscriptions stays (AF-04).
class CustomerDetailsForm extends ConsumerWidget {
  const CustomerDetailsForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(customerDetailsProvider)) {
        AsyncData(:final value) => _DetailsFields(details: value),
        AsyncError() => Text(AppLocalizations.of(context).requestUnavailable),
        _ => const Center(child: CircularProgressIndicator()),
      };
}

class _DetailsFields extends ConsumerStatefulWidget {
  const _DetailsFields({required this.details});

  final CustomerDetails details;

  @override
  ConsumerState<_DetailsFields> createState() => _DetailsFieldsState();
}

class _DetailsFieldsState extends ConsumerState<_DetailsFields> {
  late final _name = TextEditingController(text: widget.details.name);
  late final _taxNumber = TextEditingController(text: widget.details.taxNumber);
  late String? _country = widget.details.billingCountry.isEmpty
      ? null
      : widget.details.billingCountry;
  bool _saving = false;
  DetailsProblem? _problem;

  @override
  void dispose() {
    _name.dispose();
    _taxNumber.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _problem = null;
    });
    final taxNumber = _taxNumber.text.trim();
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .saveDetails(
          name: _name.text.trim(),
          billingCountry: _country ?? '',
          taxNumber: taxNumber.isEmpty ? null : taxNumber,
        );
    if (!mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = false;
      _problem = outcome is DetailsRefused ? outcome.problem : null;
    });
    switch (outcome) {
      case DetailsSaved():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.customerDetailsSaved)));
      case DetailsUnavailable():
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.requestUnavailable)));
      case DetailsRefused():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    String? error(DetailsProblem problem, String message) =>
        _problem == problem ? message : null;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('customer-details-name'),
            controller: _name,
            autofillHints: const [AutofillHints.name],
            decoration: InputDecoration(
              labelText: l10n.checkoutName,
              errorText: error(DetailsProblem.name, l10n.checkoutNameInvalid),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('customer-details-country'),
            initialValue: _country,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.checkoutCountry,
              helperText: l10n.customerAreaCurrencyNote,
              helperMaxLines: helperLines,
              errorText: error(
                DetailsProblem.country,
                l10n.checkoutCountryInvalid,
              ),
            ),
            items: [
              for (final country in countriesIn(language))
                DropdownMenuItem(
                  value: country.code,
                  child: Text(country.name),
                ),
            ],
            onChanged: (code) => setState(() => _country = code),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('customer-details-tax-number'),
            controller: _taxNumber,
            decoration: InputDecoration(
              labelText: l10n.checkoutTaxNumber,
              errorText:
                  error(
                    DetailsProblem.taxNumberMissing,
                    l10n.checkoutTaxNumberMissing,
                  ) ??
                  error(
                    DetailsProblem.taxNumberInvalid,
                    l10n.checkoutTaxNumberInvalid,
                  ),
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton(
              key: const Key('customer-details-save'),
              onPressed: _saving ? null : _save,
              child: Text(l10n.save),
            ),
          ),
        ],
      ),
    );
  }
}
