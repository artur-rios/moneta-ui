import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/leave.dart';
import '../../../shared/session/customer_session.dart';
import '../../../shared/session/customer_session_controller.dart';

/// The customer area's address.
const customerAreaPath = '/customer-area';

/// The customer area (UC-37 step 5): the customer's seller, a greeting, and a link back to the app's return address
/// when the session link gave one (FR-CA-07). Without a session, it says the session has ended.
class CustomerAreaScreen extends ConsumerWidget {
  const CustomerAreaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final session = ref.watch(customerSessionProvider);

    if (session == null) {
      return ResponsivePage(
        children: [
          Text(
            l10n.customerAreaNoSession,
            key: const Key('customer-area-no-session'),
            style: text.titleMedium,
          ),
        ],
      );
    }

    final returnUrl = Uri.tryParse(session.returnUrl ?? '');

    return ResponsivePage(
      children: [
        Text(session.sellerName, style: text.headlineSmall),
        const SizedBox(height: 8),
        Text(_greeting(l10n, session), style: text.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.customerAreaIntro(session.sellerName)),
        if (returnUrl != null && returnUrl.hasScheme) ...[
          const SizedBox(height: 24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const Key('customer-area-back'),
              icon: const Icon(Icons.arrow_back),
              label: Text(l10n.customerAreaBack(session.sellerName)),
              onPressed: () => unawaited(ref.read(leaveProvider)(returnUrl)),
            ),
          ),
        ],
      ],
    );
  }

  static String _greeting(AppLocalizations l10n, CustomerSession session) {
    final name = session.customerName ?? session.customerEmail;
    return name == null || name.isEmpty
        ? l10n.customerAreaHello
        : l10n.customerAreaGreeting(name);
  }
}
