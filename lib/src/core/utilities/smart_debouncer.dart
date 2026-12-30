import 'dart:async';

import '../constants/smart_defaults.dart';

/// Runs only the last of several calls that follow each other quickly.
class SmartDebouncer {
  /// Creates a debouncer.
  SmartDebouncer([this.delay = SmartDefaults.searchDebounce]);

  /// Time without calls after which the last one runs.
  final Duration delay;

  Timer? _timer;

  /// Runs [action] after [delay], unless another call follows.
  void run(void Function() action) {
    _timer?.cancel();
    if (delay == Duration.zero) return action();
    _timer = Timer(delay, action);
  }

  /// Drops the waiting call.
  void cancel() => _timer?.cancel();
}
