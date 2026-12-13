/// A seller's payment accounts (UC-08), and the repository the presentation reaches the API through.
library;

/// A credential an account was connected with, as it may be shown: a secret's last four characters at most.
class CredentialHint {
  const CredentialHint({
    required this.name,
    required this.label,
    required this.secret,
    required this.shown,
  });

  final String name;
  final String label;
  final bool secret;
  final String shown;
}

/// A seller's account at a payment company.
class PaymentAccount {
  const PaymentAccount({
    required this.id,
    required this.company,
    required this.methods,
    required this.currencies,
    required this.credentials,
    required this.notificationAddress,
  });

  final String id;

  /// The company's identifier, such as `stripe`.
  final String company;

  /// `Card`, and `Pix` in a later release.
  final List<String> methods;
  final List<String> currencies;
  final List<CredentialHint> credentials;

  /// Where the company sends its notifications, to register there (FR-PA-06).
  final String notificationAddress;
}

/// A credential a company asks for.
class CredentialField {
  const CredentialField({
    required this.name,
    required this.label,
    required this.secret,
  });

  final String name;
  final String label;
  final bool secret;
}

/// A company Moneta can connect accounts at, and what it asks for.
class PaymentCompany {
  const PaymentCompany({required this.company, required this.fields});

  final String company;
  final List<CredentialField> fields;
}

/// Connecting an account.
sealed class ConnectResult {
  const ConnectResult();
}

final class Connected extends ConnectResult {
  const Connected(this.account);

  final PaymentAccount account;
}

/// The API refused it; [message] says why, as the API wrote it.
final class ConnectRefused extends ConnectResult {
  const ConnectRefused(this.message);

  final String message;
}

/// The API answered nothing usable.
final class ConnectUnavailable extends ConnectResult {
  const ConnectUnavailable();
}

/// An account's place in a payment order.
class OrderedAccount {
  const OrderedAccount({required this.id, required this.company});

  final String id;
  final String company;
}

/// A payment order (UC-09): the accounts a method and currency's checkouts use, first to last.
class PaymentOrder {
  const PaymentOrder({
    required this.method,
    required this.currency,
    required this.accounts,
  });

  final String method;
  final String currency;
  final List<OrderedAccount> accounts;

  PaymentOrder withAccounts(List<OrderedAccount> accounts) =>
      PaymentOrder(method: method, currency: currency, accounts: accounts);
}

/// Saving the payment orders.
sealed class SaveOrdersResult {
  const SaveOrdersResult();
}

final class OrdersSaved extends SaveOrdersResult {
  const OrdersSaved();
}

/// The API refused them; [message] says why, as the API wrote it.
final class OrdersRefused extends SaveOrdersResult {
  const OrdersRefused(this.message);

  final String message;
}

final class OrdersUnavailable extends SaveOrdersResult {
  const OrdersUnavailable();
}

/// `/api/payment-companies`, `/api/sellers/{sellerId}/payment-accounts` and `/api/sellers/{sellerId}/payment-orders`.
abstract interface class PaymentAccountsRepository {
  Future<List<PaymentCompany>> companies();

  Future<List<PaymentAccount>> list(String sellerId);

  Future<ConnectResult> connect(
    String sellerId,
    String company,
    Map<String, String> credentials,
  );

  Future<List<PaymentOrder>> orders(String sellerId);

  Future<SaveOrdersResult> saveOrders(
    String sellerId,
    List<PaymentOrder> orders,
  );

  /// UC-10: [Connected] with the account as replaced.
  Future<ConnectResult> replaceCredentials(
    String sellerId,
    String accountId,
    Map<String, String> credentials,
  );

  /// UC-10: [Connected] with the account as removed.
  Future<ConnectResult> remove(String sellerId, String accountId);
}
