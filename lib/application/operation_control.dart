import 'dart:async';

import '../core/failures.dart';

/// Cooperative cancellation token used by provider and transport operations.
/// Implementations must also guard every state mutation with a generation check.
final class CancellationToken {
  final _completer = Completer<void>();
  var _cancelled = false;

  bool get isCancelled => _cancelled;
  Future<void> get whenCancelled => _completer.future;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _completer.complete();
  }

  void throwIfCancelled() {
    if (_cancelled) throw const OperationCancelledFailure();
  }
}

final class RequestIdGenerator {
  RequestIdGenerator._();

  static var _counter = 0;

  static String next() {
    _counter++;
    final timestamp = DateTime.now()
        .toUtc()
        .microsecondsSinceEpoch
        .toRadixString(16);
    return 'req-$timestamp-${_counter.toRadixString(16)}';
  }
}
