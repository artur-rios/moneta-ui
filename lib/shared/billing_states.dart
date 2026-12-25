import 'package:bifrost_ui/bifrost_ui.dart';

import '../app/l10n/app_localizations.dart';

/// A subscription's state as people read it.
String subscriptionStateLabel(AppLocalizations l10n, String state) =>
    switch (state) {
      'Trialing' => l10n.subscriptionTrialing,
      'Active' => l10n.subscriptionActive,
      'PastDue' => l10n.subscriptionPastDue,
      'Suspended' => l10n.subscriptionSuspended,
      'Canceled' => l10n.subscriptionCanceled,
      _ => state,
    };

/// The tone a subscription's state is shown in: in force, on trial, behind on payment (still retried, the customer
/// can still pay), stopped for it, ended.
BifrostTone subscriptionStateTone(String state) => switch (state) {
  'Active' => BifrostTone.success,
  'Trialing' => BifrostTone.info,
  'PastDue' => BifrostTone.warning,
  'Suspended' => BifrostTone.error,
  _ => BifrostTone.neutral,
};

/// A bill's state as people read it.
String billStateLabel(AppLocalizations l10n, String state) => switch (state) {
  'Open' => l10n.billOpen,
  'Paid' => l10n.billPaid,
  'Void' => l10n.billVoid,
  _ => state,
};

/// The tone a bill's state is shown in: paid, waiting for payment, voided.
BifrostTone billStateTone(String state) => switch (state) {
  'Paid' => BifrostTone.success,
  'Open' => BifrostTone.info,
  _ => BifrostTone.neutral,
};

/// A payment's state as people read it.
String paymentStateLabel(AppLocalizations l10n, String state) =>
    switch (state) {
      'Pending' => l10n.paymentPending,
      'Succeeded' => l10n.paymentSucceeded,
      'Failed' => l10n.paymentFailed,
      _ => state,
    };

/// A refund's state as people read it.
String refundStateLabel(AppLocalizations l10n, String state) => switch (state) {
  'Pending' => l10n.refundPending,
  'Succeeded' => l10n.refundSucceeded,
  'Failed' => l10n.refundFailed,
  _ => state,
};
