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

/// A bill's state as people read it.
String billStateLabel(AppLocalizations l10n, String state) => switch (state) {
  'Open' => l10n.billOpen,
  'Paid' => l10n.billPaid,
  'Void' => l10n.billVoid,
  _ => state,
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
