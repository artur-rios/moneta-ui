import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Leaves the app for [address] in the same tab, such as an app's return address (FR-CK-27). Overridden in tests.
final leaveProvider = Provider<Future<void> Function(Uri address)>(
  (ref) =>
      (address) => launchUrl(address, webOnlyWindowName: '_self'),
);
