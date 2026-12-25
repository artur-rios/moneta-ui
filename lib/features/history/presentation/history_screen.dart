import 'dart:async';
import 'dart:convert';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/dates.dart';
import '../../reports/domain/reports.dart';
import '../../reports/presentation/reports_screen.dart' show formatDay;
import '../data/api_history_repository.dart';
import '../domain/history.dart';

final historyProvider = FutureProvider.autoDispose
    .family<History, ({String sellerId, HistoryFilter filter})>(
      (ref, ask) =>
          ref.watch(historyRepositoryProvider).list(ask.sellerId, ask.filter),
    );

/// A kind of record, as members read it.
String changeKindLabel(AppLocalizations l10n, String kind) => switch (kind) {
  'PaymentAccount' => l10n.historyKindPaymentAccount,
  'Member' => l10n.historyKindMember,
  'Product' => l10n.historyKindProduct,
  'Price' => l10n.historyKindPrice,
  'Coupon' => l10n.historyKindCoupon,
  'Subscription' => l10n.historyKindSubscription,
  'Refund' => l10n.historyKindRefund,
  'ManualPixPayment' => l10n.historyKindManualPixPayment,
  'Integration' => l10n.historyKindIntegration,
  'Settings' => l10n.historyKindSettings,
  'SellerState' => l10n.historyKindSellerState,
  _ => kind,
};

/// JSON values, indented to read; the text as it came when it is not JSON.
String _pretty(String json) {
  try {
    return const JsonEncoder.withIndent('  ').convert(jsonDecode(json));
  } on FormatException {
    return json;
  }
}

/// UC-44: every member reviews who changed what in the seller, and when, filtered by kind, member and period.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  HistoryFilter _filter = const HistoryFilter();

  /// The people seen in the history, so the member filter keeps them once it narrows the list.
  final Map<String, String> _people = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final history = ref.watch(
      historyProvider((sellerId: widget.sellerId, filter: _filter)),
    );
    String who(HistoryEntry entry) =>
        entry.actorName ?? entry.actorEmail ?? l10n.historyActorUnknown;
    if (history case AsyncData(:final value)) {
      for (final entry in value.entries) {
        _people[entry.actor] = who(entry);
      }
    }
    final period = _filter.period;
    final now = DateTime.now();

    return ResponsivePage(
      title: l10n.historyTitle,
      width: PageWidth.list,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DropdownButton<String?>(
              key: const Key('history-kind'),
              value: _filter.kind,
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(l10n.historyAllKinds),
                ),
                for (final kind in changeRecordKinds)
                  DropdownMenuItem(
                    value: kind,
                    child: Text(changeKindLabel(l10n, kind)),
                  ),
              ],
              onChanged: (kind) => setState(
                () => _filter = HistoryFilter(
                  kind: kind,
                  member: _filter.member,
                  period: _filter.period,
                ),
              ),
            ),
            DropdownButton<String?>(
              key: const Key('history-member'),
              value: _filter.member,
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(l10n.historyEveryone),
                ),
                for (final person in _people.entries)
                  DropdownMenuItem(
                    value: person.key,
                    child: Text(person.value),
                  ),
              ],
              onChanged: (member) => setState(
                () => _filter = HistoryFilter(
                  kind: _filter.kind,
                  member: member,
                  period: _filter.period,
                ),
              ),
            ),
            OutlinedButton.icon(
              key: const Key('history-period'),
              icon: const Icon(Icons.date_range),
              onPressed: () => unawaited(() async {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(now.year - 10),
                  lastDate: now,
                );
                if (picked != null) {
                  setState(
                    () => _filter = HistoryFilter(
                      kind: _filter.kind,
                      member: _filter.member,
                      period: ReportPeriod(
                        DateTime.utc(
                          picked.start.year,
                          picked.start.month,
                          picked.start.day,
                        ),
                        DateTime.utc(
                          picked.end.year,
                          picked.end.month,
                          picked.end.day,
                        ),
                      ),
                    ),
                  );
                }
              }()),
              label: Text(
                period == null
                    ? l10n.historyAnyTime
                    : l10n.reportPeriod(
                        formatDay(period.from, locale),
                        formatDay(period.to, locale),
                      ),
              ),
            ),
            if (period != null)
              TextButton(
                key: const Key('history-period-clear'),
                onPressed: () => setState(
                  () => _filter = HistoryFilter(
                    kind: _filter.kind,
                    member: _filter.member,
                  ),
                ),
                child: Text(l10n.historyAnyTime),
              ),
          ],
        ),
        const SizedBox(height: 16),
        switch (history) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.entries.isEmpty) Text(l10n.historyEmpty),
              for (final entry in value.entries)
                ExpansionTile(
                  key: Key(
                    'history-${entry.recordId}-${entry.at.toIso8601String()}',
                  ),
                  title: Text(
                    '${changeKindLabel(l10n, entry.kind)} · ${who(entry)}',
                  ),
                  subtitle: Text(formatDateTime(entry.at, locale)),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  // On the keyline, as the page's other lines are.
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.symmetric(
                    vertical: BifrostSpace.s16,
                  ),
                  children: [
                    Text(l10n.historyBefore, style: text.titleSmall),
                    SelectableText(
                      entry.before == null ? '—' : _pretty(entry.before!),
                    ),
                    const SizedBox(height: 8),
                    Text(l10n.historyAfter, style: text.titleSmall),
                    SelectableText(
                      entry.after == null ? '—' : _pretty(entry.after!),
                    ),
                  ],
                ),
              if (value.more) ...[
                const SizedBox(height: 8),
                Text(l10n.historyMore),
              ],
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}
