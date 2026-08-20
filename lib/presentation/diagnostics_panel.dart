import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../application/application.dart';
import '../domain/xtream_models.dart';

final class DiagnosticsPanel extends StatefulWidget {
  const DiagnosticsPanel({
    required this.providerState,
    required this.catalogState,
    required this.favoritesState,
    required this.historyState,
    required this.onRetry,
    this.playbackState,
    super.key,
  });

  final ProviderApplicationState providerState;
  final CatalogState catalogState;
  final FavoritesState favoritesState;
  final HistoryState historyState;
  final VoidCallback onRetry;
  final PlaybackState? playbackState;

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
    final playback = widget.playbackState;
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
              _row('Provider protocol', _providerProtocol(provider)),
              _row('Provider capabilities', '${provider.capabilities.length}'),
              _row('Live TV capability', _capability(provider, 'liveTv')),
              _row('VOD capability', _capability(provider, 'vod')),
              _row('Series capability', _capability(provider, 'series')),
              _row('EPG capability', _capability(provider, 'epg')),
              _row('Catch-up capability', _capability(provider, 'catchup')),
              _row('Radio capability', _capability(provider, 'radio')),
              _row('Search capability', _capability(provider, 'search')),
              _row('Archive capability', _capability(provider, 'archive')),
              _row(
                'Provider health',
                provider.health == null ? 'NOT_AVAILABLE' : 'available',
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
            title: 'Server and account',
            icon: Icons.dns_outlined,
            rows: [
              _row(
                'Server hostname',
                provider.serverInfo?.hostname ?? 'NOT_AVAILABLE',
              ),
              _row('Server port', _textValue(provider.serverInfo?.port)),
              _row(
                'Server protocol',
                provider.serverInfo?.protocol ?? 'NOT_AVAILABLE',
              ),
              _row(
                'Server HTTPS',
                provider.serverInfo == null
                    ? 'NOT_AVAILABLE'
                    : provider.serverInfo!.httpsAvailable
                    ? 'available'
                    : 'NOT_AVAILABLE',
              ),
              _row(
                'Server timezone',
                provider.serverInfo?.timezone ?? 'NOT_AVAILABLE',
              ),
              _row(
                'Server time',
                _dateValue(provider.serverInfo?.serverTimestamp),
              ),
              _row(
                'Server version',
                provider.serverInfo?.version ?? 'NOT_AVAILABLE',
              ),
              _row(
                'Server message',
                provider.serverInfo?.message ?? 'NOT_AVAILABLE',
              ),
              _row(
                'Server status',
                provider.serverInfo?.status ?? 'NOT_AVAILABLE',
              ),
              _row(
                'Account username',
                provider.accountInfo?.username ?? 'NOT_AVAILABLE',
              ),
              _row(
                'Account status',
                provider.accountInfo?.status ?? 'NOT_AVAILABLE',
              ),
              _row('Trial', _boolValue(provider.accountInfo?.isTrial)),
              _row('Created', _dateValue(provider.accountInfo?.createdAt)),
              _row('Expires', _dateValue(provider.accountInfo?.expiresAt)),
              _row('Expiration', _expirationValue(provider.accountInfo)),
              _row('Remaining', _remainingValue(provider.accountInfo)),
              _row(
                'Active connections',
                _textValue(provider.accountInfo?.activeConnections),
              ),
              _row(
                'Maximum connections',
                _textValue(provider.accountInfo?.maxConnections),
              ),
            ],
          ),
          _section(
            context,
            title: 'Playback backend',
            icon: Icons.play_circle_outline,
            rows: [
              _row('Playback state', playback?.status.name ?? 'NOT_AVAILABLE'),
              _row(
                'Media protocol',
                playback?.mediaProtocol?.name ?? 'NOT_AVAILABLE',
              ),
              _row('Container', playback?.container?.name ?? 'NOT_AVAILABLE'),
              _row('Backend', playback?.backend?.name ?? 'NOT_AVAILABLE'),
              _row('Codec', _videoCodecValue(playback)),
              _row('Resolution', _resolutionValue(playback)),
              _row('FPS', _fpsValue(playback)),
              _row('Audio codec', _audioCodecValue(playback)),
              _row(
                'Audio initialized',
                playback == null
                    ? 'NOT_AVAILABLE'
                    : playback.audioInitialized
                    ? 'verified'
                    : 'NOT_VERIFIED',
              ),
              _row('Tracks', _trackValue(playback)),
              _row('Buffer', _bufferValue(playback)),
              _row(
                'Decoded frames',
                playback == null
                    ? 'NOT_AVAILABLE'
                    : '${playback.decodedFrameCount}',
              ),
              _row('First-frame time', _dateValue(playback?.firstFrameAtUtc)),
              _row(
                'Recovery attempts',
                playback == null
                    ? 'NOT_AVAILABLE'
                    : '${playback.recoveryAttempts}',
              ),
              _row('Last error', playback?.diagnostic?.message ?? 'none'),
              _row('Platform', playback?.platform?.name ?? platform),
              _row('Web HLS baseline', '19 decoded frames · 320×180'),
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

  String _providerProtocol(ProviderApplicationState state) {
    for (final provider in state.providers) {
      if (provider.id == state.activeProviderId) return provider.type.name;
    }
    return 'NOT_AVAILABLE';
  }

  String _capability(ProviderApplicationState state, String capability) {
    final values = state.providerCapabilities?.asSet ?? state.capabilities;
    return values.any(
          (item) => item.name.toLowerCase() == capability.toLowerCase(),
        )
        ? 'available'
        : 'NOT_AVAILABLE';
  }

  String _textValue(Object? value) => value?.toString() ?? 'NOT_AVAILABLE';

  String _dateValue(DateTime? value) =>
      value?.toUtc().toIso8601String() ?? 'NOT_AVAILABLE';

  String _boolValue(bool? value) => value == null
      ? 'NOT_AVAILABLE'
      : value
      ? 'true'
      : 'false';

  String _expirationValue(AccountInfo? account) =>
      account?.expiration.status.name.toUpperCase() ?? 'UNKNOWN';

  String _remainingValue(AccountInfo? account) {
    if (account == null) return 'NOT_AVAILABLE';
    if (account.daysRemaining == null && account.hoursRemaining == null) {
      return 'NOT_AVAILABLE';
    }
    return '${account.daysRemaining ?? 0}d · ${account.hoursRemaining ?? 0}h';
  }

  String _videoCodecValue(PlaybackState? state) {
    if (state == null) return 'NOT_AVAILABLE';
    final codec = state.videoCodec?.name;
    if (codec != null) return codec;
    for (final track in state.tracks.video) {
      if (track.codec != null) return track.codec!;
    }
    return 'NOT_AVAILABLE';
  }

  String _audioCodecValue(PlaybackState? state) {
    if (state == null) return 'NOT_AVAILABLE';
    final codec = state.audioCodec?.name;
    if (codec != null) return codec;
    for (final track in state.tracks.audio) {
      if (track.codec != null) return track.codec!;
    }
    return 'NOT_AVAILABLE';
  }

  String _resolutionValue(PlaybackState? state) {
    if (state?.videoWidth == null || state?.videoHeight == null) {
      return 'NOT_AVAILABLE';
    }
    return '${state!.videoWidth}×${state.videoHeight}';
  }

  String _fpsValue(PlaybackState? state) {
    if (state == null) return 'NOT_AVAILABLE';
    for (final track in state.tracks.video) {
      final fps = track.frameRate;
      if (fps != null) return fps.toString();
    }
    return 'NOT_AVAILABLE';
  }

  String _trackValue(PlaybackState? state) {
    if (state == null) return 'NOT_AVAILABLE';
    final tracks = state.tracks;
    return 'video ${tracks.video.length} · audio ${tracks.audio.length} · subtitles ${tracks.subtitle.length}';
  }

  String _bufferValue(PlaybackState? state) {
    final buffer = state?.buffer;
    if (buffer == null) return 'NOT_AVAILABLE';
    return '${buffer.buffering ? 'buffering' : 'ready'} · rebuffers ${buffer.rebufferCount}';
  }
}
