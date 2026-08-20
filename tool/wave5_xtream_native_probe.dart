import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/network_transports.dart';
import 'package:samo_iptv_player/infrastructure/xtream.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  final fixturePath =
      Platform.environment['WAVE5_TS_FIXTURE'] ??
      'build/wave4-fixtures/synthetic-h264-aac.ts';
  final outputPath = Platform.environment['WAVE5_OUTPUT'];
  if (outputPath == null || outputPath.isEmpty) {
    stderr.writeln('WAVE5_OUTPUT is required.');
    exitCode = 64;
    return;
  }
  final fixture = File(fixturePath);
  if (!fixture.existsSync()) {
    stderr.writeln('Synthetic fixture not found: $fixturePath');
    exitCode = 66;
    return;
  }

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final serverUri = Uri.parse('http://127.0.0.1:${server.port}');
  final fixtureBytes = await fixture.readAsBytes();
  final startedAt = DateTime.now().toUtc();
  final expiration = startedAt.add(const Duration(days: 30));
  final expirationSeconds = expiration.millisecondsSinceEpoch ~/ 1000;
  final nowSeconds = startedAt.millisecondsSinceEpoch ~/ 1000;
  const username = 'wave5-user';
  const syntheticPassword = 'synthetic-only';

  Future<void> writeJson({
    required HttpResponse response,
    required Object value,
  }) async {
    response.headers.contentType = ContentType.json;
    response.write(jsonEncode(value));
    await response.close();
  }

  Future<void> handle(HttpRequest request) async {
    if (request.uri.path == '/player_api.php') {
      final action = request.uri.queryParameters['action'];
      switch (action) {
        case null:
          await writeJson(
            response: request.response,
            value: {
              'user_info': {
                'auth': 1,
                'username': username,
                'status': 'Active',
                'exp_date': expirationSeconds,
                'is_trial': 0,
                'created_at': nowSeconds,
                'active_cons': 1,
                'max_connections': 2,
              },
              'server_info': {
                'url': serverUri.toString(),
                'host': '127.0.0.1',
                'http_port': server.port,
                'timezone': 'UTC',
                'time_now_ts': nowSeconds,
                'server_name': 'Wave 5 Synthetic Xtream',
                'version': 'synthetic-1',
                'capabilities': ['live', 'vod', 'series', 'epg'],
              },
              'status': 'Active',
            },
          );
          return;
        case 'get_live_categories':
          await writeJson(
            response: request.response,
            value: [
              {'category_id': '10', 'category_name': 'Synthetic Live'},
            ],
          );
          return;
        case 'get_live_streams':
          await writeJson(
            response: request.response,
            value: [
              {
                'stream_id': '1',
                'name': 'Synthetic News',
                'category_id': '10',
                'container_extension': 'ts',
                'stream_icon': '',
              },
            ],
          );
          return;
        case 'get_vod_streams':
          await writeJson(
            response: request.response,
            value: [
              {
                'stream_id': '2',
                'name': 'Synthetic Movie',
                'category_id': '20',
                'container_extension': 'ts',
                'year': '2026',
                'plot': 'Synthetic authorized fixture',
              },
            ],
          );
          return;
        case 'get_series':
          await writeJson(
            response: request.response,
            value: [
              {
                'series_id': '3',
                'name': 'Synthetic Series',
                'year': '2026',
                'plot': 'Synthetic authorized fixture',
              },
            ],
          );
          return;
        case 'get_series_info':
          await writeJson(
            response: request.response,
            value: {
              'seasons': [
                {'season_number': 1, 'name': 'Season 1'},
              ],
              'episodes': {
                '1': [
                  {
                    'id': '31',
                    'episode_num': 1,
                    'title': 'Episode 1',
                    'container_extension': 'ts',
                  },
                ],
              },
            },
          );
          return;
        case 'get_short_epg':
          await writeJson(
            response: request.response,
            value: {
              'epg_listings': [
                {
                  'id': 'epg-1',
                  'start_timestamp': nowSeconds,
                  'stop_timestamp': nowSeconds + 1800,
                  'title': 'Synthetic Programme',
                  'description': 'Synthetic EPG fixture',
                  'category': 'News',
                },
              ],
            },
          );
          return;
        case 'get_vod_info':
          await writeJson(
            response: request.response,
            value: {
              'info': {'name': 'Synthetic Movie', 'movie_image': ''},
              'movie_data': {'stream_id': '2', 'container_extension': 'ts'},
            },
          );
          return;
        case 'get_simple_data_table':
          await writeJson(
            response: request.response,
            value: {
              'success': true,
              'stream_id': request.uri.queryParameters['stream_id'],
            },
          );
          return;
        default:
          await writeJson(response: request.response, value: {});
          return;
      }
    }

    if (request.uri.path.startsWith('/live/') ||
        request.uri.path.startsWith('/movie/') ||
        request.uri.path.startsWith('/series/')) {
      request.response.headers.contentType = ContentType('video', 'mp2t');
      request.response.headers.contentLength = fixtureBytes.length;
      request.response.add(fixtureBytes);
      await request.response.close();
      return;
    }

    request.response.statusCode = HttpStatus.notFound;
    await request.response.close();
  }

  final subscription = server.listen(handle);
  final provider = Provider.create(
    id: 'wave5-synthetic',
    name: 'Wave 5 Synthetic Xtream',
    type: ProviderType.xtream,
    baseUrl: serverUri.toString(),
    capabilities: const {
      ProviderCapability.liveTv,
      ProviderCapability.movies,
      ProviderCapability.series,
      ProviderCapability.epg,
      ProviderCapability.serverInfo,
      ProviderCapability.accountInfo,
      ProviderCapability.expiration,
    },
  );
  final adapter = XtreamAdapter(
    provider: provider,
    transport: HttpXtreamTransport(client: http.Client()),
  );
  final observations = <String, Object?>{
    'syntheticServer': true,
    'serverHost': '127.0.0.1',
    'serverPort': server.port,
    'authenticated': false,
    'serverInfo': <String, Object?>{},
    'accountInfo': <String, Object?>{},
    'expiration': <String, Object?>{},
    'capabilities': <String>[],
    'catalogue': <String, Object?>{},
    'epgCount': 0,
    'streamResolution': <String, Object?>{},
    'media': <String, Object?>{},
    'controls': <String, bool>{
      'pause': false,
      'seek': false,
      'resume': false,
      'stop': false,
    },
    'bufferingEvents': <String>[],
    'errors': <String>[],
    'disposed': false,
  };

  final player = Player();
  final videoController = VideoController(player);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 320,
        height: 180,
        child: Video(controller: videoController),
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 500));

  var frameCount = 0;
  var frameProbeInFlight = false;
  String? firstFrameAtUtc;
  String? firstAudioAtUtc;
  final subscriptions = <StreamSubscription<Object?>>[];
  final media = observations['media']! as Map<String, Object?>;
  final bufferingEvents = observations['bufferingEvents']! as List<String>;
  final errors = observations['errors']! as List<String>;
  final controls = observations['controls']! as Map<String, bool>;

  Future<void> probeFrame() async {
    if (frameProbeInFlight || player.state.width == null) return;
    if ((player.state.width ?? 0) <= 0 || (player.state.height ?? 0) <= 0) {
      return;
    }
    frameProbeInFlight = true;
    try {
      final bytes = await player.screenshot(format: 'image/jpeg');
      if (bytes != null && bytes.isNotEmpty) {
        frameCount += 1;
        media['decodedFrameCount'] = frameCount;
        firstFrameAtUtc ??= DateTime.now().toUtc().toIso8601String();
      }
    } catch (error) {
      errors.add('screenshot:${error.runtimeType}');
    } finally {
      frameProbeInFlight = false;
    }
  }

  subscriptions.add(
    player.stream.videoParams.listen((params) {
      media['video'] = {
        'width': params.w,
        'height': params.h,
        'rotate': params.rotate,
        'aspect': params.aspect,
      };
      unawaited(probeFrame());
    }),
  );
  subscriptions.add(
    player.stream.audioParams.listen((params) {
      media['audioInitialized'] = true;
      media['audio'] = {
        'format': params.format,
        'channels': params.channels,
        'channelCount': params.channelCount,
        'sampleRate': params.sampleRate,
      };
      firstAudioAtUtc ??= DateTime.now().toUtc().toIso8601String();
    }),
  );
  subscriptions.add(
    player.stream.buffering.listen((value) {
      bufferingEvents.add(value ? 'started' : 'ended');
    }),
  );
  subscriptions.add(
    player.stream.error.listen((value) {
      errors.add('player:$value');
    }),
  );
  subscriptions.add(
    player.stream.position.listen((_) {
      unawaited(probeFrame());
    }),
  );

  try {
    final session = await adapter.authenticate(
      const ProviderCredentials(
        username: username,
        password: syntheticPassword,
      ),
    );
    observations['authenticated'] = true;
    final account = adapter.accountInfo!;
    final serverInfo = adapter.serverInfo!;
    observations['serverInfo'] = {
      'hostname': serverInfo.hostname,
      'port': serverInfo.port,
      'protocol': serverInfo.protocol,
      'timezone': serverInfo.timezone,
      'serverTimestamp': serverInfo.serverTimestamp?.toIso8601String(),
      'status': serverInfo.status,
    };
    observations['accountInfo'] = {
      'username': account.username,
      'status': account.status,
      'isTrial': account.isTrial,
      'activeConnections': account.activeConnections,
      'maxConnections': account.maxConnections,
      'sessionIdPresent': session.sessionId.isNotEmpty,
    };
    observations['expiration'] = {
      'expiresAt': account.expiresAt?.toIso8601String(),
      'timezone': account.expirationTimezone,
    };
    observations['capabilities'] =
        adapter.capabilities.map((value) => value.name).toList()..sort();

    final categories = await adapter.getCategories();
    final channels = await adapter.getLiveChannels(
      categoryId: categories.first.id,
    );
    final movies = await adapter.getMovies();
    final series = await adapter.getSeries();
    final seasons = await adapter.getSeasons(series.first.id);
    final episodes = await adapter.getEpisodes(seasons.first.id);
    final epg = await adapter.getEpg(channels.first.id.split(':').last);
    observations['catalogue'] = {
      'liveCategories': categories.length,
      'liveChannels': channels.length,
      'movies': movies.length,
      'series': series.length,
      'seasons': seasons.length,
      'episodes': episodes.length,
    };
    observations['epgCount'] = epg.length;

    final resolved = await adapter.resolveStream(
      PlaybackRequest(
        providerId: provider.id,
        contentId: channels.first.id,
        itemType: 'live',
        stream: channels.first.stream!,
      ),
    );
    final resolvedStream = resolved.resolvedStream!;
    observations['streamResolution'] = {
      'protocol': resolvedStream.protocol.name,
      'container': resolvedStream.mediaContainer.name,
      'streamType': resolvedStream.streamType.name,
      'redactedOrigin': resolvedStream.redactedUri.toString(),
      'providerIdentity': resolvedStream.providerIdentity,
      'contentIdentity': resolvedStream.contentIdentity,
    };
    media['backend'] = 'media_kit/libmpv';
    media['sourceProtocol'] = resolvedStream.protocol.name;
    media['sourceContainer'] = resolvedStream.mediaContainer.name;

    await player.open(Media(resolved.stream.url!.toString()), play: false);
    media['openCompleted'] = true;
    await player.play();
    media['playCompleted'] = true;
    final deadline = DateTime.now().add(const Duration(seconds: 4));
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await probeFrame();
    }
    await player.pause();
    controls['pause'] = true;
    await player.seek(const Duration(seconds: 1));
    controls['seek'] = true;
    await player.play();
    controls['resume'] = true;
    await Future<void>.delayed(const Duration(milliseconds: 750));
    await probeFrame();
    await player.stop();
    controls['stop'] = true;
  } catch (error) {
    errors.add('operation:${error.runtimeType}');
  } finally {
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
    await player.dispose();
    observations['disposed'] = true;
    await subscription.cancel();
    await server.close(force: true);
  }

  media['firstFrameAtUtc'] = firstFrameAtUtc;
  media['firstAudioAtUtc'] = firstAudioAtUtc;
  observations['finishedAtUtc'] = DateTime.now().toUtc().toIso8601String();
  await File(outputPath)
      .writeAsString(const JsonEncoder.withIndent('  ').convert(observations));
  exit(0);
}
