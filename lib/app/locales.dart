import 'package:flutter/widgets.dart';

/// The languages Moneta speaks (IR-16): Portuguese (Brazil) for any Portuguese browser, English for everything else.
abstract final class MonetaLocales {
  static const Locale english = Locale('en');
  static const Locale brazilianPortuguese = Locale('pt', 'BR');

  static const List<Locale> supported = [english, brazilianPortuguese];

  static Locale resolve(List<Locale>? preferred, Iterable<Locale> supported) {
    for (final locale in preferred ?? const <Locale>[]) {
      if (locale.languageCode == 'pt') {
        return brazilianPortuguese;
      }
      if (locale.languageCode == 'en') {
        return english;
      }
    }
    return english;
  }
}
