import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => ApiSettingsRepository(ref.watch(apiProvider)),
);

/// [SettingsRepository] over the generated client.
class ApiSettingsRepository implements SettingsRepository {
  ApiSettingsRepository(this._api);

  /// The API's field messages (Moneta's SellerSettingsMessages).
  static const _fields = <String, (SettingsField, SettingsFieldProblem)>{
    'Name is required.': (SettingsField.name, SettingsFieldProblem.required),
    'Name must be at most 100 characters.': (
      SettingsField.name,
      SettingsFieldProblem.tooLong,
    ),
    'Country is required.': (
      SettingsField.country,
      SettingsFieldProblem.required,
    ),
    'Country must be an ISO 3166-1 alpha-2 code.': (
      SettingsField.country,
      SettingsFieldProblem.unknown,
    ),
    'Tax number must be a valid CNPJ or CPF.': (
      SettingsField.taxNumber,
      SettingsFieldProblem.invalid,
    ),
    'Tax number must be at most 32 characters.': (
      SettingsField.taxNumber,
      SettingsFieldProblem.tooLong,
    ),
    'Suspension period is required.': (
      SettingsField.suspensionDays,
      SettingsFieldProblem.required,
    ),
    'Suspension period must be between 1 and 90 days.': (
      SettingsField.suspensionDays,
      SettingsFieldProblem.outOfRange,
    ),
    'Retention period is required.': (
      SettingsField.retentionYears,
      SettingsFieldProblem.required,
    ),
    'Retention period must be at least 5 years.': (
      SettingsField.retentionYears,
      SettingsFieldProblem.outOfRange,
    ),
    'Retention period must be at most 100 years.': (
      SettingsField.retentionYears,
      SettingsFieldProblem.outOfRange,
    ),
  };
  static const _needTaxNumber =
      'Turn invoices off before clearing the tax number.';

  final api.Api _api;

  @override
  Future<SellerSettings> read(String sellerId) async {
    final data = (await _api.sellerSettings.sellerSettingsGet(
      sellerId: sellerId,
    )).data;
    return SellerSettings(
      name: data?.name ?? '',
      country: data?.country ?? '',
      taxNumber: data?.taxNumber,
      suspensionDays: data?.suspensionDays ?? 30,
      retentionYears: data?.retentionYears ?? 5,
      customerCouponCodes: data?.customerCouponCodes ?? false,
      invoicesOn: data?.invoicesOn ?? false,
    );
  }

  @override
  Future<SettingsSave> save(String sellerId, SellerSettings settings) async {
    try {
      final data = (await _api.sellerSettings.sellerSettingsUpdate(
        sellerId: sellerId,
        body: api.UpdateSellerSettingsCommand(
          name: settings.name.trim(),
          country: settings.country,
          taxNumber: (settings.taxNumber ?? '').trim().isEmpty
              ? null
              : settings.taxNumber!.trim(),
          suspensionDays: settings.suspensionDays,
          retentionYears: settings.retentionYears,
          customerCouponCodes: settings.customerCouponCodes,
        ),
      )).data;
      return SettingsSaved(
        SellerSettings(
          name: data?.name ?? settings.name,
          country: data?.country ?? settings.country,
          taxNumber: data?.taxNumber,
          suspensionDays: data?.suspensionDays ?? settings.suspensionDays,
          retentionYears: data?.retentionYears ?? settings.retentionYears,
          customerCouponCodes:
              data?.customerCouponCodes ?? settings.customerCouponCodes,
          invoicesOn: data?.invoicesOn ?? settings.invoicesOn,
        ),
      );
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      if (failure.has(_needTaxNumber)) {
        return const SettingsNeedTaxNumber();
      }
      final fields = {
        for (final message in failure.errors)
          if (_fields[message] case (final field, final problem))
            field: problem,
      };
      return fields.isEmpty
          ? const SettingsUnavailable()
          : SettingsInvalid(fields);
    }
  }
}
