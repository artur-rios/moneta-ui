import '../../app/l10n/app_localizations.dart';
import 'sellers.dart';

/// "Owner", "Admin" or "Viewer" in the app's language.
String roleName(AppLocalizations l10n, SellerRole role) => switch (role) {
  SellerRole.owner => l10n.roleOwner,
  SellerRole.admin => l10n.roleAdmin,
  SellerRole.viewer => l10n.roleViewer,
};
