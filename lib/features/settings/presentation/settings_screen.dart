import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/countries.dart';
import '../../../shared/layout/page_layout.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/notice.dart';
import '../../customer_area/presentation/customer_sign_in_screen.dart';
import '../data/api_settings_repository.dart';
import '../domain/settings.dart';

/// The settings a link reads (UC-07 step 1).
final sellerSettingsProvider = FutureProvider.autoDispose
    .family<SellerSettings, String>(
      (ref, sellerId) => ref.watch(settingsRepositoryProvider).read(sellerId),
    );

/// A seller's settings (UC-07): every member reads them; an Owner or Admin of an active seller changes and saves
/// them (AF-01, AF-06).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canChange =
        membership != null &&
        membership.role != SellerRole.viewer &&
        membership.active;

    return ResponsivePage(
      title: l10n.settingsTitle,
      subtitle: membership?.name,
      children: [
        if (membership != null && !membership.active)
          Notice(message: l10n.sellerSuspendedReadOnly)
        else if (membership != null && !canChange)
          Text(l10n.settingsReadOnly),
        const SizedBox(height: 16),
        switch (ref.watch(sellerSettingsProvider(sellerId))) {
          AsyncData(:final value) => _SettingsForm(
            sellerId: sellerId,
            settings: value,
            canChange: canChange,
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
        // UC-38 step 1: where the seller's customers ask for a sign-in link.
        const SizedBox(height: 32),
        Text(l10n.settingsCustomerSignIn, style: text.titleMedium),
        const SizedBox(height: 8),
        Text(l10n.settingsCustomerSignInHelp),
        const SizedBox(height: 8),
        SelectableText(
          Uri.base.resolve(customerSignInPath(sellerId)).toString(),
          key: const Key('settings-customer-sign-in'),
        ),
      ],
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({
    required this.sellerId,
    required this.settings,
    required this.canChange,
  });

  final String sellerId;
  final SellerSettings settings;
  final bool canChange;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.settings.name);
  late final _taxNumber = TextEditingController(
    text: widget.settings.taxNumber ?? '',
  );
  late final _suspensionDays = TextEditingController(
    text: '${widget.settings.suspensionDays}',
  );
  late final _retentionYears = TextEditingController(
    text: '${widget.settings.retentionYears}',
  );
  late String _country = widget.settings.country;
  late bool _couponCodes = widget.settings.customerCouponCodes;
  Map<SettingsField, SettingsFieldProblem> _problems = const {};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _taxNumber.dispose();
    _suspensionDays.dispose();
    _retentionYears.dispose();
    super.dispose();
  }

  String? _message(AppLocalizations l10n, SettingsField field) =>
      switch (_problems[field]) {
        null => null,
        SettingsFieldProblem.required => l10n.fieldRequired,
        SettingsFieldProblem.tooLong =>
          field == SettingsField.taxNumber
              ? l10n.settingsTaxNumberTooLong
              : l10n.fieldTooLong,
        SettingsFieldProblem.unknown => l10n.countryUnknown,
        SettingsFieldProblem.invalid => l10n.settingsTaxNumberInvalid,
        SettingsFieldProblem.outOfRange =>
          field == SettingsField.suspensionDays
              ? l10n.settingsSuspensionRange
              : l10n.settingsRetentionRange,
      };

  static String? _range(String? value, int min, int max, String message) {
    final number = int.tryParse((value ?? '').trim());
    return number == null || number < min || number > max ? message : null;
  }

  Future<void> _save() async {
    setState(() => _problems = const {});
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await ref
        .read(settingsRepositoryProvider)
        .save(
          widget.sellerId,
          SellerSettings(
            name: _name.text,
            country: _country,
            taxNumber: _taxNumber.text,
            suspensionDays: int.parse(_suspensionDays.text.trim()),
            retentionYears: int.parse(_retentionYears.text.trim()),
            customerCouponCodes: _couponCodes,
            invoicesOn: widget.settings.invoicesOn,
          ),
        );
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    switch (outcome) {
      case SettingsSaved(:final settings):
        _taxNumber.text = settings.taxNumber ?? '';
        // The seller's name may have changed: the lists that show it are read again.
        ref.invalidate(mySellersProvider);
        messenger.showSnackBar(SnackBar(content: Text(l10n.settingsSaved)));
      case SettingsInvalid(:final fields):
        setState(() => _problems = fields);
        _form.currentState?.validate();
      case SettingsNeedTaxNumber():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.settingsTaxNumberNeeded)),
        );
      case SettingsUnavailable():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.requestUnavailable)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final enabled = widget.canChange;
    final digits = [FilteringTextInputFormatter.digitsOnly];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('settings-name'),
              controller: _name,
              enabled: enabled,
              decoration: InputDecoration(labelText: l10n.sellerNameLabel),
              validator: (value) {
                final name = (value ?? '').trim();
                if (name.isEmpty) {
                  return l10n.fieldRequired;
                }
                return name.length > 100
                    ? l10n.fieldTooLong
                    : _message(l10n, SettingsField.name);
              },
            ),
            const SizedBox(height: 16),
            FormField<String>(
              validator: (_) => _message(l10n, SettingsField.country),
              builder: (field) => DropdownMenu<String>(
                key: const Key('settings-country'),
                label: Text(l10n.sellerCountryLabel),
                enabled: enabled,
                expandedInsets: EdgeInsets.zero,
                enableFilter: true,
                requestFocusOnTap: true,
                menuHeight: 320,
                initialSelection: _country,
                errorText: field.errorText,
                onSelected: (code) {
                  if (code != null) {
                    setState(() => _country = code);
                  }
                },
                dropdownMenuEntries: [
                  for (final country in countriesIn(locale.languageCode))
                    DropdownMenuEntry(value: country.code, label: country.name),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('settings-tax-number'),
              controller: _taxNumber,
              enabled: enabled,
              decoration: InputDecoration(
                labelText: l10n.settingsTaxNumberLabel,
              ),
              validator: (_) => _message(l10n, SettingsField.taxNumber),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('settings-suspension-days'),
              controller: _suspensionDays,
              enabled: enabled,
              keyboardType: TextInputType.number,
              inputFormatters: digits,
              decoration: InputDecoration(
                labelText: l10n.settingsSuspensionLabel,
                helperText: l10n.settingsSuspensionHelp,
                helperMaxLines: helperLines,
              ),
              validator: (value) =>
                  _range(value, 1, 90, l10n.settingsSuspensionRange) ??
                  _message(l10n, SettingsField.suspensionDays),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('settings-retention-years'),
              controller: _retentionYears,
              enabled: enabled,
              keyboardType: TextInputType.number,
              inputFormatters: digits,
              decoration: InputDecoration(
                labelText: l10n.settingsRetentionLabel,
                helperText: l10n.settingsRetentionHelp,
                helperMaxLines: helperLines,
              ),
              validator: (value) =>
                  _range(value, 5, 100, l10n.settingsRetentionRange) ??
                  _message(l10n, SettingsField.retentionYears),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('settings-coupon-codes'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsCouponCodes),
              value: _couponCodes,
              onChanged: enabled
                  ? (value) => setState(() => _couponCodes = value)
                  : null,
            ),
            if (enabled) ...[
              const SizedBox(height: 24),
              // Across the form in a phone's width, as a form's one primary button is.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: windowClassOf(context) == BifrostWindowClass.compact
                      ? double.infinity
                      : null,
                  child: FilledButton(
                    key: const Key('settings-save'),
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.save),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
