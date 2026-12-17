import '../../app/l10n/app_localizations.dart';

/// [message], one of the identity service's refusals of a name or a password (FR-AU-14, FR-AU-16), in the page's
/// language. The service answers in English; the ones it is known to send are translated, and any other passes
/// through as it was written, rather than be hidden.
String localizedFieldMessage(AppLocalizations l10n, String message) =>
    switch (message) {
      'Name is required.' => l10n.accountNameRequired,
      'Name must be at most 200 characters.' => l10n.accountNameTooLong,
      'Password is required.' => l10n.accountPasswordRequired,
      'Password must be at least 8 characters.' => l10n.accountPasswordTooShort,
      _ => message,
    };

/// [messages] for one field, one per line, or null when there are none.
String? localizedFieldMessages(AppLocalizations l10n, List<String>? messages) =>
    messages == null || messages.isEmpty
    ? null
    : messages
          .map((message) => localizedFieldMessage(l10n, message))
          .join('\n');
