import 'package:flutter/foundation.dart';

import '../../core/constants/smart_defaults.dart';
import '../../core/utilities/smart_debouncer.dart';
import '../states/smart_data_state.dart';

/// Searches a list, locally or on a server, after the typing has paused.
class SmartSearchController<T> extends ChangeNotifier
    implements ValueListenable<SmartDataState<List<T>>> {
  /// Searches [_items] on the device.
  ///
  /// [_matches] decides whether an item fits a trimmed, lower-case query.
  SmartSearchController.local({
    required this._items,
    required bool Function(T item, String query) this._matches,
    Duration debounce = Duration.zero,
  }) : _remote = null,
       _debouncer = SmartDebouncer(debounce) {
    _searchLocally();
  }

  /// Searches with [search], such as a server request. It is called with an
  /// empty query for the first list.
  SmartSearchController.remote(
    Future<List<T>> Function(String query) search, {
    Duration debounce = SmartDefaults.searchDebounce,
  }) : _items = const [],
       _matches = null,
       _remote = search,
       _debouncer = SmartDebouncer(debounce) {
    _searchRemotely();
  }

  List<T> _items;
  final bool Function(T item, String query)? _matches;
  final Future<List<T>> Function(String query)? _remote;
  final SmartDebouncer _debouncer;
  SmartDataState<List<T>> _state = const SmartDataInitial();
  String _query = '';
  int _generation = 0;
  bool _disposed = false;

  @override
  SmartDataState<List<T>> get value => _state;

  /// The current query.
  String get query => _query;

  /// Changes the query. The search starts after the debounce time.
  set query(String value) {
    if (value == _query) return;
    _query = value;
    _generation++;
    _debouncer.run(_remote == null ? _searchLocally : _searchRemotely);
  }

  /// Replaces the items of a local search.
  void updateItems(List<T> items) {
    _items = items;
    if (_remote == null) _searchLocally();
  }

  /// Searches again at once, such as after an error.
  void retry() {
    _debouncer.cancel();
    _remote == null ? _searchLocally() : _searchRemotely();
  }

  void _set(SmartDataState<List<T>> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  void _show(List<T> items) => _set(
    items.isEmpty
        ? SmartDataEmpty<List<T>>(items)
        : SmartDataSuccess<List<T>>(items),
  );

  void _searchLocally() {
    final query = _query.trim().toLowerCase();
    _show(
      query.isEmpty
          ? _items
          : [
              for (final item in _items)
                if (_matches!(item, query)) item,
            ],
    );
  }

  Future<void> _searchRemotely() async {
    final generation = ++_generation;
    final previous = _state.dataOrNull;
    _set(
      previous == null || previous.isEmpty
          ? SmartDataLoading<List<T>>()
          : SmartDataRefreshing<List<T>>(previous),
    );
    try {
      final result = await _remote!(_query.trim());
      if (generation == _generation) _show(result);
    } catch (error, stackTrace) {
      if (generation != _generation) return;
      _set(SmartDataFailure<List<T>>(error, stackTrace: stackTrace));
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _debouncer.cancel();
    super.dispose();
  }
}
