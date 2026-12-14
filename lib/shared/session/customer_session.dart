import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// A customer's session in the customer area (UC-37, UC-38): opened once from a session link, limited to that
/// customer's records (FR-AU-12). The API ends it after 30 minutes without a request (FR-AU-11), so it carries no
/// expiry of its own: a refused token ends it.
class CustomerSession {
  const CustomerSession({
    required this.token,
    required this.customerId,
    required this.customerName,
    required this.customerEmail,
    required this.sellerId,
    required this.sellerName,
    required this.returnUrl,
  });

  factory CustomerSession.fromJson(Map<String, Object?> json) =>
      CustomerSession(
        token: json['token']! as String,
        customerId: json['customerId']! as String,
        customerName: json['customerName'] as String?,
        customerEmail: json['customerEmail'] as String?,
        sellerId: json['sellerId']! as String,
        sellerName: json['sellerName']! as String,
        returnUrl: json['returnUrl'] as String?,
      );

  final String token;
  final String customerId;
  final String? customerName;
  final String? customerEmail;
  final String sellerId;
  final String sellerName;

  /// The app's address the area links back to (FR-CA-07), when the link gave one.
  final String? returnUrl;

  Map<String, Object?> toJson() => <String, Object?>{
    'token': token,
    'customerId': customerId,
    'customerName': customerName,
    'customerEmail': customerEmail,
    'sellerId': sellerId,
    'sellerName': sellerName,
    'returnUrl': returnUrl,
  };
}

/// Where the customer session is kept between visits.
abstract interface class CustomerSessionStore {
  Future<CustomerSession?> read();

  Future<void> write(CustomerSession session);

  Future<void> clear();
}

/// The customer session in flutter_secure_storage, apart from a member's session.
class SecureCustomerSessionStore implements CustomerSessionStore {
  const SecureCustomerSessionStore([
    this._storage = const FlutterSecureStorage(),
  ]);

  static const _key = 'moneta.customer-session';

  final FlutterSecureStorage _storage;

  @override
  Future<CustomerSession?> read() async {
    try {
      final raw = await _storage.read(key: _key);
      return raw == null
          ? null
          : CustomerSession.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      // Unreadable, or written by another version: as good as none.
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(CustomerSession session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
