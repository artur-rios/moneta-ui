import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/dates.dart';
import '../../../shared/leave.dart';
import '../../../shared/money.dart';
import '../data/api_disputes_repository.dart';
import '../domain/disputes.dart';

final disputesProvider = FutureProvider.autoDispose.family<Disputes, String>(
  (ref, sellerId) => ref.watch(disputesRepositoryProvider).list(sellerId),
);

/// A dispute's state, as members read it.
String disputeStateLabel(AppLocalizations l10n, String state) =>
    switch (state) {
      'Open' => l10n.disputeStateOpen,
      'Won' => l10n.disputeStateWon,
      'Lost' => l10n.disputeStateLost,
      _ => state,
    };

/// The tone a dispute's state is shown in: one awaiting an answer needs one, won, lost.
BifrostTone disputeStateTone(String state) => switch (state) {
  'Open' => BifrostTone.warning,
  'Won' => BifrostTone.success,
  'Lost' => BifrostTone.error,
  _ => BifrostTone.neutral,
};

/// UC-35 step 5: every member sees the seller's disputes and answers each at its payment company (FR-RF-13).
class DisputesScreen extends ConsumerWidget {
  const DisputesScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final disputes = ref.watch(disputesProvider(sellerId));

    return ResponsivePage(
      title: l10n.disputesTitle,
      width: PageWidth.list,
      children: [
        Text(l10n.disputesIntro),
        const SizedBox(height: 16),
        switch (disputes) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.disputes.isEmpty) Text(l10n.disputesEmpty),
              for (final (index, dispute) in value.disputes.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                Card(
                  key: Key('dispute-${dispute.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.disputeSummary(
                            dispute.customerEmail ??
                                dispute.customerName ??
                                l10n.disputeCustomerUnknown,
                            formatMoney(
                              dispute.amount,
                              dispute.currency,
                              locale,
                            ),
                          ),
                          style: text.titleMedium,
                        ),
                        const SizedBox(height: BifrostSpace.s8),
                        BifrostStatusPill(
                          label: disputeStateLabel(l10n, dispute.state),
                          tone: disputeStateTone(dispute.state),
                        ),
                        const SizedBox(height: BifrostSpace.s8),
                        Text(
                          l10n.disputeOpenedOn(
                            formatDate(dispute.openedAt, locale),
                          ),
                        ),
                        if (dispute.answerBy case final by?
                            when dispute.state == 'Open')
                          Text(l10n.disputeAnswerBy(formatDate(by, locale))),
                        if (dispute.state == 'Open') ...[
                          const SizedBox(height: 8),
                          if (dispute.companyUrl case final url?)
                            FilledButton.icon(
                              key: Key('dispute-answer-${dispute.id}'),
                              icon: const Icon(Icons.open_in_new),
                              onPressed: () => unawaited(
                                ref.read(openExternalProvider)(Uri.parse(url)),
                              ),
                              label: Text(l10n.disputeAnswer),
                            )
                          else
                            Text(l10n.disputeNoLink),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              if (value.more) ...[
                const SizedBox(height: 8),
                Text(l10n.disputesMore),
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
