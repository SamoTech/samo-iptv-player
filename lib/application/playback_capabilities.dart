import '../domain/models.dart';
import 'media_capability_registry.dart';

/// Target platform used for capability resolution. It is explicit so tests do
/// not infer native support from the host running the test suite.
enum PlaybackPlatform { web, android, ios, windows, macos, linux }

enum PlaybackCapabilityStatus {
  verified,
  partial,
  notVerified,
  unsupported,
  blockedExternal,
}

enum PlaybackBackend { mediaKit, webNative, webHls, none }

final class PlaybackCapabilities {
  const PlaybackCapabilities({
    required this.platform,
    required this.protocol,
    required this.backend,
    required this.status,
    this.http = false,
    this.https = false,
    this.hls = false,
    this.mpegTs = false,
    this.rtsp = false,
    this.rtmp = false,
    this.rtp = false,
    this.udp = false,
    this.srt = false,
    this.subtitles = false,
    this.multipleAudioTracks = false,
    this.adaptiveBitrate = false,
    this.live = false,
    this.vod = false,
    this.seek = false,
    this.hardwareAcceleration = false,
  });

  final PlaybackPlatform platform;
  final StreamProtocol protocol;
  final PlaybackBackend backend;
  final PlaybackCapabilityStatus status;
  final bool http;
  final bool https;
  final bool hls;
  final bool mpegTs;
  final bool rtsp;
  final bool rtmp;
  final bool rtp;
  final bool udp;
  final bool srt;
  final bool subtitles;
  final bool multipleAudioTracks;
  final bool adaptiveBitrate;
  final bool live;
  final bool vod;
  final bool seek;
  final bool hardwareAcceleration;

  bool get isAvailable => backend != PlaybackBackend.none;
}

final class PlaybackBackendSelection {
  const PlaybackBackendSelection({
    required this.stream,
    required this.capabilities,
    required this.reason,
    this.evidence,
    this.mediaCapability,
  });

  final ResolvedStream stream;
  final PlaybackCapabilities capabilities;
  final String reason;
  final String? evidence;
  final MediaCapabilityResult? mediaCapability;

  PlaybackCapabilityStatus get status => capabilities.status;
  PlaybackBackend get backend => capabilities.backend;
  bool get isSupported => status == PlaybackCapabilityStatus.verified;
  bool get isUnavailable => backend == PlaybackBackend.none;
}

/// Resolves a stream to an explicitly classified backend outcome.
///
/// The resolver deliberately returns `mediaKit` with `notVerified` or
/// `partial` where the package/architecture is a candidate but target runtime
/// evidence is missing. Only explicit browser transport boundaries return
/// `unsupported` with no backend.
final class PlaybackCapabilityResolver {
  const PlaybackCapabilityResolver();

  PlaybackCapabilities resolve(
    ResolvedStream stream, {
    required PlaybackPlatform platform,
  }) {
    final protocol = stream.protocol;
    final webUnsupported =
        platform == PlaybackPlatform.web &&
        const {
          StreamProtocol.rtsp,
          StreamProtocol.rtmp,
          StreamProtocol.rtp,
          StreamProtocol.udp,
          StreamProtocol.srt,
        }.contains(protocol);

    if (webUnsupported) {
      return PlaybackCapabilities(
        platform: platform,
        protocol: protocol,
        backend: PlaybackBackend.none,
        status: PlaybackCapabilityStatus.unsupported,
        live: stream.streamType == StreamType.live,
        vod: stream.streamType == StreamType.vod,
      );
    }

    if (protocol == StreamProtocol.unknown || protocol == StreamProtocol.m3u) {
      return PlaybackCapabilities(
        platform: platform,
        protocol: protocol,
        backend: PlaybackBackend.none,
        status: PlaybackCapabilityStatus.unsupported,
      );
    }

    final isWeb = platform == PlaybackPlatform.web;
    final isWebProgressive =
        isWeb &&
        (protocol == StreamProtocol.http || protocol == StreamProtocol.https) &&
        stream.mediaContainer == StreamContainer.mp4;
    final verifiedWebProgressive =
        isWebProgressive &&
        stream.security == StreamSecurityClassification.localFixture;
    final webHlsBackend = isWeb && protocol == StreamProtocol.hls;
    final directWebMpegTs = isWeb && protocol == StreamProtocol.mpegTs;
    final verifiedWebHls =
        webHlsBackend &&
        stream.security == StreamSecurityClassification.localFixture;
    final status = verifiedWebProgressive || verifiedWebHls
        ? PlaybackCapabilityStatus.verified
        : webHlsBackend
        ? PlaybackCapabilityStatus.partial
        : PlaybackCapabilityStatus.notVerified;
    final backend = webHlsBackend
        ? PlaybackBackend.webHls
        : isWebProgressive
        ? PlaybackBackend.webNative
        : directWebMpegTs
        ? PlaybackBackend.none
        : PlaybackBackend.mediaKit;

    return PlaybackCapabilities(
      platform: platform,
      protocol: protocol,
      backend: backend,
      status: status,
      http: protocol == StreamProtocol.http,
      https: protocol == StreamProtocol.https,
      hls: protocol == StreamProtocol.hls,
      mpegTs: protocol == StreamProtocol.mpegTs,
      rtsp: protocol == StreamProtocol.rtsp,
      rtmp: protocol == StreamProtocol.rtmp,
      rtp: protocol == StreamProtocol.rtp,
      udp: protocol == StreamProtocol.udp,
      srt: protocol == StreamProtocol.srt,
      subtitles: stream.subtitle != null,
      multipleAudioTracks: false,
      adaptiveBitrate: protocol == StreamProtocol.hls,
      live: stream.streamType == StreamType.live,
      vod: stream.streamType == StreamType.vod,
      seek: stream.streamType == StreamType.vod,
      hardwareAcceleration: !isWeb,
    );
  }
}

abstract interface class PlaybackBackendSelector {
  PlaybackBackendSelection select(
    ResolvedStream stream, {
    required PlaybackPlatform platform,
  });
}

final class PlaybackBackendResolver implements PlaybackBackendSelector {
  const PlaybackBackendResolver({
    this.capabilityResolver = const PlaybackCapabilityResolver(),
    this.mediaCapabilityRegistry = const MediaCapabilityRegistry(),
  });

  final PlaybackCapabilityResolver capabilityResolver;
  final MediaCapabilityRegistry mediaCapabilityRegistry;

  @override
  PlaybackBackendSelection select(
    ResolvedStream stream, {
    required PlaybackPlatform platform,
  }) => resolve(stream, platform: platform);

  PlaybackBackendSelection resolve(
    ResolvedStream stream, {
    required PlaybackPlatform platform,
  }) {
    final capabilities = capabilityResolver.resolve(stream, platform: platform);
    final mediaCapability = mediaCapabilityRegistry.classifyResolvedStream(
      stream,
      platform: platform,
      backend: capabilities.backend,
    );
    final reason = switch (capabilities.status) {
      PlaybackCapabilityStatus.verified =>
        capabilities.backend == PlaybackBackend.webHls
            ? 'The Web HLS backend has bounded decoded-frame verification for the controlled local fixture; production IPTV HLS remains unverified.'
            : capabilities.backend == PlaybackBackend.webNative
            ? 'The browser-native Web video backend has bounded verification for the controlled local MP4 fixture.'
            : 'The selected media_kit path has bounded verification for this protocol/platform classification.',

      PlaybackCapabilityStatus.partial =>
        capabilities.backend == PlaybackBackend.webHls
            ? 'The Web HLS backend is evidence-justified, but this non-fixture stream lacks bounded application decoded-frame evidence.'
            : 'The selected media_kit path has transport or parser evidence but no decoded-frame proof for this protocol/platform.',

      PlaybackCapabilityStatus.notVerified =>
        capabilities.backend == PlaybackBackend.none
            ? 'Direct MPEG-TS is not verified on Web; no direct browser backend was selected.'
            : capabilities.backend == PlaybackBackend.webNative
            ? 'The browser-native Web video backend is a candidate, but this progressive stream lacks target runtime decoded-frame evidence.'
            : 'media_kit is the primary backend candidate, but this protocol/platform lacks target runtime decoded-frame evidence.',
      PlaybackCapabilityStatus.unsupported => 'This protocol is unavailable on the selected platform; no backend was selected.',
      PlaybackCapabilityStatus.blockedExternal => 'An external provider or runtime prerequisite blocks backend verification.',
    };
    return PlaybackBackendSelection(
      stream: stream,
      capabilities: capabilities,
      reason: reason,
      evidence: _evidenceFor(capabilities),
      mediaCapability: mediaCapability,
    );
  }

  String? _evidenceFor(PlaybackCapabilities capabilities) =>
      switch (capabilities.status) {
        PlaybackCapabilityStatus.verified =>
          capabilities.backend == PlaybackBackend.webHls
              ? 'Controlled Web HLS fixture decoded-frame evidence: 320×180 frames observed through WebHlsPlaybackEngine; production IPTV HLS remains NOT_VERIFIED.'
              : capabilities.backend == PlaybackBackend.webNative
              ? 'Controlled Web MP4 decoded-frame evidence through the browser-native video backend; bounded to HTTP(S) progressive media.'
              : 'Controlled Web MP4 decoded-frame evidence; bounded to HTTP(S) progressive media.',

        PlaybackCapabilityStatus.partial =>
          capabilities.backend == PlaybackBackend.webHls
              ? 'Web HLS backend is implemented, but this non-fixture path lacks application decoded-frame evidence.'
              : 'Controlled HLS manifest/segment transport evidence without application decoded-frame evidence.',
        PlaybackCapabilityStatus.notVerified =>
          capabilities.backend == PlaybackBackend.none
              ? 'Direct Web MPEG-TS has no selected browser backend; application decoded-frame evidence is absent.'
              : capabilities.backend == PlaybackBackend.webNative
              ? 'Browser-native Web video is the candidate backend; target runtime evidence is pending.'
              : 'Official media_kit package/platform documentation only; target runtime evidence is pending.',
        PlaybackCapabilityStatus.unsupported =>
          'Browser/platform transport boundary; no proxy or relay is used.',
        PlaybackCapabilityStatus.blockedExternal => null,
      };
}
