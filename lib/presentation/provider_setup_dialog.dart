import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/application.dart';
import '../core/failures.dart';
import '../domain/models.dart';

Future<void> showProviderSetupDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  await showDialog<void>(
    context: context,
    builder: (context) => const ProviderSetupDialog(),
  );
}

final class ProviderSetupDialog extends ConsumerStatefulWidget {
  const ProviderSetupDialog({super.key});

  @override
  ConsumerState<ProviderSetupDialog> createState() =>
      _ProviderSetupDialogState();
}

final class _ProviderSetupDialogState
    extends ConsumerState<ProviderSetupDialog> {
  final _inputController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _macController = TextEditingController();
  SmartImportProposal? _proposal;
  String? _error;
  String? _success;
  bool _busy = false;

  @override
  void dispose() {
    _inputController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _macController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final proposal = _proposal;
    final kind = proposal?.kind;
    return AlertDialog(
      title: const Text('Smart Import'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Paste a provider URL or an extended M3U playlist. The source is detected, reviewed, validated through the application layer, then added only after authentication succeeds.',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _inputController,
                minLines: 1,
                maxLines: 5,
                enabled: !_busy,
                decoration: const InputDecoration(
                  labelText: 'Provider URL or playlist',
                  hintText: 'https://server.example/player_api.php',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _busy ? null : _detect,
                icon: const Icon(Icons.search),
                label: const Text('Detect source'),
              ),
              if (proposal != null) ...[
                const SizedBox(height: 16),
                _ReviewCard(proposal: proposal),
              ],
              if (kind == SmartImportKind.xtream) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _usernameController,
                  enabled: !_busy,
                  onChanged: (_) => _refreshCredentials(),
                  decoration: const InputDecoration(
                    labelText: 'Xtream username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  enabled: !_busy,
                  obscureText: true,
                  onChanged: (_) => _refreshCredentials(),
                  decoration: const InputDecoration(
                    labelText: 'Xtream password',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (kind == SmartImportKind.magStalker) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _macController,
                  enabled: !_busy,
                  onChanged: (_) => _refreshCredentials(),
                  decoration: const InputDecoration(
                    labelText: 'MAG MAC address',
                    hintText: '00:11:22:33:44:55',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                _MessageCard(
                  icon: Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                  message: _error!,
                ),
              ],
              if (_success != null) ...[
                const SizedBox(height: 12),
                _MessageCard(
                  icon: Icons.check_circle_outline,
                  color: Theme.of(context).colorScheme.primary,
                  message: _success!,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _busy || proposal == null || !proposal.canAdd
              ? null
              : _addProvider,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add),
          label: Text(
            proposal?.kind == SmartImportKind.magStalker
                ? 'Unavailable on this build'
                : 'Validate and add',
          ),
        ),
      ],
    );
  }

  void _detect() {
    setState(() {
      _error = null;
      _success = null;
    });
    try {
      final proposal = ref
          .read(smartImportApplicationServiceProvider)
          .detect(_inputController.text);
      _usernameController.text = proposal.credentials?.username ?? '';
      _passwordController.text = proposal.credentials?.password ?? '';
      _macController.text = proposal.credentials?.macAddress ?? '';
      setState(() => _proposal = proposal);
    } on AppFailure catch (error) {
      setState(() => _error = error.message);
    } catch (error) {
      setState(() => _error = error.toString());
    }
  }

  void _refreshCredentials() {
    final proposal = _proposal;
    if (proposal == null) return;
    final credentials = switch (proposal.kind) {
      SmartImportKind.xtream => ProviderCredentials(
        username: _usernameController.text,
        password: _passwordController.text,
      ),
      SmartImportKind.magStalker => ProviderCredentials(
        macAddress: _macController.text,
      ),
      _ => proposal.credentials,
    };
    final warning = proposal.kind == SmartImportKind.magStalker
        ? (credentials?.macAddress ?? '').trim().isEmpty
              ? 'MAG setup requires a MAC address before validation.'
              : 'MAG/Stalker cannot be added in this build: production transport requires an authorized portal-specific implementation, which is not verified.'
        : proposal.warning;
    setState(() {
      _proposal = SmartImportProposal(
        kind: proposal.kind,
        stage: proposal.stage,
        rawInput: proposal.rawInput,
        configuration: proposal.configuration,
        credentials: credentials,
        sourceText: proposal.sourceText,
        warning: warning,
      );
    });
  }

  Future<void> _addProvider() async {
    final proposal = _proposal;
    if (proposal == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _success = null;
    });
    try {
      final service = ref.read(smartImportApplicationServiceProvider);
      final validated = service.validate(proposal);
      final configuration = validated.configuration!;
      await ref
          .read(providerControllerProvider.notifier)
          .registerProvider(
            configuration: configuration,
            factory: ref.read(providerFactoryProvider),
            credentials: validated.credentials ?? const ProviderCredentials(),
          );
      await ref
          .read(providerControllerProvider.notifier)
          .checkHealth(configuration.identity.value);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _success =
            '${validated.displayName} added. Provider health was checked; capabilities are now active in the shell.';
      });
    } on AppFailure catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.toString();
      });
    }
  }
}

final class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.proposal});

  final SmartImportProposal proposal;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Detected: ${proposal.displayName}'),
            const SizedBox(height: 4),
            Text(proposal.safeSummary),
            if (proposal.warning != null) ...[
              const SizedBox(height: 8),
              Text(
                proposal.warning!,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

final class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.icon,
    required this.color,
    required this.message,
  });

  final IconData icon;
  final Color color;
  final String message;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color),
      const SizedBox(width: 8),
      Expanded(child: Text(message)),
    ],
  );
}
