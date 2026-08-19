import '../domain/models.dart';

final class StreamProtocolDetection {
  const StreamProtocolDetection({
    required this.protocol,
    required this.container,
    required this.confidence,
    required this.evidence,
  });

  final StreamProtocol protocol;
  final StreamContainer container;
  final String confidence;
  final String evidence;

  @override
  String toString() =>
      'StreamProtocolDetection(protocol: $protocol, container: $container, '
      'confidence: $confidence, evidence: $evidence)';
}

/// Classifies a resolved media resource without fetching it.
///
/// Provider/control-plane protocols are intentionally not detected here. M3U
/// is a list/container and each entry must be classified independently.
final class StreamProtocolDetector {
  const StreamProtocolDetector();

  StreamProtocolDetection detect(
    Uri uri, {
    String? contentType,
    bool isPlaylist = false,
  }) {
    final scheme = uri.scheme.toLowerCase();
    final path = uri.path.toLowerCase();
    final mime = contentType?.split(';').first.trim().toLowerCase() ?? '';

    if (isPlaylist || path.endsWith('.m3u')) {
      return const StreamProtocolDetection(
        protocol: StreamProtocol.m3u,
        container: StreamContainer.unknown,
        confidence: 'explicit',
        evidence: 'playlist container/list marker',
      );
    }

    if (_isHls(path, mime)) {
      return const StreamProtocolDetection(
        protocol: StreamProtocol.hls,
        container: StreamContainer.hls,
        confidence: 'high',
        evidence: 'M3U8 path or HLS MIME type',
      );
    }

    if (_isMpegTs(path, mime)) {
      return const StreamProtocolDetection(
        protocol: StreamProtocol.mpegTs,
        container: StreamContainer.mpegTs,
        confidence: 'high',
        evidence: 'MPEG-TS path or video/mp2t MIME type',
      );
    }

    return switch (scheme) {
      'http' => StreamProtocolDetection(
        protocol: StreamProtocol.http,
        container: _containerForPath(path),
        confidence: 'scheme',
        evidence: 'HTTP URI scheme without a stronger media hint',
      ),
      'https' => StreamProtocolDetection(
        protocol: StreamProtocol.https,
        container: _containerForPath(path),
        confidence: 'scheme',
        evidence: 'HTTPS URI scheme without a stronger media hint',
      ),
      'rtsp' => const StreamProtocolDetection(
        protocol: StreamProtocol.rtsp,
        container: StreamContainer.unknown,
        confidence: 'scheme',
        evidence: 'RTSP URI scheme',
      ),
      'rtmp' || 'rtmps' => const StreamProtocolDetection(
        protocol: StreamProtocol.rtmp,
        container: StreamContainer.flv,
        confidence: 'scheme',
        evidence: 'RTMP URI scheme',
      ),
      'rtp' => const StreamProtocolDetection(
        protocol: StreamProtocol.rtp,
        container: StreamContainer.unknown,
        confidence: 'scheme',
        evidence: 'RTP URI scheme',
      ),
      'udp' => const StreamProtocolDetection(
        protocol: StreamProtocol.udp,
        container: StreamContainer.unknown,
        confidence: 'scheme',
        evidence: 'UDP URI scheme',
      ),
      'srt' => const StreamProtocolDetection(
        protocol: StreamProtocol.srt,
        container: StreamContainer.unknown,
        confidence: 'scheme',
        evidence: 'SRT URI scheme',
      ),
      _ => const StreamProtocolDetection(
        protocol: StreamProtocol.unknown,
        container: StreamContainer.unknown,
        confidence: 'none',
        evidence: 'no supported protocol marker',
      ),
    };
  }

  StreamContainer _containerForPath(String path) => path.endsWith('.mp4')
      ? StreamContainer.mp4
      : path.endsWith('.fmp4')
      ? StreamContainer.fmp4
      : path.endsWith('.mkv')
      ? StreamContainer.mkv
      : path.endsWith('.flv')
      ? StreamContainer.flv
      : path.endsWith('.webm')
      ? StreamContainer.webm
      : StreamContainer.unknown;

  bool _isHls(String path, String mime) =>
      path.endsWith('.m3u8') ||
      mime == 'application/vnd.apple.mpegurl' ||
      mime == 'application/x-mpegurl' ||
      mime == 'audio/mpegurl' ||
      mime == 'audio/x-mpegurl';

  bool _isMpegTs(String path, String mime) =>
      path.endsWith('.ts') || mime == 'video/mp2t';
}
