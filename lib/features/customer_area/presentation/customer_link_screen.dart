import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/session/customer_session_controller.dart';
import '../data/api_customer_area_repository.dart';
import '../domain/session_opening.dart';
import 'customer_area_screen.dart';
import 'customer_sign_in_screen.dart';

/// A session link's page (UC-37 step 4, UC-38): it opens the customer's session once, then replaces itself with the
/// customer area, so the used link's address does not stay in the browser's history. A link that no longer works
/// offers to email another when it names its seller (UC-38 AF-02).
class CustomerLinkScreen extends ConsumerStatefulWidget {
  const CustomerLinkScreen({required this.token, this.sellerId, super.key});

  final String token;

  /// The seller the link was made for, from its `seller` query parameter.
  final String? sellerId;

  @override
  ConsumerState<CustomerLinkScreen> createState() => _CustomerLinkScreenState();
}

class _CustomerLinkScreenState extends ConsumerState<CustomerLinkScreen> {
  SessionOpening? _outcome;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .openSession(widget.token);
    if (!mounted) {
      return;
    }
    if (outcome case SessionOpened(:final session)) {
      await ref.read(customerSessionProvider.notifier).grant(session);
      if (mounted) {
        context.go(customerAreaPath);
      }
      return;
    }
    setState(() => _outcome = outcome);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return ResponsivePage(
      kind: PageKind.focused,
      width: PageWidth.form,
      children: [
        switch (_outcome) {
          LinkRefused() => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.customerLinkRefused,
                key: const Key('customer-link-refused'),
                style: text.titleMedium,
              ),
              if (widget.sellerId case final sellerId?) ...[
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('customer-link-new'),
                  onPressed: () => context.go(customerSignInPath(sellerId)),
                  child: Text(l10n.customerLinkNew),
                ),
              ],
            ],
          ),
          OpeningUnavailable() => Text(
            l10n.requestUnavailable,
            key: const Key('customer-link-unavailable'),
            style: text.titleMedium,
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}
