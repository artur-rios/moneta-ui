import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/layout/page_layout.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/notice.dart';
import '../data/api_manual_pix_repository.dart';
import '../domain/manual_pix.dart';
import 'payment_accounts_screen.dart';

/// A seller's manual Pix, as the page reads it when it opens (UC-11 step 1).
final manualPixProvider = FutureProvider.autoDispose.family<ManualPix, String>(
  (ref, sellerId) => ref.watch(manualPixRepositoryProvider).read(sellerId),
);

/// UC-11: the last-resort Pix, paid to the seller's own key and confirmed by hand. Every member reads whether it is
/// on and the key, name and city it has; an Owner of an active seller turns it on, changes them and turns it off
/// (AF-01, AF-04).
class ManualPixScreen extends ConsumerWidget {
  const ManualPixScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canManage = canManagePaymentAccounts(membership);

    return ResponsivePage(
      title: l10n.manualPixTitle,
      subtitle: membership?.name,
      children: [
        Text(l10n.manualPixIntro),
        if (membership != null && !membership.active) ...[
          // Apart from the line above it, as a box is.
          const SizedBox(height: 12),
          Notice(message: l10n.sellerSuspendedReadOnly),
        ] else if (membership != null && !canManage) ...[
          const SizedBox(height: 8),
          Text(l10n.manualPixReadOnly),
        ],
        const SizedBox(height: 16),
        switch (ref.watch(manualPixProvider(sellerId))) {
          AsyncData(:final value) => _ManualPixForm(
            sellerId: sellerId,
            manualPix: value,
            canManage: canManage,
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}

class _ManualPixForm extends ConsumerStatefulWidget {
  const _ManualPixForm({
    required this.sellerId,
    required this.manualPix,
    required this.canManage,
  });

  final String sellerId;
  final ManualPix manualPix;
  final bool canManage;

  @override
  ConsumerState<_ManualPixForm> createState() => _ManualPixFormState();
}

class _ManualPixFormState extends ConsumerState<_ManualPixForm> {
  final _form = GlobalKey<FormState>();
  late final _pixKey = TextEditingController(
    text: widget.manualPix.pixKey ?? '',
  );
  late final _receiverName = TextEditingController(
    text: widget.manualPix.receiverName ?? '',
  );
  late final _receiverCity = TextEditingController(
    text: widget.manualPix.receiverCity ?? '',
  );

  /// The setting as the API last answered it.
  late ManualPix _manualPix = widget.manualPix;
  Map<ManualPixField, ManualPixFieldProblem> _problems = const {};
  bool _busy = false;

  @override
  void dispose() {
    _pixKey.dispose();
    _receiverName.dispose();
    _receiverCity.dispose();
    super.dispose();
  }

  /// What the API said of [field] (AF-02), or that it is empty.
  String? _message(AppLocalizations l10n, ManualPixField field, String? value) {
    if ((value ?? '').trim().isEmpty) {
      return l10n.fieldRequired;
    }
    return switch (_problems[field]) {
      null => null,
      ManualPixFieldProblem.required => l10n.fieldRequired,
      ManualPixFieldProblem.invalid => l10n.manualPixKeyInvalid,
      ManualPixFieldProblem.tooLong => l10n.manualPixTooLong(
        field == ManualPixField.receiverName
            ? ManualPix.receiverNameMaxLength
            : ManualPix.receiverCityMaxLength,
      ),
    };
  }

  /// Shows what the API keeps: the key without its punctuation, the name and the city without spaces around them.
  void _show(ManualPix manualPix) {
    _manualPix = manualPix;
    _pixKey.text = manualPix.pixKey ?? '';
    _receiverName.text = manualPix.receiverName ?? '';
    _receiverCity.text = manualPix.receiverCity ?? '';
  }

  Future<void> _turnOn() async {
    setState(() => _problems = const {});
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final wasOn = _manualPix.on;
    final outcome = await ref
        .read(manualPixRepositoryProvider)
        .turnOn(
          widget.sellerId,
          pixKey: _pixKey.text.trim(),
          receiverName: _receiverName.text.trim(),
          receiverCity: _receiverCity.text.trim(),
        );
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    switch (outcome) {
      case ManualPixChanged(:final manualPix):
        setState(() => _show(manualPix));
        messenger.showSnackBar(
          SnackBar(
            content: Text(wasOn ? l10n.manualPixSaved : l10n.manualPixTurnedOn),
          ),
        );
      case ManualPixInvalid(:final fields):
        setState(() => _problems = fields);
        _form.currentState?.validate();
      case ManualPixUnavailable():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.requestUnavailable)),
        );
    }
  }

  Future<void> _turnOff() async {
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await ref
        .read(manualPixRepositoryProvider)
        .turnOff(widget.sellerId);
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    switch (outcome) {
      case ManualPixChanged(:final manualPix):
        setState(() {
          _problems = const {};
          _show(manualPix);
        });
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.manualPixTurnedOff)),
        );
      case ManualPixInvalid() || ManualPixUnavailable():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.requestUnavailable)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final enabled = widget.canManage;
    final on = _manualPix.on;
    final across = windowClassOf(context) == BifrostWindowClass.compact;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BifrostStatusPill(
                key: const Key('manual-pix-state'),
                label: on ? l10n.manualPixOn : l10n.manualPixOff,
                tone: on ? BifrostTone.success : BifrostTone.neutral,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('manual-pix-key'),
              controller: _pixKey,
              enabled: enabled,
              autocorrect: false,
              // The longest key is an email, of 77 characters.
              maxLength: 77,
              decoration: InputDecoration(
                labelText: l10n.manualPixKeyLabel,
                helperText: l10n.manualPixKeyHelp,
                helperMaxLines: helperLines,
                counterText: '',
              ),
              validator: (value) =>
                  _message(l10n, ManualPixField.pixKey, value),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('manual-pix-receiver-name'),
              controller: _receiverName,
              enabled: enabled,
              maxLength: ManualPix.receiverNameMaxLength,
              decoration: InputDecoration(
                labelText: l10n.manualPixReceiverNameLabel,
                helperText: l10n.manualPixReceiverHelp,
                helperMaxLines: helperLines,
              ),
              validator: (value) =>
                  _message(l10n, ManualPixField.receiverName, value),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('manual-pix-receiver-city'),
              controller: _receiverCity,
              enabled: enabled,
              maxLength: ManualPix.receiverCityMaxLength,
              decoration: InputDecoration(
                labelText: l10n.manualPixReceiverCityLabel,
              ),
              validator: (value) =>
                  _message(l10n, ManualPixField.receiverCity, value),
            ),
            if (enabled) ...[
              const SizedBox(height: 24),
              // Across the form in a phone's width, as a form's buttons are.
              Wrap(
                spacing: BifrostSpace.s8,
                runSpacing: BifrostSpace.s8,
                children: [
                  SizedBox(
                    width: across ? double.infinity : null,
                    child: FilledButton(
                      key: const Key('manual-pix-submit'),
                      onPressed: _busy ? null : _turnOn,
                      child: Text(on ? l10n.save : l10n.manualPixTurnOn),
                    ),
                  ),
                  if (on)
                    SizedBox(
                      width: across ? double.infinity : null,
                      child: OutlinedButton(
                        key: const Key('manual-pix-turn-off'),
                        onPressed: _busy ? null : _turnOff,
                        child: Text(l10n.manualPixTurnOff),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
