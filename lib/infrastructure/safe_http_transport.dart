import 'dart:async';

import 'package:http/http.dart' as http;

import '../application/operation_control.dart';
import '../core/failures.dart';

final class HttpTransportRequest {
  const HttpTransportRequest({
    required this.method,
    required this.uri,
    this.headers = const {},
    this.bodyBytes = const <int>[],
    this.contentType,
    this.timeout = const Duration(seconds: 20),
    this.maxBytes = 50 * 1024 * 1024,
    this.maxRetries = 2,
    this.baseBackoff = const Duration(milliseconds: 100),
    this.followRedirects = false,
    this.maxRedirects = 3,
    this.cancellation,
  });

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final List<int> bodyBytes;
  final String? contentType;
  final Duration timeout;
  final int maxBytes;
  final int maxRetries;
  final Duration baseBackoff;
  final bool followRedirects;
  final int maxRedirects;
  final CancellationToken? cancellation;
}

enum HttpStatusClass {
  success,
  redirect,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  rateLimited,
  serverError,
  other,
}

final class SafeHttpResponse {
  const SafeHttpResponse({
    required this.requestId,
    required this.uri,
    required this.statusCode,
    required this.headers,
    required this.bodyBytes,
    required this.attempts,
  });

  final String requestId;
  final Uri uri;
  final int statusCode;
  final Map<String, String> headers;
  final List<int> bodyBytes;
  final int attempts;

  HttpStatusClass get statusClass => classifyHttpStatus(statusCode);
  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}

HttpStatusClass classifyHttpStatus(int statusCode) {
  if (statusCode >= 200 && statusCode < 300) return HttpStatusClass.success;
  if (statusCode >= 300 && statusCode < 400) return HttpStatusClass.redirect;
  return switch (statusCode) {
    400 => HttpStatusClass.badRequest,
    401 => HttpStatusClass.unauthorized,
    403 => HttpStatusClass.forbidden,
    404 => HttpStatusClass.notFound,
    429 => HttpStatusClass.rateLimited,
    >= 500 && < 600 => HttpStatusClass.serverError,
    _ => HttpStatusClass.other,
  };
}

bool isRetryableStatus(int statusCode) =>
    statusCode == 408 || statusCode == 429 || statusCode >= 500;

final class SafeHttpTransport {
  SafeHttpTransport({
    http.Client? client,
    this.defaultMaxBytes = 50 * 1024 * 1024,
  }) : _client = client,
       _ownsDefaultClient = client == null;

  final http.Client? _client;
  final bool _ownsDefaultClient;
  final int defaultMaxBytes;

  Future<SafeHttpResponse> send(HttpTransportRequest request) async {
    final token = request.cancellation;
    token?.throwIfCancelled();
    final requestId = RequestIdGenerator.next();
    final attemptsAllowed = request.maxRetries < 0 ? 0 : request.maxRetries;
    var retry = 0;

    while (true) {
      token?.throwIfCancelled();
      try {
        final response = await _sendOnce(
          request,
          requestId: requestId,
          token: token,
        );
        if (isRetryableStatus(response.statusCode) && retry < attemptsAllowed) {
          await _backoff(request.baseBackoff, retry, token);
          retry++;
          continue;
        }
        return response;
      } on OperationCancelledFailure {
        rethrow;
      } on TimeoutException {
        if (retry < attemptsAllowed) {
          await _backoff(request.baseBackoff, retry, token);
          retry++;
          continue;
        }
        throw HttpTransportFailure(
          requestId: requestId,
          kind: 'timeout',
          retryable: true,
          message: 'HTTP request timed out (request $requestId).',
        );
      } on http.ClientException {
        if (retry < attemptsAllowed) {
          await _backoff(request.baseBackoff, retry, token);
          retry++;
          continue;
        }
        throw HttpTransportFailure(
          requestId: requestId,
          kind: 'network',
          retryable: true,
          message: 'HTTP network request failed (request $requestId).',
        );
      } on AppFailure {
        rethrow;
      } catch (_) {
        throw HttpTransportFailure(
          requestId: requestId,
          kind: 'transport',
          retryable: false,
          message: 'HTTP request failed (request $requestId).',
        );
      }
    }
  }

  Future<SafeHttpResponse> _sendOnce(
    HttpTransportRequest input, {
    required String requestId,
    required CancellationToken? token,
  }) async {
    final request = http.Request(input.method.toUpperCase(), input.uri)
      ..followRedirects = input.followRedirects
      ..maxRedirects = input.maxRedirects
      ..headers.addAll(_safeHeaders(input.headers));
    if (input.contentType != null) {
      request.headers['Content-Type'] = _cleanHeader(input.contentType!);
    }
    if (input.bodyBytes.isNotEmpty) request.bodyBytes = input.bodyBytes;

    final client = _client ?? http.Client();
    try {
      final response = await Future.any<http.StreamedResponse>([
        client.send(request).timeout(input.timeout),
        if (token != null)
          token.whenCancelled.then<http.StreamedResponse>(
            (_) => throw const OperationCancelledFailure(),
          ),
      ]);
      final maxBytes = input.maxBytes > 0 ? input.maxBytes : defaultMaxBytes;
      final bytes = <int>[];
      await for (final chunk in response.stream.timeout(input.timeout)) {
        token?.throwIfCancelled();
        bytes.addAll(chunk);
        if (bytes.length > maxBytes) {
          throw HttpTransportFailure(
            requestId: requestId,
            kind: 'response_too_large',
            retryable: false,
            statusCode: response.statusCode,
            message: 'HTTP response exceeded the configured size limit.',
          );
        }
      }
      token?.throwIfCancelled();
      return SafeHttpResponse(
        requestId: requestId,
        uri: input.uri,
        statusCode: response.statusCode,
        headers: Map.unmodifiable(response.headers),
        bodyBytes: List.unmodifiable(bytes),
        attempts: 1,
      );
    } finally {
      if (_ownsDefaultClient) client.close();
    }
  }

  Future<void> _backoff(
    Duration base,
    int retry,
    CancellationToken? token,
  ) async {
    final multiplier = 1 << retry.clamp(0, 6);
    final delay = Duration(
      milliseconds: (base.inMilliseconds * multiplier).clamp(0, 5000),
    );
    if (delay == Duration.zero) return;
    await Future.any<void>([
      Future<void>.delayed(delay),
      if (token != null)
        token.whenCancelled.then<void>((_) {
          throw const OperationCancelledFailure();
        }),
    ]);
  }

  Map<String, String> _safeHeaders(Map<String, String> headers) {
    const allowed = {'user-agent', 'referer', 'accept', 'content-type'};
    return {
      for (final entry in headers.entries)
        if (allowed.contains(entry.key.toLowerCase()))
          entry.key: _cleanHeader(entry.value),
    };
  }

  String _cleanHeader(String value) => value.replaceAll(RegExp(r'[\r\n]'), '');
}
