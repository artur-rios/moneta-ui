/// A seller's manual Pix (UC-11), and the repository the presentation reaches the API through.
library;

/// Whether manual Pix is on, and the key, name and city it has, which it keeps while off. A seller that never turned
/// it on is off, with none of the three.
class ManualPix {
  const ManualPix({
    required this.on,
    this.pixKey,
    this.receiverName,
    this.receiverCity,
  });

  /// What a Pix QR code carries of the receiver's name and city, and so what the API takes.
  static const receiverNameMaxLength = 25;
  static const receiverCityMaxLength = 15;

  final bool on;

  /// As the API keeps it: without punctuation, an email or a random key in lower case.
  final String? pixKey;
  final String? receiverName;
  final String? receiverCity;
}

/// The fields the API can refuse.
enum ManualPixField { pixKey, receiverName, receiverCity }

/// Why a field was refused.
enum ManualPixFieldProblem { required, invalid, tooLong }

/// Turning manual Pix on or off.
sealed class ManualPixChange {
  const ManualPixChange();
}

/// Done: the setting as the API keeps it now.
final class ManualPixChanged extends ManualPixChange {
  const ManualPixChanged(this.manualPix);

  final ManualPix manualPix;
}

/// The API refused fields (AF-02).
final class ManualPixInvalid extends ManualPixChange {
  const ManualPixInvalid(this.fields);

  final Map<ManualPixField, ManualPixFieldProblem> fields;
}

final class ManualPixUnavailable extends ManualPixChange {
  const ManualPixUnavailable();
}

/// `/api/sellers/{sellerId}/manual-pix` (UC-11).
abstract interface class ManualPixRepository {
  Future<ManualPix> read(String sellerId);

  /// Turns it on, or changes the key, the name and the city while it is on.
  Future<ManualPixChange> turnOn(
    String sellerId, {
    required String pixKey,
    required String receiverName,
    required String receiverCity,
  });

  Future<ManualPixChange> turnOff(String sellerId);
}
