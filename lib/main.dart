import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  // Path addresses (/checkout/…), not fragments: the links in emails and the payment companies' returns use them.
  usePathUrlStrategy();
  runApp(const ProviderScope(child: MonetaApp()));
}
