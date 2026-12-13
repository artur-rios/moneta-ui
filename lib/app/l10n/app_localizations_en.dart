// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Moneta';

  @override
  String get tagline => 'Payments for small sellers';

  @override
  String get homeIntro =>
      'Card and Pix payments, subscriptions and invoices, through your own payment accounts.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundBody => 'This address does not lead to any page.';

  @override
  String get goHome => 'Go to the home page';
}
