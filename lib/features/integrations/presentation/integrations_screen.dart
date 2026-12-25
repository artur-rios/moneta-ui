import 'dart:async';

import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n/app_localizations.dart';
import '../../../app/responsive_page.dart';
import '../../../shared/session/sellers.dart';
import '../../../shared/widgets/flush.dart';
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

/// An absolute `https` address with a host, of at most 2000 characters (FR-EV-01).
bool isEndpointUrl(String value) {
  final text = value.trim();
  final uri = Uri.tryParse(text);
  return text.length <= 2000 &&
      uri != null &&
      uri.isAbsolute &&
      uri.scheme == 'https' &&
      uri.host.isNotEmpty;
}

/// UC-13 and UC-14: a seller's integrations, their API keys and webhook endpoints. Every member reads them; an Owner
/// or Admin of an active seller changes them. A new key or signing secret is shown once, in full.
class IntegrationsScreen extends ConsumerWidget {
  const IntegrationsScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final membership = switch (ref.watch(mySellersProvider)) {
      AsyncData(:final value) =>
        value.where((seller) => seller.id == sellerId).firstOrNull,
      _ => null,
    };
    final canManage = canManageIntegrations(membership);
    final integrations = ref.watch(integrationsProvider(sellerId));

    return ResponsivePage(
      title: l10n.integrationsTitle,
      subtitle: membership?.name,
      width: PageWidth.list,
      children: [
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
              for (final (index, integration) in value.indexed) ...[
                if (index > 0) const SizedBox(height: BifrostSpace.s8),
                _IntegrationCard(
                  sellerId: sellerId,
                  integration: integration,
                  locale: locale,
                  canManage: canManage,
                  onNewKey: () =>
                      unawaited(_createKey(context, ref, integration)),
                  onRevoke: (key) =>
                      unawaited(_revoke(context, ref, integration, key)),
                  onDelete: () => unawaited(_delete(context, ref, integration)),
                  onSetEndpoint: () =>
                      unawaited(_setEndpoint(context, ref, integration)),
                  onReplaceSecret: () =>
                      unawaited(_replaceSecret(context, ref, integration)),
                  onRemoveEndpoint: () =>
                      unawaited(_removeEndpoint(context, ref, integration)),
                ),
              ],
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
            notice: l10n.apiKeyShownOnce,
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

  /// UC-14 steps 1 to 3, and AF-03: the first address gets a signing secret, shown once; a new address keeps it.
  Future<void> _setEndpoint(
    BuildContext context,
    WidgetRef ref,
    Integration integration,
  ) async {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(integrationsRepositoryProvider);
    String? secret;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _EndpointDialog(
        initial: integration.webhookUrl ?? '',
        save: (url) async {
          final result = await repository.setEndpoint(
            sellerId,
            integration.id,
            url,
          );
          if (result case IntegrationSaved(secret: final created)) {
            secret = created;
            return null;
          }
          return switch (result) {
            IntegrationRefused(:final message) => message,
            _ => l10n.requestUnavailable,
          };
        },
      ),
    );
    if (!(saved ?? false)) {
      return;
    }
    ref.invalidate(integrationsProvider(sellerId));
    if (secret case final shown? when context.mounted) {
      await _showSecret(context, l10n, shown);
    }
  }

  /// UC-14 step 4: the old secret stops signing at once, and the new one is shown once.
  Future<void> _replaceSecret(
    BuildContext context,
    WidgetRef ref,
    Integration integration,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await _confirm(
      context,
      title: l10n.replaceSecretTitle,
      body: l10n.replaceSecretBody,
      action: l10n.replaceSecret,
      confirmKey: 'replace-confirm',
    );
    if (!confirmed) {
      return;
    }
    final result = await ref
        .read(integrationsRepositoryProvider)
        .replaceSecret(sellerId, integration.id);
    ref.invalidate(integrationsProvider(sellerId));
    if (result case IntegrationSaved(:final secret?)) {
      if (context.mounted) {
        await _showSecret(context, l10n, secret);
      }
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(_outcome(l10n, result, l10n.requestUnavailable))),
    );
  }

  /// UC-14 step 5.
  Future<void> _removeEndpoint(
    BuildContext context,
    WidgetRef ref,
    Integration integration,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await _confirm(
      context,
      title: l10n.removeEndpointTitle,
      body: l10n.removeEndpointBody,
      action: l10n.removeEndpoint,
      confirmKey: 'remove-confirm',
    );
    if (!confirmed) {
      return;
    }
    final result = await ref
        .read(integrationsRepositoryProvider)
        .removeEndpoint(sellerId, integration.id);
    messenger.showSnackBar(
      SnackBar(content: Text(_outcome(l10n, result, l10n.endpointRemoved))),
    );
    ref.invalidate(integrationsProvider(sellerId));
  }

  static Future<void> _showSecret(
    BuildContext context,
    AppLocalizations l10n,
    String secret,
  ) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => _SecretDialog(
      title: l10n.endpointSecretTitle,
      notice: l10n.secretShownOnce,
      secret: secret,
      copied: l10n.secretCopied,
    ),
  );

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
    required this.sellerId,
    required this.integration,
    required this.locale,
    required this.canManage,
    required this.onNewKey,
    required this.onRevoke,
    required this.onDelete,
    required this.onSetEndpoint,
    required this.onReplaceSecret,
    required this.onRemoveEndpoint,
  });

  final String sellerId;
  final Integration integration;
  final String locale;
  final bool canManage;
  final VoidCallback onNewKey;
  final void Function(ApiKey key) onRevoke;
  final VoidCallback onDelete;
  final VoidCallback onSetEndpoint;
  final VoidCallback onReplaceSecret;
  final VoidCallback onRemoveEndpoint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final url = integration.webhookUrl;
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
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.webhook_outlined),
              title: Text(
                url == null ? l10n.webhookNone : l10n.webhookLine(url),
              ),
            ),
            // Each line's first label on the card's keyline.
            Flush(
              start: true,
              child: Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    key: Key('open-deliveries-${integration.id}'),
                    onPressed: () => context.go(
                      '/sellers/$sellerId/integrations/${integration.id}/deliveries',
                    ),
                    child: Text(l10n.deliveriesTitle),
                  ),
                ],
              ),
            ),
            if (canManage)
              Flush(
                start: true,
                child: Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      key: Key('set-endpoint-${integration.id}'),
                      onPressed: onSetEndpoint,
                      child: Text(
                        url == null ? l10n.setEndpoint : l10n.changeEndpoint,
                      ),
                    ),
                    if (url != null) ...[
                      TextButton(
                        key: Key('replace-secret-${integration.id}'),
                        onPressed: onReplaceSecret,
                        child: Text(l10n.replaceSecret),
                      ),
                      TextButton(
                        key: Key('remove-endpoint-${integration.id}'),
                        onPressed: onRemoveEndpoint,
                        child: Text(l10n.removeEndpoint),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The endpoint's address (FR-EV-01). [save] answers null once saved, or why not.
class _EndpointDialog extends StatefulWidget {
  const _EndpointDialog({required this.initial, required this.save});

  final String initial;
  final Future<String?> Function(String url) save;

  @override
  State<_EndpointDialog> createState() => _EndpointDialogState();
}

class _EndpointDialogState extends State<_EndpointDialog> {
  final _form = GlobalKey<FormState>();
  late final _url = TextEditingController(text: widget.initial);
  String? _problem;
  bool _saving = false;

  @override
  void dispose() {
    _url.dispose();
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
    final problem = await widget.save(_url.text.trim());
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
      title: Text(l10n.setEndpoint),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('endpoint-url'),
              controller: _url,
              autofocus: true,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: l10n.endpointUrl,
                hintText: 'https://',
              ),
              validator: (value) =>
                  isEndpointUrl(value ?? '') ? null : l10n.endpointUrlInvalid,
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
          key: const Key('endpoint-save'),
          onPressed: _saving ? null : () => unawaited(_save()),
          child: Text(l10n.save),
        ),
      ],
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

/// A secret shown once, in full, with a way to copy it (UC-13 step 3, UC-14 steps 3 and 4).
class _SecretDialog extends StatelessWidget {
  const _SecretDialog({
    required this.title,
    required this.notice,
    required this.secret,
    required this.copied,
  });

  final String title;
  final String notice;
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
          Text(notice),
          const SizedBox(height: 12),
          SelectableText(
            secret,
            key: const Key('secret-value'),
            style: BifrostTextStyles.mono,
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
