import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/domain/xtream_models.dart';

void main() {
  final now = DateTime.utc(2026, 8, 20, 12);

  test('classifies an account as active outside the warning window', () {
    final expiration = ExpirationInfo.from(
      expiresAt: now.add(const Duration(days: 8)),
      timezone: ' UTC ',
      now: now,
    );

    expect(expiration.status, SubscriptionStatus.active);
    expect(expiration.timezone, 'UTC');
    expect(expiration.daysRemaining, 8);
    expect(expiration.hoursRemaining, 192);
    expect(expiration.isActive, isTrue);
    expect(expiration.isExpired, isFalse);
  });

  test('classifies an account as expiring soon within the warning window', () {
    final expiration = ExpirationInfo.from(
      expiresAt: now.add(const Duration(days: 2, hours: 3)),
      timezone: 'Europe/Berlin',
      now: now,
    );

    expect(expiration.status, SubscriptionStatus.expiringSoon);
    expect(expiration.daysRemaining, 2);
    expect(expiration.hoursRemaining, 51);
    expect(expiration.isActive, isTrue);
  });

  test('classifies an account as expired at and after its expiry', () {
    for (final offset in [Duration.zero, const Duration(days: -1)]) {
      final expiration = ExpirationInfo.from(
        expiresAt: now.add(offset),
        timezone: 'UTC',
        now: now,
      );

      expect(expiration.status, SubscriptionStatus.expired);
      expect(expiration.daysRemaining, 0);
      expect(expiration.hoursRemaining, 0);
      expect(expiration.isExpired, isTrue);
      expect(expiration.isActive, isFalse);
    }
  });

  test('classifies a missing timestamp as unknown and not available', () {
    final expiration = ExpirationInfo.from(timezone: '  ', now: now);

    expect(expiration.status, SubscriptionStatus.unknown);
    expect(expiration.expiresAt, isNull);
    expect(expiration.timezone, isNull);
    expect(expiration.daysRemaining, isNull);
    expect(expiration.isNotAvailable, isTrue);
  });

  test(
    'normalizes expiration to UTC while preserving the provider timezone label',
    () {
      final localInstant = DateTime.utc(2026, 8, 20, 14);
      final expiration = ExpirationInfo.from(
        expiresAt: localInstant,
        timezone: 'America/New_York',
        now: now,
      );

      expect(expiration.expiresAt!.isUtc, isTrue);
      expect(expiration.expiresAt, localInstant);
      expect(expiration.timezone, 'America/New_York');
      expect(expiration.status, SubscriptionStatus.expiringSoon);
    },
  );
}
