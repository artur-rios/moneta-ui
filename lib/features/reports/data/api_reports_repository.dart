import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moneta_api_client/api.dart' as api;

import '../../../shared/api.dart';
import '../domain/reports.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => ApiReportsRepository(ref.watch(apiProvider)),
);

/// [ReportsRepository] over the generated client.
class ApiReportsRepository implements ReportsRepository {
  ApiReportsRepository(this._api);

  final api.Api _api;

  static final _epoch = DateTime.utc(1970);

  /// `yyyy-MM-dd`, as the API takes days.
  static String day(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime _date(String? text) =>
      text == null ? _epoch : DateTime.parse('${text}T00:00:00Z');

  static ReportPeriod _period(String? from, String? to) =>
      ReportPeriod(_date(from), _date(to));

  static String? _who(String? name, String? email) => name ?? email;

  @override
  Future<ChargedReport> charged(
    String sellerId,
    ReportPeriod? period,
    ReportGrouping by,
  ) async {
    final report = (await _api.sellerReports.sellerReportsCharged(
      sellerId: sellerId,
      from: period == null ? null : day(period.from),
      to: period == null ? null : day(period.to),
      by: by == ReportGrouping.month
          ? api.ReportGrouping.month
          : api.ReportGrouping.day,
    )).data;
    return ChargedReport(
      period: _period(report?.from, report?.to),
      currencies: [
        for (final currency
            in report?.currencies ?? const <api.ChargedCurrency>[])
          ChargedFigures(
            currency: currency.currency ?? '',
            charged: currency.charged ?? 0,
            refunded: currency.refunded ?? 0,
            kept: currency.kept ?? 0,
            lines: [
              for (final row in currency.rows ?? const <api.ChargedRow>[])
                ChargedLine(
                  period: _date(row.period),
                  charged: row.charged ?? 0,
                  refunded: row.refunded ?? 0,
                  kept: row.kept ?? 0,
                ),
            ],
          ),
      ],
    );
  }

  @override
  Future<FailuresReport> failures(String sellerId, ReportPeriod? period) async {
    final report = (await _api.sellerReports.sellerReportsFailures(
      sellerId: sellerId,
      from: period == null ? null : day(period.from),
      to: period == null ? null : day(period.to),
    )).data;
    return FailuresReport(
      failedPayments: [
        for (final row
            in report?.failedPayments ?? const <api.FailedPaymentRow>[])
          FailedPaymentLine(
            customerId: row.customerId ?? '',
            customer: _who(row.customerName, row.customerEmail),
            currency: row.currency ?? '',
            amount: row.amount ?? 0,
            declined: row.failureKind?.toJson() == 'Decline',
            createdAt: row.createdAt ?? _epoch,
          ),
      ],
      subscriptions: [
        for (final row
            in report?.subscriptions ?? const <api.TroubledSubscriptionRow>[])
          TroubledSubscriptionLine(
            subscriptionId: row.subscriptionId ?? '',
            customerId: row.customerId ?? '',
            customer: _who(row.customerName, row.customerEmail),
            product: row.productName ?? '',
            state: row.state?.toJson() ?? '',
          ),
      ],
    );
  }

  @override
  Future<DueReport> due(String sellerId, ReportPeriod? period) async {
    final report = (await _api.sellerReports.sellerReportsDue(
      sellerId: sellerId,
      from: period == null ? null : day(period.from),
      to: period == null ? null : day(period.to),
    )).data;
    return DueReport(
      period: _period(report?.from, report?.to),
      currencies: [
        for (final currency in report?.currencies ?? const <api.DueCurrency>[])
          DueFigures(
            currency: currency.currency ?? '',
            openBills: currency.openBills ?? 0,
            renewals: currency.renewals ?? 0,
            total: currency.total ?? 0,
          ),
      ],
      bills: [
        for (final row in report?.bills ?? const <api.DueBillRow>[])
          DueLine(
            customerId: row.customerId ?? '',
            customer: _who(row.customerName, row.customerEmail),
            currency: row.currency ?? '',
            amount: row.total ?? 0,
            at: row.dueAt ?? _epoch,
          ),
      ],
      renewals: [
        for (final row in report?.renewals ?? const <api.DueRenewalRow>[])
          DueLine(
            customerId: row.customerId ?? '',
            customer: _who(row.customerName, row.customerEmail),
            product: row.productName,
            currency: row.currency ?? '',
            amount: row.amount ?? 0,
            at: row.renewsAt ?? _epoch,
          ),
      ],
    );
  }
}
