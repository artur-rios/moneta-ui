import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/session/sellers.dart';
import '../data/api_integrations_repository.dart';
import '../domain/integrations.dart';

/// A seller's integrations, each with its active keys.
final integrationsProvider = FutureProvider.autoDispose
    .family<List<Integration>, String>(
      (ref, sellerId) =>
          ref.watch(integrationsRepositoryProvider).integrations(sellerId),
    );

/// Owners and Admins of an active seller change integrations (§7, UC-13 AF-01, AF-07).
bool canManageIntegrations(SellerMembership? membership) =>
    membership != null &&
    membership.active &&
    (membership.role == SellerRole.owner ||
        membership.role == SellerRole.admin);

/// One line for [key]: its prefix, creation and last use, never the key (FR-IN-06).
String apiKeyLine(AppLocalizations l10n, String locale, ApiKey key) {
  final date = DateFormat.yMMMd(locale);
  return l10n.apiKeyLine(
    key.prefix,
    date.format(key.createdAt.toLocal()),
    switch (key.lastUsedAt) {
      final used? => l10n.apiKeyLastUsed(
        DateFormat.yMMMd(locale).add_Hm().format(used.toLocal()),
      ),
      null => l10n.apiKeyNeverUsed,
    },
  );
}

/// UC-13: a seller's integrations and their API keys. Every member reads them; an Owner or Admin of an active seller
/// creates and deletes integrations, and creates and revokes keys. A new key is shown once, in full.
class IntegrationsScreen extends ConsumerWidget {
  const IntegrationsScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canManage = canManageIntegrations(membership);
    final integrations = ref.watch(integrationsProvider(sellerId));

    return ResponsivePage(
      children: [
        if (membership != null) Text(membership.name, style: text.labelLarge),
        Text(l10n.integrationsTitle, style: text.headlineMedium),
        const SizedBox(height: 8),
        if (membership != null && !membership.active)
          Text(l10n.sellerSuspendedReadOnly)
        else if (membership != null && !canManage)
          Text(l10n.integrationsReadOnly),
        if (canManage)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton(
              key: const Key('new-integration'),
              onPressed: () => unawaited(_create(context, ref)),
              child: Text(l10n.newIntegration),
            ),
          ),
        const SizedBox(height: 16),
        switch (integrations) {
          AsyncData(:final value) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (value.isEmpty) Text(l10n.integrationsNone),
              for (final integration in value)
                _IntegrationCard(
                  integration: integration,
                  locale: locale,
                  canManage: canManage,
                  onNewKey: () =>
                      unawaited(_createKey(context, ref, integration)),
                  onRevoke: (key) =>
                      unawaited(_revoke(context, ref, integration, key)),
                  onDelete: () => unawaited(_delete(context, ref, integration)),
                ),
            ],
          ),
          AsyncError() => Text(l10n.requestUnavailable),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }

  /// UC-13 step 2.
  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final repository = ref.read(integrationsRepositoryProvider);
    final unavailable = AppLocalizations.of(context).requestUnavailable;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _NameDialog(
        save: (name) async => switch (await repository.create(sellerId, name)) {
          IntegrationSaved() => null,
          IntegrationRefused(:final message) => message,
          IntegrationUnavailable() => unavailable,
        },
      ),
    );
    if (saved ?? false) {
      ref.invalidate(integrationsProvider(sellerId));
    }
  }

  /// UC-13 step 3: the key is shown once, to copy into the app (AF-03: closed without copying, it is lost).
  Future<void> _createKey(
    BuildContext context,
    WidgetRef ref,
    Integration integration,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(integrationsRepositoryProvider)
        .createKey(sellerId, integration.id);
    ref.invalidate(integrationsProvider(sellerId));
    if (result case IntegrationSaved(:final secret?)) {
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (context) => _SecretDialog(
            title: l10n.apiKeyCreatedTitle,
            secret: secret,
            copied: l10n.apiKeyCopied,
          ),
        );
      }
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          IntegrationRefused(:final message) => message,
          _ => l10n.requestUnavailable,
        }),
      ),
    );
  }

  /// UC-13 step 4.
  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    Integration integration,
    ApiKey key,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await _confirm(
      context,
      title: l10n.revokeApiKeyTitle(key.prefix),
      body: l10n.revokeApiKeyBody,
      action: l10n.revokeApiKey,
      confirmKey: 'revoke-confirm',
    );
    if (!confirmed) {
      return;
    }
    final result = await ref
        .read(integrationsRepositoryProvider)
        .revokeKey(sellerId, integration.id, key.id);
    messenger.showSnackBar(
      SnackBar(content: Text(_outcome(l10n, result, l10n.apiKeyRevoked))),
    );
    ref.invalidate(integrationsProvider(sellerId));
  }

  /// UC-13 step 6.
  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Integration integration,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await _confirm(
      context,
      title: l10n.deleteIntegrationTitle(integration.name),
      body: l10n.deleteIntegrationBody,
      action: l10n.deleteIntegration,
      confirmKey: 'delete-confirm',
    );
    if (!confirmed) {
      return;
    }
    final result = await ref
        .read(integrationsRepositoryProvider)
        .delete(sellerId, integration.id);
    messenger.showSnackBar(
      SnackBar(content: Text(_outcome(l10n, result, l10n.integrationDeleted))),
    );
    ref.invalidate(integrationsProvider(sellerId));
  }

  static String _outcome(
    AppLocalizations l10n,
    IntegrationResult result,
    String done,
  ) => switch (result) {
    IntegrationSaved() => done,
    IntegrationRefused(:final message) => message,
    IntegrationUnavailable() => l10n.requestUnavailable,
  };

  static Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String body,
    required String action,
    required String confirmKey,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            FilledButton(
              key: Key(confirmKey),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

class _IntegrationCard extends StatelessWidget {
  const _IntegrationCard({
    required this.integration,
    required this.locale,
    required this.canManage,
    required this.onNewKey,
    required this.onRevoke,
    required this.onDelete,
  });

  final Integration integration;
  final String locale;
  final bool canManage;
  final VoidCallback onNewKey;
  final void Function(ApiKey key) onRevoke;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(integration.name, style: text.titleMedium),
                ),
                if (canManage) ...[
                  TextButton(
                    key: Key('new-key-${integration.id}'),
                    onPressed: onNewKey,
                    child: Text(l10n.newApiKey),
                  ),
                  IconButton(
                    key: Key('delete-integration-${integration.id}'),
                    tooltip: l10n.deleteIntegration,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
                ],
              ],
            ),
            if (integration.keys.isEmpty) Text(l10n.integrationKeysNone),
            for (final key in integration.keys)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.key_outlined),
                title: Text(apiKeyLine(l10n, locale, key)),
                trailing: canManage
                    ? TextButton(
                        key: Key('revoke-key-${key.id}'),
                        onPressed: () => onRevoke(key),
                        child: Text(l10n.revokeApiKey),
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// The integration's name (FR-IN-01). [save] answers null once saved, or why not.
class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.save});

  final Future<String?> Function(String name) save;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  String? _problem;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _saving = true;
      _problem = null;
    });
    final problem = await widget.save(_name.text.trim());
    if (!mounted) {
      return;
    }
    if (problem == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.newIntegration),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('integration-name'),
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.integrationName),
              validator: (value) {
                final name = (value ?? '').trim();
                if (name.isEmpty) {
                  return l10n.integrationNameRequired;
                }
                return name.length > 100 ? l10n.integrationNameTooLong : null;
              },
            ),
            if (_problem case final problem?) ...[
              const SizedBox(height: 12),
              Text(
                problem,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('integration-save'),
          onPressed: _saving ? null : () => unawaited(_save()),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// A secret shown once, in full, with a way to copy it (UC-13 step 3, UC-14 step 3).
class _SecretDialog extends StatelessWidget {
  const _SecretDialog({
    required this.title,
    required this.secret,
    required this.copied,
  });

  final String title;
  final String secret;
  final String copied;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.apiKeyShownOnce),
          const SizedBox(height: 12),
          SelectableText(
            secret,
            key: const Key('secret-value'),
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('secret-copy'),
          onPressed: () {
            final messenger = ScaffoldMessenger.of(context);
            unawaited(
              Clipboard.setData(ClipboardData(text: secret)).then(
                (_) => messenger.showSnackBar(SnackBar(content: Text(copied))),
              ),
            );
          },
          child: Text(l10n.copy),
        ),
        FilledButton(
          key: const Key('key-done'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.apiKeyDone),
        ),
      ],
    );
  }
}
