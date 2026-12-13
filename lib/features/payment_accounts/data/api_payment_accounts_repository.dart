import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/payment_accounts.dart';

final paymentAccountsRepositoryProvider = Provider<PaymentAccountsRepository>(
  (ref) => ApiPaymentAccountsRepository(ref.watch(apiProvider)),
);

/// [PaymentAccountsRepository] over the generated client.
class ApiPaymentAccountsRepository implements PaymentAccountsRepository {
  ApiPaymentAccountsRepository(this._api);

  final api.Api _api;

  @override
  Future<List<PaymentCompany>> companies() async {
    final data = (await _api.paymentCompanies.paymentCompaniesList()).data;
    return [
      for (final company
          in data?.companies ?? <api.PaymentCompanyQueryOutput>[])
        PaymentCompany(
          company: company.company ?? '',
          fields: [
            for (final field
                in company.fields ?? <api.PaymentCredentialFieldQueryOutput>[])
              CredentialField(
                name: field.name ?? '',
                label: field.label ?? field.name ?? '',
                secret: field.secret ?? true,
              ),
          ],
        ),
    ];
  }

  @override
  Future<List<PaymentAccount>> list(String sellerId) async {
    final data = (await _api.paymentAccounts.paymentAccountsList(
      sellerId: sellerId,
    )).data;
    return [
      for (final account in data?.accounts ?? <api.PaymentAccountView>[])
        _account(
          account.id,
          account.company,
          account.methods,
          account.currencies,
          account.credentials,
          account.notificationAddress,
        ),
    ];
  }

  @override
  Future<ConnectResult> connect(
    String sellerId,
    String company,
    Map<String, String> credentials,
  ) async {
    try {
      final data = (await _api.paymentAccounts.paymentAccountsConnect(
        sellerId: sellerId,
        body: api.ConnectPaymentAccountCommand(
          company: company,
          credentials: credentials,
        ),
      )).data;
      return data == null
          ? const ConnectUnavailable()
          : Connected(
              _account(
                data.id,
                data.company,
                data.methods,
                data.currencies,
                data.credentials,
                data.notificationAddress,
              ),
            );
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return failure.errors.isEmpty
          ? const ConnectUnavailable()
          : ConnectRefused(failure.errors.first);
    }
  }

  @override
  Future<ConnectResult> replaceCredentials(
    String sellerId,
    String accountId,
    Map<String, String> credentials,
  ) => _answer(
    () => _api.paymentAccounts.paymentAccountsReplaceCredentials(
      sellerId: sellerId,
      accountId: accountId,
      body: api.ReplacePaymentCredentialsCommand(credentials: credentials),
    ),
  );

  @override
  Future<ConnectResult> remove(String sellerId, String accountId) => _answer(
    () => _api.paymentAccounts.paymentAccountsRemove(
      sellerId: sellerId,
      accountId: accountId,
    ),
  );

  Future<ConnectResult> _answer(
    Future<api.PaymentAccountCommandOutputDataOutput$Response> Function() call,
  ) async {
    try {
      final data = (await call()).data;
      return data == null
          ? const ConnectUnavailable()
          : Connected(
              _account(
                data.id,
                data.company,
                data.methods,
                data.currencies,
                data.credentials,
                data.notificationAddress,
              ),
            );
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return failure.errors.isEmpty
          ? const ConnectUnavailable()
          : ConnectRefused(failure.errors.first);
    }
  }

  @override
  Future<List<PaymentOrder>> orders(String sellerId) async {
    final data = (await _api.paymentOrders.paymentOrdersList(
      sellerId: sellerId,
    )).data;
    return [
      for (final order in data?.orders ?? <api.PaymentOrderView>[])
        PaymentOrder(
          method: order.method?.toJson() ?? '',
          currency: order.currency ?? '',
          accounts: [
            for (final account
                in order.accounts ?? <api.PaymentOrderAccountView>[])
              OrderedAccount(
                id: account.id ?? '',
                company: account.company ?? '',
              ),
          ],
        ),
    ];
  }

  @override
  Future<SaveOrdersResult> saveOrders(
    String sellerId,
    List<PaymentOrder> orders,
  ) async {
    try {
      await _api.paymentOrders.paymentOrdersChange(
        sellerId: sellerId,
        body: api.ChangePaymentOrdersCommand(
          orders: [
            for (final order in orders)
              api.PaymentOrderInput(
                method: api.PaymentMethodKind.fromJson(order.method),
                currency: order.currency,
                accounts: [for (final account in order.accounts) account.id],
              ),
          ],
        ),
      );
      return const OrdersSaved();
    } on Object catch (error) {
      final failure = ApiFailure.from(error);
      return failure.errors.isEmpty
          ? const OrdersUnavailable()
          : OrdersRefused(failure.errors.join('\n'));
    }
  }

  static PaymentAccount _account(
    String? id,
    String? company,
    List<api.PaymentMethodKind>? methods,
    List<String>? currencies,
    List<api.PaymentCredentialHint>? credentials,
    String? notificationAddress,
  ) => PaymentAccount(
    id: id ?? '',
    company: company ?? '',
    methods: [
      for (final method in methods ?? <api.PaymentMethodKind>[])
        method.toJson(),
    ],
    currencies: currencies ?? const [],
    credentials: [
      for (final hint in credentials ?? <api.PaymentCredentialHint>[])
        CredentialHint(
          name: hint.name ?? '',
          label: hint.label ?? hint.name ?? '',
          secret: hint.secret ?? true,
          shown: hint.shown ?? '',
        ),
    ],
    notificationAddress: notificationAddress ?? '',
  );
}
