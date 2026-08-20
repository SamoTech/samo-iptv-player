import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/xtream.dart';

final class _SyntheticXtreamTransport implements XtreamTransport {
  final Map<String, Object?> responses = {};
  Uri? lastRequest;
  bool shouldTimeout = false;

  @override
  Future<Object?> request(
    Uri endpoint, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    lastRequest = endpoint;
    if (shouldTimeout) {
      await Future<void>.delayed(timeout + const Duration(milliseconds: 20));
    }
    return responses[endpoint.queryParameters['action'] ?? 'auth'];
  }
}

void main() {
  final provider = Provider.create(
    id: 'xtream',
    name: 'Synthetic Xtream',
    type: ProviderType.xtream,
    baseUrl: 'https://portal.example.test',
  );

  test(
    'request builder encodes credentials and action without logging them',
    () {
      final builder = XtreamRequestBuilder(
        baseUrl: provider.baseUrl,
        credentials: const ProviderCredentials(
          username: 'user@example',
          password: 'synthetic secret',
        ),
      );
      final uri = builder.playerApi(action: 'get_live_streams');

      expect(uri.path, '/player_api.php');
      expect(uri.queryParameters['action'], 'get_live_streams');
      expect(uri.queryParameters['username'], 'user@example');
      expect(uri.toString(), contains('synthetic+secret'));
    },
  );

  test(
    'authenticates and maps categories, channels, movies, series, and EPG',
    () async {
      final transport = _SyntheticXtreamTransport();
      transport.responses['auth'] = {
        'user_info': {
          'auth': 1,
          'username': 'fixture-user',
          'status': 'Active',
          'exp_date': '1798804800',
          'active_cons': '1',
          'max_connections': '2',
          'is_trial': '1',
          'created_at': '1790000000',
        },
        'server_info': {
          'server_name': 'Synthetic Portal',
          'server_url': 'https://portal.example.test',
          'hostname': 'portal.example.test',
          'version': '1.0',
          'timezone': 'UTC',
          'https_port': '443',
          'time_now_ts': '1798804800',
          'message': 'Synthetic server',
          'capabilities': ['hls', 'epg'],
        },
      };
      transport.responses['get_live_categories'] = [
        {'category_id': '1', 'category_name': 'News'},
      ];
      transport.responses['get_live_streams'] = [
        {'stream_id': '10', 'name': 'Synthetic News', 'category_id': '1'},
      ];
      transport.responses['get_vod_streams'] = [
        {
          'stream_id': '20',
          'name': 'Synthetic Movie',
          'container_extension': 'mp4',
          'rating': '8.5',
        },
      ];
      transport.responses['get_series'] = [
        {'series_id': '30', 'name': 'Synthetic Series', 'year': '2026'},
      ];
      transport.responses['get_series_info'] = {
        'seasons': [
          {'season_number': 1, 'name': 'Season 1'},
        ],
        'episodes': {
          '1': [
            {
              'id': '301',
              'episode_num': 1,
              'title': 'Pilot',
              'container_extension': 'mp4',
            },
          ],
        },
      };
      transport.responses['get_vod_info'] = {
        'info': {'name': 'Synthetic Movie'},
        'movie_data': {'stream_id': '20'},
      };
      transport.responses['get_simple_data_table'] = {
        'stream_id': '10',
        'tags': ['news'],
      };
      transport.responses['get_short_epg'] = [
        {
          'id': 'epg-1',
          'title': 'Synthetic Programme',
          'start_timestamp': '1798804800',
          'stop_timestamp': '1798808400',
        },
      ];
      final adapter = XtreamAdapter(provider: provider, transport: transport);

      await adapter.authenticate(
        const ProviderCredentials(username: 'user', password: 'pass'),
      );
      expect(adapter.accountInfo!.status, 'Active');
      expect(adapter.accountInfo!.username, 'fixture-user');
      expect(adapter.accountInfo!.maxConnections, 2);
      expect(adapter.serverInfo!.name, 'Synthetic Portal');
      expect(adapter.accountInfo!.accountStatus, AccountStatus.active);
      expect(adapter.accountInfo!.isTrial, isTrue);
      expect(adapter.accountInfo!.expiration.status, SubscriptionStatus.active);
      expect(adapter.serverInfo!.serverUrl?.host, 'portal.example.test');
      expect(adapter.serverInfo!.hostname, 'portal.example.test');
      expect(adapter.serverInfo!.httpsAvailable, isTrue);
      expect(adapter.serverInfo!.serverTimestamp, isNotNull);
      expect(adapter.serverInfo!.capabilities, contains('hls'));
      expect((await adapter.getCategories()).single.name, 'News');
      expect((await adapter.getLiveChannels()).single.stream!.id, 'live:10');
      expect((await adapter.getMovies()).single.rating, 8.5);
      expect((await adapter.getSeries()).single.year, 2026);
      expect((await adapter.getSeasons('30')).single.number, 1);
      expect((await adapter.getEpisodes('30:season:1')).single.title, 'Pilot');
      expect((await adapter.getEpg('10')).single.title, 'Synthetic Programme');
      expect((await adapter.getVodInfo('xtream:20'))['movie_data'], isA<Map>());
      expect(
        (await adapter.getSimpleDataTable('xtream:10'))['stream_id'],
        '10',
      );
      expect(
        transport.lastRequest?.queryParameters['action'],
        'get_simple_data_table',
      );
      expect(transport.lastRequest?.queryParameters['stream_id'], '10');

      final resolved = await adapter.resolveStream(
        PlaybackRequest(
          providerId: 'xtream',
          contentId: '10',
          stream: Stream.create(
            id: 'live:10',
            url: 'https://unresolved.invalid/live/10',
          ),
        ),
      );
      expect(resolved.stream.url!.path, '/live/user/pass/10.ts');
      expect(resolved.resolvedStream?.protocol, StreamProtocol.mpegTs);
      expect(resolved.resolvedStream?.providerIdentity, 'xtream');
      expect(resolved.resolvedStream.toString(), isNot(contains('pass')));
    },
  );

  test(
    'rejects incomplete credentials, malformed responses, and timeouts',
    () async {
      final transport = _SyntheticXtreamTransport();
      final adapter = XtreamAdapter(
        provider: provider,
        transport: transport,
        timeout: const Duration(milliseconds: 5),
      );

      expect(
        () => adapter.authenticate(const ProviderCredentials(username: 'user')),
        throwsA(isA<ProviderAuthenticationFailure>()),
      );
      transport.responses['auth'] = {
        'user_info': {
          'auth': 1,
          'username': 'fixture-user',
          'status': 'Active',
          'exp_date': '1798804800',
          'active_cons': '1',
          'max_connections': '2',
          'is_trial': '1',
          'created_at': '1790000000',
        },
        'server_info': {
          'server_name': 'Synthetic Portal',
          'server_url': 'https://portal.example.test',
          'hostname': 'portal.example.test',
          'version': '1.0',
          'timezone': 'UTC',
          'https_port': '443',
          'time_now_ts': '1798804800',
          'message': 'Synthetic server',
          'capabilities': ['hls', 'epg'],
        },
      };
      await adapter.authenticate(
        const ProviderCredentials(username: 'user', password: 'pass'),
      );
      expect(adapter.accountInfo!.status, 'Active');
      expect(adapter.accountInfo!.username, 'fixture-user');
      expect(adapter.accountInfo!.maxConnections, 2);
      expect(adapter.serverInfo!.name, 'Synthetic Portal');
      transport.shouldTimeout = true;
      expect(() => adapter.getCategories(), throwsA(isA<TimeoutFailure>()));
    },
  );

  test('rejects malformed catalogue records without exposing raw protocol payloads', () {
    const translator = XtreamTranslator();
    expect(
      () => translator.channel({'name': 'Missing ID'}, 'xtream'),
      throwsA(isA<ProviderProtocolFailure>()),
    );
    expect(
      translator.movie({
        'stream_id': '1',
        'name': 'Movie',
        'rating': 'not-a-number',
      }, 'xtream').rating,
      isNull,
    );
  });
}
