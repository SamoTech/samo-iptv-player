import 'package:xml/xml.dart';

import '../core/failures.dart';
import '../domain/domain.dart';

final class XmltvParserException extends FormatException {
  XmltvParserException(super.message);
}

final class XmltvParser {
  const XmltvParser({
    this.maxCharacters = 10_000_000,
    this.maxEntries = 10_000,
  });

  final int maxCharacters;
  final int maxEntries;

  List<EpgEntry> parse(
    String text, {
    required Map<String, String> channelMapping,
  }) {
    if (text.length > maxCharacters) {
      throw XmltvParserException(
        'XMLTV document exceeds the configured size limit.',
      );
    }
    final XmlDocument document;
    try {
      document = XmlDocument.parse(text);
    } on XmlException {
      throw XmltvParserException(
        'XMLTV document is not well-formed or is unsafe.',
      );
    }
    if (document.rootElement.name.local != 'tv') {
      throw XmltvParserException('XMLTV document must have a tv root element.');
    }
    final entries = <EpgEntry>[];
    for (final programme in document.rootElement.findAllElements('programme')) {
      final sourceChannel = programme.getAttribute('channel')?.trim() ?? '';
      final channelId = channelMapping[sourceChannel];
      if (channelId == null) continue;
      final start = _timestamp(programme.getAttribute('start'), 'start');
      final end = _timestamp(programme.getAttribute('stop'), 'stop');
      final title = _childText(programme, 'title');
      if (title == null) {
        throw XmltvParserException('Mapped XMLTV programme is missing title.');
      }
      if (!end.isAfter(start)) {
        throw XmltvParserException(
          'Mapped XMLTV programme has an invalid schedule.',
        );
      }
      entries.add(
        EpgEntry(
          id: '$channelId:xmltv:${entries.length}:${start.toIso8601String()}',
          channelId: channelId,
          title: title,
          startsAt: start,
          endsAt: end,
          description: _childText(programme, 'desc'),
          category: _childText(programme, 'category'),
        ),
      );
      if (entries.length >= maxEntries) break;
    }
    return List.unmodifiable(entries);
  }

  DateTime _timestamp(String? raw, String field) {
    if (raw == null) {
      throw XmltvParserException('Mapped XMLTV programme is missing $field.');
    }
    final match = RegExp(r'^(\d{14})(?:\s*(Z|[+-]\d{4}))?$')
        .firstMatch(raw.trim());
    if (match == null) {
      throw XmltvParserException(
        'Mapped XMLTV programme has an invalid $field timestamp.',
      );
    }
    final digits = match.group(1)!;
    final timezone = match.group(2);
    final local = DateTime.utc(
      int.parse(digits.substring(0, 4)),
      int.parse(digits.substring(4, 6)),
      int.parse(digits.substring(6, 8)),
      int.parse(digits.substring(8, 10)),
      int.parse(digits.substring(10, 12)),
      int.parse(digits.substring(12, 14)),
    );
    if (timezone == null || timezone == 'Z' || timezone == '+0000') {
      return local;
    }
    final sign = timezone.startsWith('-') ? -1 : 1;
    final hours = int.parse(timezone.substring(1, 3));
    final minutes = int.parse(timezone.substring(3, 5));
    return local.subtract(Duration(minutes: sign * (hours * 60 + minutes)));
  }

  String? _childText(XmlElement parent, String localName) {
    for (final child in parent.childElements.where(
      (element) => element.name.local == localName,
    )) {
      final text = child.innerText.trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }
}

abstract interface class XmltvSourceLoader {
  Future<String> load(Uri source);
}

final class XmltvSourceAdapter {
  const XmltvSourceAdapter({
    required this.loader,
    this.parser = const XmltvParser(),
  });

  final XmltvSourceLoader loader;
  final XmltvParser parser;

  Future<List<EpgEntry>> load(
    Uri source, {
    required Map<String, String> channelMapping,
  }) async {
    if (source.scheme != 'file') {
      throw const InvalidPlaylistFailure(
        'XMLTV loading is limited to explicit local file sources.',
      );
    }
    if (source.path.isEmpty) {
      throw const InvalidPlaylistFailure('The XMLTV source path is empty.');
    }
    return parser.parse(
      await loader.load(source),
      channelMapping: channelMapping,
    );
  }
}
