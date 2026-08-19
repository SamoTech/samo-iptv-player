import '../domain/models.dart';
import 'stream_protocol.dart';

StreamType streamTypeForItemType(String itemType) =>
    switch (itemType.trim().toLowerCase()) {
      'live' || 'channel' => StreamType.live,
      'movie' || 'vod' || 'episode' || 'series' => StreamType.vod,
      _ => StreamType.unknown,
    };

final class ResolvedStreamResolver {
  const ResolvedStreamResolver({
    this.detector = const StreamProtocolDetector(),
  });

  final StreamProtocolDetector detector;

  ResolvedStream resolve({
    required String providerId,
    required String contentId,
    required Stream stream,
    required StreamType streamType,
    ProviderType? providerType,
    String? contentType,
    bool isPlaylist = false,
    StreamSecurityClassification security =
        StreamSecurityClassification.providerResolved,
  }) {
    final detection = detector.detect(
      stream.url,
      contentType: contentType,
      isPlaylist: isPlaylist,
    );
    return ResolvedStream(
      uri: stream.url,
      protocol: detection.protocol,
      mediaContainer: detection.container,
      streamType: streamType,
      providerIdentity: providerId,
      contentIdentity: contentId,
      transport: StreamTransportMetadata(
        userAgent: stream.userAgent,
        referer: stream.referer,
      ),
      capabilities: StreamCapabilities(
        adaptiveBitrate: detection.protocol == StreamProtocol.hls,
        live: streamType == StreamType.live,
        vod: streamType == StreamType.vod,
        seek: streamType == StreamType.vod,
      ),
      security: security,
    );
  }

  ProviderProtocol? providerProtocol(ProviderType? type) => switch (type) {
    ProviderType.m3u => ProviderProtocol.m3u,
    ProviderType.xtream => ProviderProtocol.xtream,
    ProviderType.magStalker => ProviderProtocol.magStalker,
    ProviderType.ministra => ProviderProtocol.ministra,
    ProviderType.trustedPlugin => ProviderProtocol.trustedPlugin,
    null => null,
  };
}
