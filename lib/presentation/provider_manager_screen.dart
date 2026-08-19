import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Provider;

import '../application/application.dart';
import '../core/failures.dart';
import '../domain/models.dart';
import 'provider_setup_dialog.dart';

class ProviderManagerScreen extends ConsumerWidget {
  const ProviderManagerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(providerControllerProvider);
    final controller = ref.read(providerControllerProvider.notifier);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Provider manager',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            FilledButton.icon(
              onPressed: state.phase == ProviderApplicationPhase.loading
                  ? null
                  : () => showProviderSetupDialog(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Add provider'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Manage registered providers without destroying inactive adapters. Secrets are never shown in this screen.',
        ),
        if (state.lastError != null) ...[
          const SizedBox(height: 12),
          _ManagerMessage(message: state.lastError!.message, error: true),
        ],
        const SizedBox(height: 16),
        if (state.providers.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No providers registered. Use Add provider to start Smart Import.',
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (final provider in state.providers)
                  _ProviderRow(
                    provider: provider,
                    active: provider.id == state.activeProviderId,
                    health: state.health?.providerId == provider.id
                        ? state.health
                        : null,
                    busy: state.phase == ProviderApplicationPhase.loading,
                    onSwitch: () => _run(
                      context,
                      () => controller.switchProvider(provider.id),
                    ),
                    onDeactivate: () => _run(
                      context,
                      () => controller.deactivateProvider(provider.id),
                    ),
                    onHealth: () => _run(
                      context,
                      () => controller.checkHealth(provider.id),
                    ),
                    onRefresh: () =>
                        _showCredentials(context, ref, provider, refresh: true),
                    onEdit: () => _showEdit(context, ref, provider),
                    onRemove: () => _confirmRemove(context, ref, provider),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on AppFailure catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    Provider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${provider.name}?'),
        content: const Text(
          'This removes the provider and its stored credentials. The action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _run(
        context,
        () => ref
            .read(providerControllerProvider.notifier)
            .removeProvider(provider.id),
      );
    }
  }

  Future<void> _showEdit(
    BuildContext context,
    WidgetRef ref,
    Provider provider,
  ) async {
    final result = await showDialog<_ProviderEditResult>(
      context: context,
      builder: (context) => _ProviderEditDialog(provider: provider),
    );
    if (result == null || !context.mounted) return;
    await _run(
      context,
      () => ref
          .read(providerControllerProvider.notifier)
          .updateProvider(
            providerId: provider.id,
            configuration: ProviderConfiguration(
              identity: ProviderIdentity.create(result.identity),
              type: provider.type,
              baseUrl: Uri.parse(result.baseUrl),
            ),
            factory: ref.read(providerFactoryProvider),
            credentials: result.credentials,
          ),
    );
  }

  Future<void> _showCredentials(
    BuildContext context,
    WidgetRef ref,
    Provider provider, {
    required bool refresh,
  }) async {
    final result = await showDialog<ProviderCredentials>(
      context: context,
      builder: (context) => _CredentialsDialog(type: provider.type),
    );
    if (result == null || !context.mounted) return;
    await _run(
      context,
      () => ref
          .read(providerControllerProvider.notifier)
          .refreshSession(provider.id, result),
    );
  }
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({
    required this.provider,
    required this.active,
    required this.health,
    required this.busy,
    required this.onSwitch,
    required this.onDeactivate,
    required this.onHealth,
    required this.onRefresh,
    required this.onEdit,
    required this.onRemove,
  });
  final Provider provider;
  final bool active;
  final ProviderHealth? health;
  final bool busy;
  final VoidCallback onSwitch;
  final VoidCallback onDeactivate;
  final VoidCallback onHealth;
  final VoidCallback onRefresh;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(
      active ? Icons.radio_button_checked : Icons.radio_button_unchecked,
    ),
    title: Text(provider.name),
    subtitle: Text(
      '${provider.type.name} · ${provider.baseUrl.host}${health == null ? '' : ' · ${health!.isHealthy ? 'healthy' : 'unhealthy'}'}',
    ),
    trailing: PopupMenuButton<String>(
      enabled: !busy,
      onSelected: (value) {
        switch (value) {
          case 'switch':
            {
              onSwitch();
            }
          case 'deactivate':
            {
              onDeactivate();
            }
          case 'health':
            {
              onHealth();
            }
          case 'refresh':
            {
              onRefresh();
            }
          case 'edit':
            {
              onEdit();
            }
          case 'remove':
            {
              onRemove();
            }
        }
      },
      itemBuilder: (context) => [
        if (!active)
          const PopupMenuItem(
            value: 'switch',
            child: Text('Switch to provider'),
          ),
        if (active)
          const PopupMenuItem(value: 'deactivate', child: Text('Deactivate')),
        const PopupMenuItem(value: 'health', child: Text('Check health')),
        const PopupMenuItem(value: 'refresh', child: Text('Refresh session')),
        const PopupMenuItem(
          value: 'edit',
          child: Text('Edit and re-authenticate'),
        ),
        const PopupMenuItem(value: 'remove', child: Text('Remove')),
      ],
    ),
  );
}

class _ManagerMessage extends StatelessWidget {
  const _ManagerMessage({required this.message, required this.error});
  final String message;
  final bool error;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        message,
        style: TextStyle(
          color: error ? Theme.of(context).colorScheme.error : null,
        ),
      ),
    ),
  );
}

class _ProviderEditResult {
  const _ProviderEditResult(this.identity, this.baseUrl, this.credentials);
  final String identity;
  final String baseUrl;
  final ProviderCredentials credentials;
}

class _ProviderEditDialog extends StatefulWidget {
  const _ProviderEditDialog({required this.provider});
  final Provider provider;
  @override
  State<_ProviderEditDialog> createState() => _ProviderEditDialogState();
}

class _ProviderEditDialogState extends State<_ProviderEditDialog> {
  late final _id = TextEditingController(text: widget.provider.id);
  late final _url = TextEditingController(
    text: widget.provider.baseUrl.toString(),
  );
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _mac = TextEditingController();
  @override
  void dispose() {
    _id.dispose();
    _url.dispose();
    _user.dispose();
    _pass.dispose();
    _mac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit provider'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _id,
            decoration: const InputDecoration(labelText: 'Provider identity'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _url,
            decoration: const InputDecoration(labelText: 'HTTP(S) base URL'),
          ),
          const SizedBox(height: 12),
          if (widget.provider.type == ProviderType.xtream) ...[
            TextField(
              controller: _user,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ],
          if (widget.provider.type == ProviderType.magStalker)
            TextField(
              controller: _mac,
              decoration: const InputDecoration(labelText: 'MAC address'),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(
          context,
          _ProviderEditResult(
            _id.text.trim(),
            _url.text.trim(),
            ProviderCredentials(
              username: _user.text.trim(),
              password: _pass.text,
              macAddress: _mac.text.trim(),
            ),
          ),
        ),
        child: const Text('Validate and save'),
      ),
    ],
  );
}

class _CredentialsDialog extends StatefulWidget {
  const _CredentialsDialog({required this.type});
  final ProviderType type;
  @override
  State<_CredentialsDialog> createState() => _CredentialsDialogState();
}

class _CredentialsDialogState extends State<_CredentialsDialog> {
  final _user = TextEditingController();
  final _pass = TextEditingController();
  final _mac = TextEditingController();
  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    _mac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Refresh session'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.type == ProviderType.xtream) ...[
          TextField(
            controller: _user,
            decoration: const InputDecoration(labelText: 'Username'),
          ),
          TextField(
            controller: _pass,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
        ] else if (widget.type == ProviderType.magStalker)
          TextField(
            controller: _mac,
            decoration: const InputDecoration(labelText: 'MAC address'),
          ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(
          context,
          ProviderCredentials(
            username: _user.text.trim(),
            password: _pass.text,
            macAddress: _mac.text.trim(),
          ),
        ),
        child: const Text('Refresh'),
      ),
    ],
  );
}
