import '../application/provider_architecture.dart';
import '../core/failures.dart';
import '../domain/models.dart';

final class M3uParserException extends FormatException {
  M3uParserException(super.message, [super.source, super.offset]);
}

final class M3uParsedPlaylist {
  const M3uParsedPlaylist({
    required this.channels,
    required this.streams,
    required this.transportMetadata,
  });

  final List<Channel> channels;
  final List<Stream> streams;
  final Map<String, ProviderTransportMetadata> transportMetadata;

  Stream streamFor(Channel channel) =>
      streams.firstWhere((stream) => stream.id == channel.stream!.id);
}

final class M3uEntryMapper {
  const M3uEntryMapper();

  (Channel, Stream, ProviderTransportMetadata) map({
    required String providerId,
    required String name,
    required Map<String, String> attributes,
    required String streamUrl,
    required int occurrence,
  }) {
    final baseId = (attributes['tvg-id'] ?? attributes['tvg-name'] ?? name)
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final stableId =
        '${providerId}_${baseId.isEmpty ? 'channel' : baseId}${occurrence > 1 ? '-$occurrence' : ''}';
    final stream = Stream.create(id: stableId, url: streamUrl);
    final logo = _optionalUrl(attributes['tvg-logo']);
    final channel = Channel(
      id: stableId,
      providerId: providerId,
      name: name,
      categoryId: _optionalText(attributes['group-title']),
      logoUrl: logo,
      stream: stream,
      tvgUrl: _optionalUrl(
        attributes['tvg-url'] ??
            attributes['epg-url'] ??
            attributes['x-tvg-url'],
      ),
      tvgCountry: _optionalText(attributes['tvg-country']),
      tvgLanguage: _optionalText(attributes['tvg-language']),
      catchup: _optionalText(attributes['catchup']),
      catchupSource: _optionalUrl(attributes['catchup-source']),
      isRadio: _isTruthy(attributes['radio']),
    );
    final metadata = ProviderTransportMetadata(
      userAgent: _optionalText(
        attributes['http-user-agent'] ?? attributes['user-agent'],
      ),
      referer: _optionalText(
        attributes['http-referrer'] ?? attributes['referrer'],
      ),
    );
    return (channel, stream, metadata);
  }

  bool _isTruthy(String? raw) {
    final value = raw?.trim().toLowerCase();
    return value == '1' || value == 'true' || value == 'yes';
  }

  Uri? _optionalUrl(String? raw) {
    final value = _optionalText(raw);
    if (value == null) return null;
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }
    return uri;
  }

  String? _optionalText(String? value) =>
      value?.trim().isEmpty == true ? null : value?.trim();
}

final class M3uParser {
  const M3uParser({this.maxCharacters = 50_000_000, this.maxEntries = 500_000});

  final int maxCharacters;
  final int maxEntries;

  M3uParsedPlaylist parse(String text, {required String providerId}) {
    if (text.length > maxCharacters) {
      throw M3uParserException(
        'M3U document exceeds the configured size limit.',
      );
    }
    final lines = text.replaceFirst('\ufeff', '').split(RegExp(r'\r?\n'));
    if (lines.isEmpty ||
        !lines.first.trim().toUpperCase().startsWith('#EXTM3U')) {
      throw M3uParserException(
        'An extended M3U document must start with #EXTM3U.',
      );
    }
    final channels = <Channel>[];
    final streams = <Stream>[];
    final metadata = <String, ProviderTransportMetadata>{};
    final occurrences = <String, int>{};
    ({String name, Map<String, String> attributes, int line})? pending;

    for (var index = 1; index < lines.length; index++) {
      final lineNumber = index + 1;
      final line = lines[index].trim();
      if (line.isEmpty) continue;
      if (line.toUpperCase().startsWith('#EXTINF:')) {
        if (pending != null) {
          throw M3uParserException(
            'Line ${pending.line} has no following stream URL.',
          );
        }
        final parsed = _parseExtinf(line, lineNumber);
        pending = parsed;
        continue;
      }
      if (line.startsWith('#')) continue;
      final current = pending;
      if (current == null) {
        throw M3uParserException(
          'Line $lineNumber contains a URL without #EXTINF metadata.',
        );
      }
      final baseId =
          (current.attributes['tvg-id'] ??
                  current.attributes['tvg-name'] ??
                  current.name)
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
              .replaceAll(RegExp(r'^-+|-+$'), '');
      final occurrence = (occurrences[baseId] ?? 0) + 1;
      occurrences[baseId] = occurrence;
      try {
        final result = const M3uEntryMapper().map(
          providerId: providerId,
          name: current.name,
          attributes: current.attributes,
          streamUrl: line,
          occurrence: occurrence,
        );
        channels.add(result.$1);
        streams.add(result.$2);
        metadata[result.$2.id] = result.$3;
      } on ArgumentError catch (error) {
        throw M3uParserException(
          'Line $lineNumber has an invalid stream URL: ${error.message}.',
        );
      }
      if (channels.length > maxEntries) {
        throw M3uParserException(
          'M3U document exceeds the configured entry limit.',
        );
      }
      pending = null;
    }
    if (pending != null) {
      throw M3uParserException(
        'Line ${pending.line} has no following stream URL.',
      );
    }
    return M3uParsedPlaylist(
      channels: List.unmodifiable(channels),
      streams: List.unmodifiable(streams),
      transportMetadata: Map.unmodifiable(metadata),
    );
  }

  ({String name, Map<String, String> attributes, int line}) _parseExtinf(
    String line,
    int lineNumber,
  ) {
    final payload = line.substring(line.indexOf(':') + 1);
    final separator = _firstUnquotedComma(payload);
    if (separator < 0) {
      throw M3uParserException(
        'Line $lineNumber is missing the channel-name separator.',
      );
    }
    final attributeText = payload
        .substring(0, separator)
        .replaceFirst(RegExp(r'^\s*-?\d+\s*'), '');
    final name = payload.substring(separator + 1).trim();
    final attributes = _parseAttributes(attributeText);
    final displayName = name.isEmpty
        ? (attributes['tvg-name'] ?? '').trim()
        : name;
    if (displayName.isEmpty) {
      throw M3uParserException('Line $lineNumber has no channel name.');
    }
    return (name: displayName, attributes: attributes, line: lineNumber);
  }

  int _firstUnquotedComma(String value) {
    String? quote;
    var escaped = false;
    for (var index = 0; index < value.length; index++) {
      final character = value[index];
      if (quote != null) {
        if (escaped) {
          escaped = false;
        } else if (character == '\\') {
          escaped = true;
        } else if (character == quote) {
          quote = null;
        }
      } else if (character == '"' || character == "'") {
        quote = character;
      } else if (character == ',') {
        return index;
      }
    }
    return -1;
  }

  Map<String, String> _parseAttributes(String value) {
    final attributes = <String, String>{};
    var index = 0;
    while (index < value.length) {
      while (index < value.length &&
          (value[index] == ' ' || value[index] == '\t')) {
        index++;
      }
      final keyStart = index;
      while (index < value.length &&
          value[index] != '=' &&
          value[index] != ' ') {
        index++;
      }
      if (keyStart == index || index >= value.length || value[index] != '=') {
        break;
      }
      final key = value.substring(keyStart, index).toLowerCase();
      index++;
      while (index < value.length &&
          (value[index] == ' ' || value[index] == '\t')) {
        index++;
      }
      if (index >= value.length) {
        attributes[key] = '';
        break;
      }
      final quote = value[index] == '"' || value[index] == "'"
          ? value[index++]
          : null;
      final buffer = StringBuffer();
      while (index < value.length) {
        final character = value[index++];
        if (quote != null && character == quote) break;
        if (character == '\\' &&
            index < value.length &&
            (value[index] == quote || value[index] == '\\')) {
          buffer.write(value[index++]);
        } else if (quote == null && (character == ' ' || character == '\t')) {
          break;
        } else {
          buffer.write(character);
        }
      }
      attributes[key] = buffer.toString();
    }
    return attributes;
  }
}

abstract interface class M3uSourceLoader {
  Future<String> load(Uri source);
}

final class M3uSourceAdapter {
  const M3uSourceAdapter({
    required this.loader,
    this.parser = const M3uParser(),
  });

  final M3uSourceLoader loader;
  final M3uParser parser;

  Future<M3uParsedPlaylist> load(
    Uri source, {
    required String providerId,
  }) async {
    if (source.scheme != 'http' &&
        source.scheme != 'https' &&
        source.scheme != 'file') {
      throw const InvalidPlaylistFailure(
        'M3U sources must be HTTP(S) or explicitly local file sources.',
      );
    }
    if (source.scheme == 'file' && source.path.isEmpty) {
      throw const InvalidPlaylistFailure('The local M3U source path is empty.');
    }
    return parser.parse(await loader.load(source), providerId: providerId);
  }
}
