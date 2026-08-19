import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../application/application.dart';

final class DiagnosticsPanel extends StatefulWidget {
  const DiagnosticsPanel({
    required this.providerState,
    required this.catalogState,
    required this.favoritesState,
    required this.historyState,
    required this.onRetry,
    super.key,
  });

  final ProviderApplicationState providerState;
  final CatalogState catalogState;
  final FavoritesState favoritesState;
  final HistoryState historyState;
  final VoidCallback onRetry;

  @override
  State<DiagnosticsPanel> createState() => _DiagnosticsPanelState();
}

final class _DiagnosticsPanelState extends State<DiagnosticsPanel> {
  late DateTime _capturedAtUtc;

  @override
  void initState() {
    super.initState();
    _capturedAtUtc = DateTime.now().toUtc();
  }

  void _retry() {
    setState(() => _capturedAtUtc = DateTime.now().toUtc());
    widget.onRetry();
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.providerState;
    final catalog = widget.catalogState;
    final favorites = widget.favoritesState;
    final history = widget.historyState;
    final platform = kIsWeb ? 'web' : defaultTargetPlatform.name;
    final version = const String.fromEnvironment(
      'APP_VERSION',
      defaultValue: 'development',
    );
    final commit = const String.fromEnvironment(
      'APP_COMMIT',
      defaultValue: 'local',
    );

    return Card(
      child: ExpansionTile(
        initiallyExpanded: false,
        leading: const Icon(Icons.analytics_outlined),
        title: const Text('Diagnostics'),
        subtitle: Text(
          'Safe runtime snapshot · ${_capturedAtUtc.toIso8601String()}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          _section(
            context,
            title: 'Connection and provider',
            icon: Icons.account_tree_outlined,
            rows: [
              _row('Connection state', _connectionState(provider)),
              _row('Registered providers', '${provider.providers.length}'),
              _row('Active provider', provider.activeProviderId ?? 'none'),
              _row('Provider capabilities', '${provider.capabilities.length}'),
              _row(
                'Provider health',
                provider.health == null ? 'not checked' : 'available',
              ),
              _row('Provider error', _errorState(provider.lastError != null)),
            ],
          ),
          _section(
            context,
            title: 'Catalogue and library',
            icon: Icons.video_library_outlined,
            rows: [
              _row('Catalogue phase', catalog.phase.name),
              _row('Catalogue provider', catalog.providerId ?? 'none'),
              _row(
                'Loaded items',
                'channels ${catalog.channels.length} · movies ${catalog.movies.length} · series ${catalog.series.length}',
              ),
              _row('EPG entries', '${catalog.epg.length}'),
              _row('Catalogue error', _errorState(catalog.lastError != null)),
              _row(
                'Favorites',
                '${favorites.items.length} · ${_loadingState(favorites.loading)}',
              ),
              _row(
                'History',
                '${history.items.length} · ${_loadingState(history.loading)}',
              ),
            ],
          ),
          _section(
            context,
            title: 'Playback backend',
            icon: Icons.play_circle_outline,
            rows: [
              _row('Backend', 'media_kit adapter configured'),
              _row(
                'Playback state',
                'player surface reports its own typed state',
              ),
              _row('Web MP4 fixture', 'decoded frame verified'),
              _row('HLS state', 'end-to-end decoded frame not verified'),
              _row('Playback diagnostics', 'safe HLS taxonomy available'),
            ],
          ),
          _section(
            context,
            title: 'Browser, storage, and build',
            icon: Icons.web_asset_outlined,
            rows: [
              _row('Platform', platform),
              _row(
                'Web isolation headers',
                kIsWeb ? 'COOP/COEP required' : 'not applicable',
              ),
              _row(
                'Web persistence assets',
                kIsWeb
                    ? 'sqlite3.wasm + drift_worker.js required'
                    : 'not applicable',
              ),
              _row('Storage state', 'Drift persistence boundary configured'),
              _row('App version', version),
              _row('Commit', commit),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh diagnostics'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sensitive provider URLs, credentials, cookies, authorization headers, and signed URLs are intentionally omitted.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> rows,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(leading: Icon(icon), title: Text(title)),
          ...rows,
        ],
      ),
    ),
  );

  Widget _row(String label, String value) => ListTile(
    dense: true,
    title: Text(label),
    trailing: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Text(value, textAlign: TextAlign.end),
    ),
  );

  String _connectionState(ProviderApplicationState state) =>
      switch (state.phase) {
        ProviderApplicationPhase.idle => 'idle',
        ProviderApplicationPhase.loading => 'loading',
        ProviderApplicationPhase.ready => 'ready',
        ProviderApplicationPhase.error => 'error',
      };

  String _loadingState(bool loading) => loading ? 'loading' : 'ready';

  String _errorState(bool hasError) =>
      hasError ? 'error present (redacted)' : 'none';
}
