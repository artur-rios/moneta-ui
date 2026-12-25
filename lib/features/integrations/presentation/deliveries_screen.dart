import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/layout/page_layout.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/state_heading.dart';
import '../data/api_integrations_repository.dart';
import '../domain/integrations.dart';
import 'integrations_screen.dart';

/// An integration's latest deliveries, newest first.
final deliveriesProvider = FutureProvider.autoDispose
    .family<List<Delivery>, ({String sellerId, String integrationId})>(
      (ref, ids) => ref
          .watch(integrationsRepositoryProvider)
          .deliveries(ids.sellerId, ids.integrationId),
    );

/// Where [delivery] stands.
String deliveryStateLabel(AppLocalizations l10n, Delivery delivery) =>
    switch (delivery.state) {
      'Delivered' => l10n.deliveryDelivered,
      'GivenUp' => l10n.deliveryGivenUp,
      _ when delivery.attempts == 0 => l10n.deliveryWaiting,
      _ => l10n.deliveryRetrying,
    };

/// The tone [delivery]'s state is shown in: delivered, given up, retrying after a failed attempt, waiting for its
/// first.
BifrostTone deliveryStateTone(Delivery delivery) => switch (delivery.state) {
  'Delivered' => BifrostTone.success,
  'GivenUp' => BifrostTone.error,
  _ when delivery.attempts == 0 => BifrostTone.info,
  _ => BifrostTone.warning,
};

/// One line for [delivery], after its state: its attempts, the last answer and when, and its next attempt.
String deliveryLine(AppLocalizations l10n, String locale, Delivery delivery) {
  final time = DateFormat.yMMMd(locale).add_Hm();
  return [
    l10n.deliveryAttempts(delivery.attempts),
    if (delivery.attempts > 0)
      switch (delivery.lastStatusCode) {
        final code? => l10n.deliveryStatus(code),
        null => l10n.deliveryNoAnswer,
      },
    time.format((delivery.lastAttemptAt ?? delivery.createdAt).toLocal()),
    if (delivery.nextAttemptAt case final next?)
      l10n.deliveryNext(time.format(next.toLocal())),
  ].join(' · ');
}

/// UC-15 step 6: an integration's deliveries, for every member; an Owner or Admin of an active seller resends an event.
class DeliveriesScreen extends ConsumerWidget {
  const DeliveriesScreen({
    required this.sellerId,
    required this.integrationId,
    super.key,
  });

  final String sellerId;
  final String integrationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canManage = canManageIntegrations(membership);
    final name = switch (ref.watch(integrationsProvider(sellerId))) {
      AsyncData(:final value) =>
        value.where((i) => i.id == integrationId).firstOrNull?.name,
      _ => null,
    };
    final ids = (sellerId: sellerId, integrationId: integrationId);
    final deliveries = ref.watch(deliveriesProvider(ids));

    final compact = windowClassOf(context) == BifrostWindowClass.compact;
    Widget resend(Delivery delivery) => TextButton(
      key: Key('resend-${delivery.id}'),
      onPressed: () => unawaited(_resend(context, ref, delivery)),
      child: Text(l10n.resendEvent),
    );

    return ResponsivePage(
      title: l10n.deliveriesTitle,
      subtitle: name,
      width: PageWidth.list,
      children: [
        switch (deliveries) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.isEmpty) Text(l10n.deliveriesNone),
              for (final (index, delivery) in value.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                Card(
                  child: ListTile(
                    title: StateHeading(
                      text: delivery.eventType,
                      state: deliveryStateLabel(l10n, delivery),
                      tone: deliveryStateTone(delivery),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: BifrostSpace.s4),
                        Text(deliveryLine(l10n, locale, delivery)),
                        // Under the text in a phone's width, where beside it the action would crush it.
                        if (canManage && compact)
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: resend(delivery),
                          ),
                      ],
                    ),
                    trailing: canManage && !compact ? resend(delivery) : null,
                  ),
                ),
              ],
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }

  /// UC-15 step 6: delivered again, with the event's same identifier (AF-02).
  Future<void> _resend(
    BuildContext context,
    WidgetRef ref,
    Delivery delivery,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(integrationsRepositoryProvider)
        .resend(sellerId, integrationId, delivery.eventId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          IntegrationSaved() => l10n.eventQueued,
          IntegrationRefused(:final message) => message,
          IntegrationUnavailable() => l10n.requestUnavailable,
        }),
      ),
    );
    ref.invalidate(
      deliveriesProvider((sellerId: sellerId, integrationId: integrationId)),
    );
  }
}
