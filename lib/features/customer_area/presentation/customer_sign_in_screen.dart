import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../data/api_customer_area_repository.dart';
import '../domain/session_opening.dart';

/// The seller's customer area sign-in page (UC-38 step 1).
String customerSignInPath(String sellerId) =>
    '/customer-area/sign-in/$sellerId';

final _address = RegExp(r'^[^@\s<>]+@[^@\s<>]+\.[^@\s<>]+$');

/// UC-38: a customer who comes straight to Moneta types their email and is told, whether or not it is known, that a
/// link is on its way (step 2, AF-01). An address that is not one is asked again (AF-03).
class CustomerSignInScreen extends ConsumerStatefulWidget {
  const CustomerSignInScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  ConsumerState<CustomerSignInScreen> createState() =>
      _CustomerSignInScreenState();
}

class _CustomerSignInScreenState extends ConsumerState<CustomerSignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sending = false;
  LinkRequestOutcome? _outcome;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _sending = true);
    final outcome = await ref
        .read(customerAreaRepositoryProvider)
        .requestLink(widget.sellerId, _email.text.trim());
    if (mounted) {
      setState(() {
        _sending = false;
        _outcome = outcome;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return ResponsivePage(
      kind: PageKind.focused,
      width: PageWidth.form,
      title: l10n.customerSignInTitle,
      children: [
        const SizedBox(height: 8),
        Text(l10n.customerSignInIntro, style: text.bodyLarge),
        const SizedBox(height: 24),
        Form(
          key: _form,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: TextFormField(
                  key: const Key('customer-sign-in-email'),
                  controller: _email,
                  decoration: InputDecoration(labelText: l10n.emailLabel),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: (value) => _address.hasMatch((value ?? '').trim())
                      ? null
                      : l10n.customerSignInEmailInvalid,
                  onFieldSubmitted: (_) => _send(),
                ),
              ),
              FilledButton(
                key: const Key('customer-sign-in-send'),
                onPressed: _sending ? null : _send,
                child: Text(l10n.customerSignInSend),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (_outcome case final outcome?)
          Text(
            switch (outcome) {
              LinkRequestOutcome.sent => l10n.customerSignInSent,
              LinkRequestOutcome.invalidEmail =>
                l10n.customerSignInEmailInvalid,
              LinkRequestOutcome.tooMany => l10n.customerSignInTooMany,
              LinkRequestOutcome.unavailable => l10n.requestUnavailable,
            },
            key: Key(
              outcome == LinkRequestOutcome.sent
                  ? 'customer-sign-in-sent'
                  : 'customer-sign-in-problem',
            ),
            style: text.titleMedium,
          ),
      ],
    );
  }
}
