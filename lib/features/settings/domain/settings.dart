/// A seller's settings (UC-07), and the repository the presentation reaches the API through.
library;

class SellerSettings {
  const SellerSettings({
    required this.name,
    required this.country,
    required this.taxNumber,
    required this.suspensionDays,
    required this.retentionYears,
    required this.customerCouponCodes,
    this.invoicesOn = false,
  });

  final String name;

  /// ISO 3166-1 alpha-2.
  final String country;
  final String? taxNumber;
  final int suspensionDays;
  final int retentionYears;
  final bool customerCouponCodes;

  /// Whether the seller issues invoices, which UC-12 turns on and off.
  final bool invoicesOn;
}

/// The fields the API can refuse.
enum SettingsField { name, country, taxNumber, suspensionDays, retentionYears }

/// Why a field was refused.
enum SettingsFieldProblem { required, tooLong, unknown, invalid, outOfRange }

/// Saving the settings.
sealed class SettingsSave {
  const SettingsSave();
}

final class SettingsSaved extends SettingsSave {
  const SettingsSaved(this.settings);

  final SellerSettings settings;
}

/// The API refused fields (AF-02, AF-04, AF-05).
final class SettingsInvalid extends SettingsSave {
  const SettingsInvalid(this.fields);

  final Map<SettingsField, SettingsFieldProblem> fields;
}

/// The tax number cannot be cleared while invoices are on (AF-03).
final class SettingsNeedTaxNumber extends SettingsSave {
  const SettingsNeedTaxNumber();
}

final class SettingsUnavailable extends SettingsSave {
  const SettingsUnavailable();
}

/// `/api/sellers/{sellerId}/settings` (UC-07).
abstract interface class SettingsRepository {
  Future<SellerSettings> read(String sellerId);

  Future<SettingsSave> save(String sellerId, SellerSettings settings);
}
