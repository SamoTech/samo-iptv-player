import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import '../core/failures.dart';
import '../domain/models.dart';
import 'provider_application.dart';
import 'provider_architecture.dart';

/// The minimum source families recognized by the Smart Import workflow.
enum SmartImportKind { m3u, m3u8, xtream, magStalker, unsupported }

enum SmartImportStage {
  detected,
  classified,
  review,
  validated,
  added,
  healthy,
  ready,
}

final smartImportApplicationServiceProvider =
    riverpod.Provider<SmartImportApplicationService>((ref) {
      return SmartImportApplicationService(
        providerApplication: ref.read(providerApplicationServiceProvider),
      );
    });

final class SmartImportProposal {
  const SmartImportProposal({
    required this.kind,
    required this.stage,
    required this.rawInput,
    this.configuration,
    this.credentials,
    this.sourceText,
    this.warning,
  });

  final SmartImportKind kind;
  final SmartImportStage stage;
  final String rawInput;
  final ProviderConfiguration? configuration;
  final ProviderCredentials? credentials;
  final String? sourceText;
  final String? warning;

  bool get isSupported => kind != SmartImportKind.unsupported;

  /// Production MAG/Stalker add is disabled until an authorized portal-specific
  /// transport is available; detection and review remain supported.
  bool get canAdd => isSupported && kind != SmartImportKind.magStalker;
  bool get requiresCredentials =>
      kind == SmartImportKind.xtream || kind == SmartImportKind.magStalker;

  String get displayName => switch (kind) {
    SmartImportKind.m3u => 'M3U playlist',
    SmartImportKind.m3u8 => 'M3U8 playlist',
    SmartImportKind.xtream => 'Xtream Codes',
    SmartImportKind.magStalker => 'MAG / Stalker',
    SmartImportKind.unsupported => 'Unsupported source',
  };

  String get safeSummary {
    final configuration = this.configuration;
    if (configuration == null) return warning ?? displayName;
    return '${configuration.identity.value} · ${configuration.baseUrl.host}';
  }

  @override
  String toString() =>
      'SmartImportProposal(kind: $kind, stage: $stage, summary: $safeSummary)';
}

final class SmartImportDetector {
  const SmartImportDetector();

  SmartImportProposal detect(String input) {
    final raw = input.trim();
    if (raw.isEmpty) {
      throw const InvalidPlaylistFailure('Paste a provider URL or playlist.');
    }

    final upper = raw.toUpperCase();
    if (upper.startsWith('#EXTM3U')) {
      final kind = upper.startsWith('#EXTM3U8')
          ? SmartImportKind.m3u8
          : SmartImportKind.m3u;
      return SmartImportProposal(
        kind: kind,
        stage: SmartImportStage.classified,
        rawInput: raw,
        sourceText: raw,
        warning: 'A pasted playlist can be reviewed, but adding it requires an HTTP(S) source URL or an authorized local-file flow.',
      );
    }

    final pipeParts = raw.split('|').map((part) => part.trim()).toList();
    if (pipeParts.length == 3 && _isHttpUrl(pipeParts.first)) {
      return _xtreamProposal(
        raw,
        Uri.parse(pipeParts.first),
        username: pipeParts[1],
        password: pipeParts[2],
      );
    }
    if (pipeParts.length == 2 && _isHttpUrl(pipeParts.first)) {
      return _magProposal(raw, Uri.parse(pipeParts.first), pipeParts[1]);
    }

    final uri = Uri.tryParse(raw);
    if (uri == null || uri.host.isEmpty) {
      return _unsupported(raw, 'The input is not a supported URL or playlist.');
    }
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return _unsupported(
        raw,
        'Only HTTP(S) provider sources are supported here.',
      );
    }

    final lowerPath = uri.path.toLowerCase();
    final query = uri.queryParameters.map(
      (key, value) => MapEntry(key.toLowerCase(), value),
    );
    final hasXtreamCredentials =
        query['username']?.trim().isNotEmpty == true &&
        query['password']?.trim().isNotEmpty == true;
    if (lowerPath.endsWith('player_api.php') || hasXtreamCredentials) {
      final base = uri.replace(path: '/', queryParameters: const {});
      return _xtreamProposal(
        raw,
        base,
        username: query['username'],
        password: query['password'],
      );
    }
    if (_looksLikeMag(lowerPath)) {
      return _magProposal(raw, uri, query['mac'] ?? query['device']);
    }
    if (lowerPath.endsWith('.m3u8')) {
      return _urlProposal(raw, SmartImportKind.m3u8, uri);
    }
    if (lowerPath.endsWith('.m3u') || lowerPath.endsWith('.m3u_plus')) {
      return _urlProposal(raw, SmartImportKind.m3u, uri);
    }
    return _unsupported(
      raw,
      'The URL was not recognized as M3U, M3U8, Xtream, or MAG/Stalker.',
    );
  }

  SmartImportProposal _urlProposal(
    String raw,
    SmartImportKind kind,
    Uri source,
  ) => SmartImportProposal(
    kind: kind,
    stage: SmartImportStage.classified,
    rawInput: raw,
    configuration: ProviderConfiguration(
      identity: ProviderIdentity.create(_identity(source, kind)),
      type: ProviderType.m3u,
      baseUrl: source,
    ),
  );

  SmartImportProposal _xtreamProposal(
    String raw,
    Uri server, {
    String? username,
    String? password,
  }) => SmartImportProposal(
    kind: SmartImportKind.xtream,
    stage: SmartImportStage.classified,
    rawInput: raw,
    configuration: ProviderConfiguration(
      identity: ProviderIdentity.create(
        _identity(server, SmartImportKind.xtream),
      ),
      type: ProviderType.xtream,
      baseUrl: server,
    ),
    credentials: ProviderCredentials(
      username: username?.trim(),
      password: password,
    ),
  );

  SmartImportProposal _magProposal(String raw, Uri portal, String? mac) {
    final normalized = portal.replace(queryParameters: const {});
    return SmartImportProposal(
      kind: SmartImportKind.magStalker,
      stage: SmartImportStage.classified,
      rawInput: raw,
      configuration: ProviderConfiguration(
        identity: ProviderIdentity.create(
          _identity(normalized, SmartImportKind.magStalker),
        ),
        type: ProviderType.magStalker,
        baseUrl: normalized,
        transport: const ProviderTransportMetadata(),
      ),
      credentials: ProviderCredentials(macAddress: mac?.trim()),
      warning: mac == null || mac.trim().isEmpty
          ? 'MAG setup requires a MAC address before validation.'
          : 'MAG/Stalker cannot be added in this build: production transport requires an authorized portal-specific implementation, which is not verified.',
    );
  }

  SmartImportProposal _unsupported(String raw, String warning) =>
      SmartImportProposal(
        kind: SmartImportKind.unsupported,
        stage: SmartImportStage.classified,
        rawInput: raw,
        warning: warning,
      );

  bool _isHttpUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.host.isNotEmpty &&
        (uri.scheme == 'http' || uri.scheme == 'https');
  }

  bool _looksLikeMag(String path) =>
      path.contains('stalker_portal') ||
      path.contains('portal.php') ||
      path == '/c' ||
      path.startsWith('/c/');

  String _identity(Uri uri, SmartImportKind kind) {
    final host = uri.host.toLowerCase();
    final port = uri.hasPort ? ':${uri.port}' : '';
    final suffix = switch (kind) {
      SmartImportKind.m3u || SmartImportKind.m3u8 => 'm3u',
      SmartImportKind.xtream => 'xtream',
      SmartImportKind.magStalker => 'mag',
      SmartImportKind.unsupported => 'source',
    };
    return '$suffix:$host$port';
  }
}

final class SmartImportApplicationService {
  SmartImportApplicationService({
    required this.providerApplication,
    this.detector = const SmartImportDetector(),
  });

  final ProviderApplicationService providerApplication;
  final SmartImportDetector detector;

  SmartImportProposal detect(String input) => detector.detect(input);

  SmartImportProposal validate(SmartImportProposal proposal) {
    if (!proposal.isSupported) {
      throw InvalidPlaylistFailure(proposal.warning ?? 'Unsupported source.');
    }
    final configuration = proposal.configuration;
    if (configuration == null) {
      throw const InvalidPlaylistFailure(
        'A playlist source URL or authorized local-file source is required before adding.',
      );
    }
    providerApplication.validateProvider(configuration);
    final credentials = proposal.credentials;
    if (proposal.kind == SmartImportKind.xtream &&
        ((credentials?.username ?? '').trim().isEmpty ||
            (credentials?.password ?? '').isEmpty)) {
      throw const ProviderAuthenticationFailure(
        'Xtream setup requires a username and password.',
      );
    }
    if (proposal.kind == SmartImportKind.magStalker &&
        (credentials?.macAddress ?? '').trim().isEmpty) {
      throw const ProviderAuthenticationFailure(
        'MAG/Stalker setup requires a MAC address.',
      );
    }
    return SmartImportProposal(
      kind: proposal.kind,
      stage: SmartImportStage.validated,
      rawInput: proposal.rawInput,
      configuration: configuration,
      credentials: credentials,
      sourceText: proposal.sourceText,
      warning: proposal.warning,
    );
  }

  Future<ProviderSession?> add({
    required SmartImportProposal proposal,
    required ProviderFactory factory,
  }) async {
    final validated = validate(proposal);
    final credentials = validated.credentials ?? const ProviderCredentials();
    return providerApplication.registerProvider(
      configuration: validated.configuration!,
      factory: factory,
      credentials: credentials,
    );
  }
}
