typedef LogSink = void Function(String line);

final class SafeLogEvent {
  const SafeLogEvent({
    required this.event,
    this.providerId,
    this.fields = const {},
  });

  final String event;
  final String? providerId;
  final Map<String, Object?> fields;
}

final class SafeLogger {
  const SafeLogger({required this.sink});

  final LogSink sink;

  void write(SafeLogEvent event) {
    final safeFields = <String, String>{};
    for (final entry in event.fields.entries) {
      safeFields[entry.key] = _redact(entry.key, entry.value?.toString() ?? '');
    }
    final provider = event.providerId == null
        ? ''
        : ' provider=${_redact('providerId', event.providerId!)}';
    final fields = safeFields.entries
        .map((entry) => '${entry.key}=${entry.value}')
        .join(' ');
    sink('[${event.event}]$provider${fields.isEmpty ? '' : ' $fields'}');
  }

  String _redact(String key, String value) {
    final normalizedKey = key.toLowerCase();
    const sensitiveNames = {
      'password',
      'token',
      'cookie',
      'authorization',
      'mac',
      'macaddress',
      'signedurl',
      'resolvedurl',
      'url',
    };
    if (sensitiveNames.contains(normalizedKey) ||
        normalizedKey.contains('secret')) {
      return '[REDACTED]';
    }
    final uri = Uri.tryParse(value);
    if (uri != null &&
        uri.host.isNotEmpty &&
        (uri.scheme == 'http' || uri.scheme == 'https')) {
      return uri.replace(queryParameters: const {}).toString();
    }
    return value.replaceAll(
      RegExp(
        r'(password|token|authorization|cookie|mac)=([^&\s]+)',
        caseSensitive: false,
      ),
      r'$1=[REDACTED]',
    );
  }
}
