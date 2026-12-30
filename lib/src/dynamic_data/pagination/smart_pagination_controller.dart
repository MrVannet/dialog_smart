import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/constants/smart_defaults.dart';
import '../../core/utilities/smart_debouncer.dart';
import '../states/smart_data_state.dart';

/// What to fetch for one page.
@immutable
class SmartPageRequest {
  /// Creates a request.
  const SmartPageRequest({this.key, this.query = '', this.filter});

  /// The `nextKey` of the page before, or null for the first page.
  final Object? key;

  /// The search text.
  final String query;

  /// The filter given to [SmartPaginationController.filter].
  final Object? filter;
}

/// One page of a list.
@immutable
class SmartPage<T> {
  /// Creates a page. A null [nextKey] means that this is the last one.
  const SmartPage(this.items, {this.nextKey});

  /// The items of this page.
  final List<T> items;

  /// Identifies the next page: a page number, an offset or a cursor.
  final Object? nextKey;
}

/// Loads a list page by page, with search, filter and refresh.
class SmartPaginationController<T> extends ChangeNotifier
    implements ValueListenable<SmartDataState<List<T>>> {
  /// Creates a controller. Nothing is fetched before [refresh] is called;
  /// `SmartPagedListView` does that by itself.
  SmartPaginationController({
    required this._fetchPage,
    Duration searchDebounce = SmartDefaults.searchDebounce,
  }) : _debouncer = SmartDebouncer(searchDebounce);

  final Future<SmartPage<T>> Function(SmartPageRequest request) _fetchPage;
  final SmartDebouncer _debouncer;
  SmartDataState<List<T>> _state = const SmartDataInitial();
  Object? _nextKey;
  Object? _loadMoreError;
  Object? _filter;
  String _query = '';
  int _generation = 0;
  bool _hasMore = true;
  bool _loadingMore = false;
  bool _disposed = false;

  @override
  SmartDataState<List<T>> get value => _state;

  /// All items so far.
  List<T> get items => _state.dataOrNull ?? const [];

  /// Whether there is another page.
  bool get hasMore => _hasMore;

  /// Why the last page could not be loaded, if it failed. The items so far
  /// stay visible.
  Object? get loadMoreError => _loadMoreError;

  /// The search text.
  String get query => _query;

  void _set(SmartDataState<List<T>> state) {
    if (_disposed) return;
    _state = state;
    notifyListeners();
  }

  SmartPageRequest _request(Object? key) =>
      SmartPageRequest(key: key, query: _query, filter: _filter);

  /// Loads the first page again. The old items stay visible meanwhile.
  Future<void> refresh() async {
    if (_disposed) return;
    _debouncer.cancel();
    final generation = ++_generation;
    final before = items;
    _loadingMore = false;
    _loadMoreError = null;
    _set(
      before.isEmpty
          ? SmartDataLoading<List<T>>()
          : SmartDataRefreshing<List<T>>(before),
    );
    try {
      final page = await _fetchPage(_request(null));
      if (generation != _generation) return;
      _nextKey = page.nextKey;
      _hasMore = page.nextKey != null;
      _set(
        page.items.isEmpty
            ? SmartDataEmpty<List<T>>(page.items)
            : SmartDataSuccess<List<T>>(List.unmodifiable(page.items)),
      );
    } catch (error, stackTrace) {
      if (generation != _generation) return;
      _set(
        SmartDataFailure<List<T>>(
          error,
          stackTrace: stackTrace,
          previous: before.isEmpty ? null : before,
        ),
      );
    }
  }

  /// Loads the next page. Does nothing while a page is loading or after the
  /// last one.
  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore || _disposed || _state.isBusy) return;
    final before = items;
    if (before.isEmpty) return;
    final generation = _generation;
    _loadingMore = true;
    _loadMoreError = null;
    _set(SmartDataLoadingMore<List<T>>(before));
    try {
      final page = await _fetchPage(_request(_nextKey));
      if (generation != _generation) return;
      _nextKey = page.nextKey;
      _hasMore = page.nextKey != null;
      _loadingMore = false;
      _set(
        SmartDataSuccess<List<T>>(
          List.unmodifiable([...before, ...page.items]),
        ),
      );
    } catch (error) {
      if (generation != _generation) return;
      _loadingMore = false;
      _loadMoreError = error;
      _set(SmartDataSuccess<List<T>>(before));
    }
  }

  /// Searches after the typing has paused.
  void search(String query) {
    if (query == _query) return;
    _query = query;
    _debouncer.run(() => unawaited(refresh()));
  }

  /// Applies a filter, which is passed on in [SmartPageRequest.filter].
  Future<void> filter(Object? filter) {
    _filter = filter;
    return refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _debouncer.cancel();
    super.dispose();
  }
}
