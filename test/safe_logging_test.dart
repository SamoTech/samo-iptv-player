import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/core/core.dart';

void main() {
  test('redacts credential and transport secrets before emission', () {
    final lines = <String>[];
    final logger = SafeLogger(sink: lines.add);

    logger.write(
      const SafeLogEvent(
        event: 'provider_request',
        providerId: 'provider-1',
        fields: {
          'username': 'safe-user',
          'password': 'secret-password',
          'token': 'secret-token',
          'authorization': 'Bearer secret-header',
          'cookie': 'session=secret-cookie',
          'macAddress': '00:11:22:33:44:55',
          'resolvedUrl':
              'https://portal.example.test/live/user/pass/1.ts?token=secret',
          'url': 'https://portal.example.test/player_api.php?password=secret',
        },
      ),
    );

    final output = lines.single;
    expect(output, contains('username=safe-user'));
    expect(output, isNot(contains('secret-password')));
    expect(output, isNot(contains('secret-token')));
    expect(output, isNot(contains('secret-header')));
    expect(output, isNot(contains('secret-cookie')));
    expect(output, isNot(contains('00:11:22:33:44:55')));
    expect(output, isNot(contains('user/pass')));
    expect(output, isNot(contains('password=secret')));
  });
}
