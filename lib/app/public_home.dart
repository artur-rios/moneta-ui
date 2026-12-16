import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/leave.dart';

/// Loads the public home page (`/`, IR-28) in place of the app, as a link to it would: it is static HTML that nginx
/// serves, not one of the app's screens, so the router cannot show it.
void openPublicHome(WidgetRef ref) =>
    unawaited(ref.read(leaveProvider)(Uri.base.resolve('/')));

/// What the app shows where a signed-out visitor needs the public home page: nothing, while it loads that page, once.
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
      if (mounted) {
        openPublicHome(ref);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
