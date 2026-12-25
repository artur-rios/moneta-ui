import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/billing_states.dart';
import '../../../shared/dates.dart';
import '../../../shared/money.dart';
import '../../../shared/widgets/state_heading.dart';
import '../data/api_reports_repository.dart';
import '../domain/reports.dart';

final chargedReportProvider = FutureProvider.autoDispose
    .family<
      ChargedReport,
      ({String sellerId, ReportPeriod? period, ReportGrouping by})
    >(
      (ref, ask) => ref
          .watch(reportsRepositoryProvider)
          .charged(ask.sellerId, ask.period, ask.by),
    );

final failuresReportProvider = FutureProvider.autoDispose
    .family<FailuresReport, ({String sellerId, ReportPeriod? period})>(
      (ref, ask) => ref
          .watch(reportsRepositoryProvider)
          .failures(ask.sellerId, ask.period),
    );

final dueReportProvider = FutureProvider.autoDispose
    .family<DueReport, ({String sellerId, ReportPeriod? period})>(
      (ref, ask) =>
          ref.watch(reportsRepositoryProvider).due(ask.sellerId, ask.period),
    );

/// A day the API sent (UTC midnight), written the [locale]'s way without moving it into the browser's time zone.
String formatDay(DateTime day, String locale) =>
    DateFormat.yMd(locale).format(day);

/// UC-43: every member sees the seller's money: what came in, what failed, and what is due in a period they pick.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportPeriod? _history;
  ReportPeriod? _due;
  ReportGrouping _by = ReportGrouping.day;

  Future<ReportPeriod?> _pick(
    ReportPeriod? current,
    DateTime first,
    DateTime last,
  ) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange: current == null
          ? null
          : DateTimeRange(start: current.from, end: current.to),
    );
    return picked == null
        ? null
        : ReportPeriod(
            DateTime.utc(
              picked.start.year,
              picked.start.month,
              picked.start.day,
            ),
            DateTime.utc(picked.end.year, picked.end.month, picked.end.day),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final sellerId = widget.sellerId;
    final charged = ref.watch(
      chargedReportProvider((sellerId: sellerId, period: _history, by: _by)),
    );
    final failures = ref.watch(
      failuresReportProvider((sellerId: sellerId, period: _history)),
    );
    final due = ref.watch(
      dueReportProvider((sellerId: sellerId, period: _due)),
    );
    String money(int amount, String currency) =>
        formatMoney(amount, currency, locale);
    String who(String? customer) => customer ?? l10n.customerErased;
    void open(String customerId) =>
        context.go('/sellers/$sellerId/customers/$customerId');
    final now = DateTime.now();

    return ResponsivePage(
      title: l10n.reportsTitle,
      width: PageWidth.list,
      children: [
        Text(l10n.reportCharged, style: text.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<ReportGrouping>(
              segments: [
                ButtonSegment(
                  value: ReportGrouping.day,
                  label: Text(
                    l10n.reportByDay,
                    key: const Key('report-by-day'),
                  ),
                ),
                ButtonSegment(
                  value: ReportGrouping.month,
                  label: Text(
                    l10n.reportByMonth,
                    key: const Key('report-by-month'),
                  ),
                ),
              ],
              selected: {_by},
              onSelectionChanged: (chosen) =>
                  setState(() => _by = chosen.single),
            ),
            if (charged case AsyncData(:final value))
              OutlinedButton.icon(
                key: const Key('report-history-period'),
                icon: const Icon(Icons.date_range),
                onPressed: () => unawaited(() async {
                  final picked = await _pick(
                    value.period,
                    DateTime(now.year - 10),
                    now,
                  );
                  if (picked != null) {
                    setState(() => _history = picked);
                  }
                }()),
                label: Text(
                  l10n.reportPeriod(
                    formatDay(value.period.from, locale),
                    formatDay(value.period.to, locale),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        switch (charged) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.currencies.isEmpty) Text(l10n.reportNothingCharged),
              for (final (index, figures) in value.currencies.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                Card(
                  key: Key('report-charged-${figures.currency}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${figures.currency} · ${l10n.reportChargedTotals(money(figures.charged, figures.currency), money(figures.refunded, figures.currency), money(figures.kept, figures.currency))}',
                          style: text.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        for (final line in figures.lines)
                          Text(
                            '${_by == ReportGrouping.month ? DateFormat.yMMM(locale).format(line.period) : formatDay(line.period, locale)}: '
                            '${l10n.reportChargedTotals(money(line.charged, figures.currency), money(line.refunded, figures.currency), money(line.kept, figures.currency))}',
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
        const SizedBox(height: 24),
        Text(l10n.reportFailures, style: text.titleLarge),
        const SizedBox(height: 8),
        switch (failures) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.reportFailedPayments, style: text.titleSmall),
              if (value.failedPayments.isEmpty)
                Text(l10n.reportNoFailedPayments),
              for (final payment in value.failedPayments)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(who(payment.customer)),
                  subtitle: Text(
                    [
                      formatDate(payment.createdAt, locale),
                      money(payment.amount, payment.currency),
                      payment.declined
                          ? l10n.reportDeclined
                          : l10n.reportCompanyFailed,
                    ].join(' · '),
                  ),
                  onTap: () => open(payment.customerId),
                ),
              const SizedBox(height: 8),
              Text(l10n.reportTroubled, style: text.titleSmall),
              if (value.subscriptions.isEmpty) Text(l10n.reportNoTroubled),
              for (final subscription in value.subscriptions)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  key: Key('report-troubled-${subscription.subscriptionId}'),
                  title: Text(who(subscription.customer)),
                  subtitle: StateHeading(
                    text: subscription.product,
                    state: subscriptionStateLabel(l10n, subscription.state),
                    tone: subscriptionStateTone(subscription.state),
                  ),
                  onTap: () => open(subscription.customerId),
                ),
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
        const SizedBox(height: 24),
        Text(l10n.reportDue, style: text.titleLarge),
        const SizedBox(height: 8),
        switch (due) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  key: const Key('report-due-period'),
                  icon: const Icon(Icons.date_range),
                  onPressed: () => unawaited(() async {
                    final picked = await _pick(
                      value.period,
                      DateTime(now.year - 1),
                      DateTime(now.year + 2),
                    );
                    if (picked != null) {
                      setState(() => _due = picked);
                    }
                  }()),
                  label: Text(
                    l10n.reportPeriod(
                      formatDay(value.period.from, locale),
                      formatDay(value.period.to, locale),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (value.currencies.isEmpty) Text(l10n.reportNothingDue),
              for (final figures in value.currencies)
                Text(
                  '${figures.currency} · ${l10n.reportDueTotals(money(figures.openBills, figures.currency), money(figures.renewals, figures.currency), money(figures.total, figures.currency))}',
                  key: Key('report-due-${figures.currency}'),
                  style: text.titleSmall,
                ),
              for (final bill in value.bills)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(who(bill.customer)),
                  subtitle: Text(
                    [
                      l10n.reportOpenBill,
                      formatDate(bill.at, locale),
                      money(bill.amount, bill.currency),
                    ].join(' · '),
                  ),
                  onTap: () => open(bill.customerId),
                ),
              for (final renewal in value.renewals)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(who(renewal.customer)),
                  subtitle: Text(
                    [
                      l10n.reportRenewal(renewal.product ?? ''),
                      formatDate(renewal.at, locale),
                      money(renewal.amount, renewal.currency),
                    ].join(' · '),
                  ),
                  onTap: () => open(renewal.customerId),
                ),
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}
