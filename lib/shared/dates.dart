import 'package:intl/intl.dart';

/// [instant], which the API sends in UTC, as a date in the browser's time zone, written the [locale]'s way:
/// `09/03/2026` in Portuguese, `3/9/2026` in English.
String formatDate(DateTime instant, String locale) =>
    DateFormat.yMd(locale).format(instant.toLocal());

/// [instant] as a date and time in the browser's time zone, written the [locale]'s way.
String formatDateTime(DateTime instant, String locale) =>
    DateFormat.yMd(locale).add_Hm().format(instant.toLocal());
