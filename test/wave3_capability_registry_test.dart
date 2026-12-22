import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/domain/domain.dart';

void main() {
  group('ExpirationInfo', () {
    final now = DateTime.utc(2026, 8, 20, 12);

    test(
      'represents unavailable expiration without a fabricated timestamp',
      () {
        final info = ExpirationInfo.from(now: now);

        expect(info.status, SubscriptionStatus.unknown);
        expect(info.expiresAt, isNull);
        expect(info.daysRemaining, isNull);
        expect(info.isNotAvailable, isTrue);
        expect(info.isExpired, isFalse);
      },
    );

    test('calculates active, expiring-soon, and expired states in UTC', () {
      final active = ExpirationInfo.from(
        now: now,
        expiresAt: now.add(const Duration(days: 30)),
        timezone: 'Europe/Sofia',
      );
      final soon = ExpirationInfo.from(
        now: now,
        expiresAt: now.add(const Duration(days: 2, hours: 3)),
      );
      final expired = ExpirationInfo.from(
        now: now,
        expiresAt: now.subtract(const Duration(minutes: 1)),
      );

      expect(active.status, SubscriptionStatus.active);
      expect(active.daysRemaining, 30);
      expect(active.timezone, 'Europe/Sofia');
      expect(soon.status, SubscriptionStatus.expiringSoon);
      expect(soon.hoursRemaining, 51);
      expect(expired.status, SubscriptionStatus.expired);
      expect(expired.daysRemaining, 0);
      expect(expired.isExpired, isTrue);
    });

    test('AccountInfo retains raw provider status and exposes typed state', () {
      final account = AccountInfo(
        providerId: 'provider-1',
        status: 'Active',
        expiresAt: DateTime.now().toUtc().add(const Duration(days: 1)),
        expirationTimezone: 'UTC',
        isTrial: true,
        activeConnections: 1,
        maxConnections: 2,
      );

      expect(account.status, 'Active');
      expect(account.accountStatus, AccountStatus.active);
      expect(account.expiration.status, SubscriptionStatus.expiringSoon);
      expect(account.isActive, isTrue);
      expect(account.isTrial, isTrue);
      expect(account.hasConnectionLimit, isTrue);
    });
  });

  test('codec metadata separates identity from runtime support evidence', () {
    const video = VideoCodecInfo(
      codec: VideoCodec.h264,
      profile: 'High',
      level: '4.1',
      bitDepth: 8,
      pixelFormat: 'yuv420p',
      decoder: DecoderMode.hardware,
      supported: true,
    );
    const audio = AudioCodecInfo(
      codec: AudioCodec.aac,
      profile: 'LC',
      language: 'eng',
      channels: 2,
      sampleRate: 48000,
      bitrate: 128000,
      decoder: DecoderMode.unknown,
      supported: false,
    );

    expect(video.codec, VideoCodec.h264);
    expect(video.decoder, DecoderMode.hardware);
    expect(video.supported, isTrue);
    expect(audio.channels, 2);
    expect(audio.sampleRate, 48000);
    expect(audio.supported, isFalse);
  });

  group('MediaCapabilityRegistry', () {
    const registry = MediaCapabilityRegistry();

    test('verifies only the existing controlled Web HLS tuple', () {
      final result = registry.resolve(
        const MediaCapabilityQuery(
          platform: PlaybackPlatform.web,
          providerType: ProviderType.m3u,
          protocol: StreamProtocol.hls,
          container: StreamContainer.hls,
          backend: PlaybackBackend.webHls,
          videoCodec: VideoCodec.h264,
          audioCodec: AudioCodec.aac,
          security: StreamSecurityClassification.localFixture,
        ),
      );

      expect(result.evidence, MediaCapabilityEvidence.verified);
      expect(result.decoder, contains('hls.js'));
      expect(result.isVerified, isTrue);
    });

    test('rejects direct Web MPEG-TS instead of claiming playback', () {
      final result = registry.resolve(
        const MediaCapabilityQuery(
          platform: PlaybackPlatform.web,
          providerType: ProviderType.xtream,
          protocol: StreamProtocol.mpegTs,
          container: StreamContainer.mpegTs,
          backend: PlaybackBackend.none,
        ),
      );

      expect(result.evidence, MediaCapabilityEvidence.unsupported);
      expect(result.canAttempt, isFalse);
      expect(result.reason, contains('no browser backend'));
    });

    test(
      'keeps native HLS as not verified until target runtime evidence exists',
      () {
        final result = registry.resolve(
          const MediaCapabilityQuery(
            platform: PlaybackPlatform.android,
            providerType: ProviderType.xtream,
            protocol: StreamProtocol.hls,
            container: StreamContainer.hls,
            backend: PlaybackBackend.mediaKit,
            videoCodec: VideoCodec.h264,
            audioCodec: AudioCodec.aac,
          ),
        );

        expect(result.evidence, MediaCapabilityEvidence.notVerified);
        expect(result.decoder, contains('media_kit'));
        expect(result.isVerified, isFalse);
      },
    );

    test('exposes provider and media capabilities as separate models', () {
      final provider = ProviderCapabilities({
        ProviderCapability.liveTv,
        ProviderCapability.accountInfo,
        ProviderCapability.expiration,
      });
      const media = MediaCapabilities(hls: true, mpegTs: false, audio: true);

      expect(provider.liveTv, isTrue);
      expect(provider.accountInfo, isTrue);
      expect(provider.expiration, isTrue);
      expect(provider.vod, isFalse);
      expect(media.hls, isTrue);
      expect(media.mpegTs, isFalse);
      expect(media.audio, isTrue);
    });
  });
}
