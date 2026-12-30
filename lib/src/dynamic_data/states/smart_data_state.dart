import 'package:flutter/foundation.dart';

/// Where data is in its life: loading, shown, refreshing, failed and so on.
///
/// The class is sealed, so a `switch` over it is checked for completeness:
///
/// ```dart
/// switch (state) {
///   SmartDataSuccess(:final data) => Text(data.name),
///   SmartDataFailure(:final error) => Text('$error'),
///   _ => const CircularProgressIndicator(),
/// }
/// ```
@immutable
sealed class SmartDataState<T> {
  const SmartDataState();

  /// The data, if there is any. States that follow a success, such as
  /// refreshing, keep it.
  T? get dataOrNull => null;

  /// Whether something is running.
  bool get isBusy => false;
}

/// Nothing was requested yet.
final class SmartDataInitial<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataInitial();
}

/// The first request is running.
final class SmartDataLoading<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataLoading();

  @override
  bool get isBusy => true;
}

/// There is data.
final class SmartDataSuccess<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataSuccess(this.data);

  /// The data.
  final T data;

  @override
  T get dataOrNull => data;
}

/// The request succeeded without anything to show.
final class SmartDataEmpty<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataEmpty([this.data]);

  /// The empty data, such as an empty list.
  final T? data;

  @override
  T? get dataOrNull => data;
}

/// The request failed.
final class SmartDataFailure<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataFailure(this.error, {this.stackTrace, this.previous});

  /// What went wrong.
  final Object error;

  /// Where it went wrong.
  final StackTrace? stackTrace;

  /// The data from before the failure.
  final T? previous;

  @override
  T? get dataOrNull => previous;
}

/// New data is being fetched while the old data is shown.
final class SmartDataRefreshing<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataRefreshing(this.data);

  /// The old data.
  final T data;

  @override
  T get dataOrNull => data;

  @override
  bool get isBusy => true;
}

/// More data is being added to the end.
final class SmartDataLoadingMore<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataLoadingMore(this.data);

  /// The data so far.
  final T data;

  @override
  T get dataOrNull => data;

  @override
  bool get isBusy => true;
}

/// A change is being sent.
final class SmartDataSubmitting<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataSubmitting([this.data]);

  /// The data being changed.
  final T? data;

  @override
  T? get dataOrNull => data;

  @override
  bool get isBusy => true;
}

/// A change was accepted.
final class SmartDataSubmitSuccess<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataSubmitSuccess(this.data);

  /// The data after the change.
  final T data;

  @override
  T get dataOrNull => data;
}

/// A change was not accepted.
final class SmartDataSubmitFailure<T> extends SmartDataState<T> {
  /// Creates the state.
  const SmartDataSubmitFailure(this.error, {this.stackTrace, this.data});

  /// What went wrong.
  final Object error;

  /// Where it went wrong.
  final StackTrace? stackTrace;

  /// The unchanged data.
  final T? data;

  @override
  T? get dataOrNull => data;
}
