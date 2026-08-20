import '../domain/models.dart';
import 'playback_capabilities.dart';

enum MediaCapabilityEvidence {
  documented,
  verified,
  notVerified,
  unsupported,
  blockedExternal,
}

final class MediaCapabilityQuery {
  const MediaCapabilityQuery({
    required this.platform,
    required this.providerType,
    required this.protocol,
    required this.container,
    required this.backend,
    this.videoCodec,
    this.audioCodec,
    this.security = StreamSecurityClassification.unknown,
  });

  final PlaybackPlatform platform;
  final ProviderType providerType;
  final StreamProtocol protocol;
  final StreamContainer container;
  final PlaybackBackend backend;
  final VideoCodec? videoCodec;
  final AudioCodec? audioCodec;
  final StreamSecurityClassification security;
}

final class MediaCapabilityResult {
  const MediaCapabilityResult({
    required this.query,
    required this.evidence,
    required this.reason,
    this.decoder = 'unknown',
  });

  final MediaCapabilityQuery query;
  final MediaCapabilityEvidence evidence;
  final String reason;
  final String decoder;

  bool get canAttempt =>
      evidence == MediaCapabilityEvidence.verified ||
      evidence == MediaCapabilityEvidence.notVerified;

  bool get isVerified => evidence == MediaCapabilityEvidence.verified;
}

/// Explicit media capability truth table.
///
/// This registry never claims codec support from a URL suffix. The verified
/// Web result is intentionally restricted to the existing controlled HLS
/// fixture; native media_kit rows remain documented/not-verified until target
/// decoded-frame and audio evidence exists.
final class MediaCapabilityRegistry {
  const MediaCapabilityRegistry();

  MediaCapabilityResult resolve(MediaCapabilityQuery query) {
    final unsupportedWebProtocol =
        query.platform == PlaybackPlatform.web &&
        const {
          StreamProtocol.rtsp,
          StreamProtocol.rtmp,
          StreamProtocol.rtp,
          StreamProtocol.udp,
          StreamProtocol.srt,
        }.contains(query.protocol);
    if (unsupportedWebProtocol) {
      return _result(
        query,
        MediaCapabilityEvidence.unsupported,
        'This browser platform has no selected backend for the transport.',
      );
    }

    if (query.platform == PlaybackPlatform.web &&
        query.protocol == StreamProtocol.mpegTs) {
      return _result(
        query,
        MediaCapabilityEvidence.unsupported,
        'Direct Web MPEG-TS has no browser backend; no proxy or conversion is used.',
      );
    }

    if (query.backend == PlaybackBackend.none ||
        query.protocol == StreamProtocol.unknown ||
        query.protocol == StreamProtocol.m3u) {
      return _result(
        query,
        MediaCapabilityEvidence.unsupported,
        'No media backend is selected for this media classification.',
      );
    }

    final controlledWebHls =
        query.platform == PlaybackPlatform.web &&
        query.protocol == StreamProtocol.hls &&
        query.container == StreamContainer.hls &&
        query.backend == PlaybackBackend.webHls &&
        query.security == StreamSecurityClassification.localFixture &&
        _isKnownCodec(query.videoCodec, query.audioCodec);
    if (controlledWebHls) {
      return _result(
        query,
        MediaCapabilityEvidence.verified,
        'Existing controlled Web HLS evidence observed decoded frames; production provider media remains unverified.',
        decoder: 'hls.js/MSE plus browser media decoder',
      );
    }

    if (query.backend == PlaybackBackend.webHls ||
        query.backend == PlaybackBackend.webNative) {
      return _result(
        query,
        MediaCapabilityEvidence.notVerified,
        'A browser backend exists, but this exact protocol/container/codec/security tuple lacks target decoded-frame evidence.',
        decoder: 'browser media pipeline',
      );
    }

    if (query.backend == PlaybackBackend.mediaKit) {
      return _result(
        query,
        MediaCapabilityEvidence.notVerified,
        'media_kit is the documented native candidate; this exact platform tuple lacks target decoded-frame and audio evidence.',
        decoder: 'media_kit/libmpv candidate',
      );
    }

    return _result(
      query,
      MediaCapabilityEvidence.blockedExternal,
      'An external runtime, authorized fixture, or platform prerequisite is required.',
    );
  }

  MediaCapabilityResult classifyResolvedStream(
    ResolvedStream stream, {
    required PlaybackPlatform platform,
    required PlaybackBackend backend,
  }) => resolve(
    MediaCapabilityQuery(
      platform: platform,
      providerType: _providerType(stream.providerIdentity),
      protocol: stream.protocol,
      container: stream.mediaContainer,
      backend: backend,
      videoCodec: stream.video?.codec,
      audioCodec: stream.audio?.codec,
      security: stream.security,
    ),
  );

  MediaCapabilityResult _result(
    MediaCapabilityQuery query,
    MediaCapabilityEvidence evidence,
    String reason, {
    String decoder = 'unknown',
  }) => MediaCapabilityResult(
    query: query,
    evidence: evidence,
    reason: reason,
    decoder: decoder,
  );

  bool _isKnownCodec(VideoCodec? video, AudioCodec? audio) =>
      (video == null || video != VideoCodec.unknown) &&
      (audio == null || audio != AudioCodec.unknown);

  ProviderType _providerType(String providerIdentity) =>
      providerIdentity.startsWith('xtream')
      ? ProviderType.xtream
      : ProviderType.m3u;
}

final class MediaCapabilities {
  const MediaCapabilities({
    this.hls = false,
    this.mpegTs = false,
    this.mp4 = false,
    this.audio = false,
    this.subtitles = false,
    this.multiAudio = false,
    this.multiSubtitle = false,
    this.adaptiveBitrate = false,
  });

  final bool hls;
  final bool mpegTs;
  final bool mp4;
  final bool audio;
  final bool subtitles;
  final bool multiAudio;
  final bool multiSubtitle;
  final bool adaptiveBitrate;
}
