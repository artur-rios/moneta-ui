import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/leave.dart';
import 'router.dart';

/// Loads the public home page (`/`, IR-28) in place of the app, as a link to it would: it is static HTML that nginx
/// serves, not one of the app's screens, so the router cannot show it.
void openPublicHome(WidgetRef ref) =>
    unawaited(ref.read(leaveProvider)(Uri.base.resolve('/')));

/// The address the app was loaded at, captured at startup (`main.dart`). In the image nginx answers `/` with the public
/// home page, so the app is never loaded there; when it is, no public page is served (`flutter run`), and loading `/`
/// again would only load the app again.
final launchAddressProvider = Provider<Uri>((ref) => Uri.base);

/// What the app shows where a signed-out visitor needs the public home page: nothing, while it loads that page, once.
/// Where no public page is served (the app was loaded at `/`), it opens sign-in instead.
class PublicHomeLoader extends ConsumerStatefulWidget {
  const PublicHomeLoader({super.key});

  @override
  ConsumerState<PublicHomeLoader> createState() => _PublicHomeLoaderState();
}

class _PublicHomeLoaderState extends ConsumerState<PublicHomeLoader> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (ref.read(launchAddressProvider).path == '/') {
        context.go(signInPath);
      } else {
        openPublicHome(ref);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
