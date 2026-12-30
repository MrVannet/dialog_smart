import 'dart:async';

import 'package:flutter/foundation.dart';

import '../states/smart_data_state.dart';

/// Whether [data] counts as empty: null, or an empty iterable, map or string.
bool isEmptyData(Object? data) => switch (data) {
  null => true,
  final Iterable<Object?> value => value.isEmpty,
  final Map<Object?, Object?> value => value.isEmpty,
  final String value => value.isEmpty,
  _ => false,
};

/// Loads data from a future, a stream or a listenable, and holds its state.
///
/// Answers of outdated requests are ignored, a second submission is not
/// started while one runs, and nothing happens after [dispose].
class SmartDataController<T> extends ChangeNotifier
    implements ValueListenable<SmartDataState<T>> {
  /// Loads with [fetch], such as a REST call or a database query. Nothing is
  /// fetched before [load] is called.
  SmartDataController({
    required Future<T> Function() fetch,
    T? initialData,
    bool Function(T data)? isEmpty,
  }) : this._(fetch: fetch, initialData: initialData, isEmpty: isEmpty);

  /// Follows a stream, such as a Firestore snapshot stream, a Supabase stream
  /// or the stream of a bloc.
  ///
  /// [create] is called by [load], and again by [retry]. Return a new stream
  /// each time if the stream can only be listened to once.
  SmartDataController.stream(
    Stream<T> Function() create, {
    T? initialData,
    bool Function(T data)? isEmpty,
  }) : this._(stream: create, initialData: initialData, isEmpty: isEmpty);

  /// Follows a [listenable], such as a [ValueNotifier] or [ChangeNotifier].
  /// [select] reads the data from it.
  SmartDataController.listenable(
    Listenable listenable,
    T Function() select, {
    bool Function(T data)? isEmpty,
  }) : this._(listenable: listenable, select: select, isEmpty: isEmpty);

  SmartDataController._({
    this._fetch,
    this._stream,
    this._listenable,
    this._select,
    T? initialData,
    bool Function(T data)? isEmpty,
  }) : _isEmpty = isEmpty ?? isEmptyData,
       _state = initialData == null
           ? SmartDataInitial<T>()
           : SmartDataSuccess<T>(initialData);

  final Future<T> Function()? _fetch;
  final Stream<T> Function()? _stream;
  final Listenable? _listenable;
  final T Function()? _select;
  final bool Function(T data) _isEmpty;

  SmartDataState<T> _state;
  StreamSubscription<T>? _subscription;
  bool _listening = false;
  bool _disposed = false;
  bool _submitting = false;

  /// Increased by every request. An answer with an older number is outdated.
  int _generation = 0;

  @override
  SmartDataState<T> get value => _state;

  /// The data, if there is any.
  T? get data => _state.dataOrNull;

  void _set(SmartDataState<T> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  void _show(T data) => _set(
    _isEmpty(data) ? SmartDataEmpty<T>(data) : SmartDataSuccess<T>(data),
  );

  void _markBusy() {
    final data = _state.dataOrNull;
    _set(data == null ? SmartDataLoading<T>() : SmartDataRefreshing<T>(data));
  }

  /// Requests the data. Data that is already there stays visible meanwhile.
  Future<void> load() async {
    if (_disposed) return;
    final generation = ++_generation;
    if (_listenable != null) {
      if (!_listening) {
        _listening = true;
        _listenable.addListener(_readListenable);
      }
      _readListenable();
      return;
    }
    if (_stream != null) {
      _markBusy();
      await _subscription?.cancel();
      if (_disposed || generation != _generation) return;
      try {
        // Outdated events cannot arrive: the old subscription is cancelled.
        _subscription = _stream().listen(
          _show,
          onError: (Object error, StackTrace stackTrace) => _set(
            SmartDataFailure<T>(error, stackTrace: stackTrace, previous: data),
          ),
        );
      } catch (error, stackTrace) {
        _set(
          SmartDataFailure<T>(error, stackTrace: stackTrace, previous: data),
        );
      }
      return;
    }
    _markBusy();
    try {
      final result = await _fetch!();
      if (generation == _generation) _show(result);
    } catch (error, stackTrace) {
      if (generation != _generation) return;
      _set(SmartDataFailure<T>(error, stackTrace: stackTrace, previous: data));
    }
  }

  void _readListenable() {
    try {
      _show(_select!());
    } catch (error, stackTrace) {
      _set(SmartDataFailure<T>(error, stackTrace: stackTrace, previous: data));
    }
  }

  /// Requests the data again, such as after pull-to-refresh.
  Future<void> refresh() => load();

  /// Requests the data again after a failure.
  Future<void> retry() => load();

  /// Replaces the data, for example with an optimistic update. A request that
  /// is still running is ignored.
  void setData(T data) {
    _generation++;
    _show(data);
  }

  /// Sends a change and shows the data that [action] returns.
  ///
  /// Returns false when it failed, or when another submission is running.
  Future<bool> submit(Future<T> Function(T? current) action) async {
    if (_submitting || _disposed) return false;
    _submitting = true;
    final generation = ++_generation;
    final before = data;
    _set(SmartDataSubmitting<T>(before));
    try {
      final result = await action(before);
      if (generation == _generation) _set(SmartDataSubmitSuccess<T>(result));
      return true;
    } catch (error, stackTrace) {
      if (generation == _generation) {
        _set(
          SmartDataSubmitFailure<T>(
            error,
            stackTrace: stackTrace,
            data: before,
          ),
        );
      }
      return false;
    } finally {
      _submitting = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    unawaited(_subscription?.cancel());
    if (_listening) _listenable!.removeListener(_readListenable);
    super.dispose();
  }
}
