import 'dart:async';

import 'package:flutter/material.dart';

import '../../localization/smart_dialog_localizations.dart';
import '../../widgets/smart_skeleton.dart';
import '../../widgets/smart_states.dart';
import '../controllers/smart_data_controller.dart';
import '../states/smart_data_state.dart';

/// Builds the content for [data].
typedef SmartContentBuilder<T> = Widget Function(BuildContext context, T data);

/// Builds the error state. [retry] is null when trying again is not possible.
typedef SmartErrorBuilder = Widget Function(
  BuildContext context,
  Object error,
  VoidCallback? retry,
);

/// One builder for each state of the data. States without a builder get a
/// sensible default.
@immutable
class SmartStateBuilders<T> {
  /// Creates a set of builders.
  const SmartStateBuilders({
    this.initial,
    this.loading,
    this.empty,
    this.error,
    this.refreshing,
    this.loadingMore,
    this.submitting,
    this.submitSuccess,
    this.submitFailure,
  });

  /// Nothing was requested. The loading state by default.
  final WidgetBuilder? initial;

  /// The first request is running. A skeleton by default.
  final WidgetBuilder? loading;

  /// There is nothing to show.
  final WidgetBuilder? empty;

  /// A request failed.
  final SmartErrorBuilder? error;

  /// Old data is shown while new data is fetched. By default the content with
  /// a thin progress bar.
  final SmartContentBuilder<T>? refreshing;

  /// More data is being added. The content by default.
  final SmartContentBuilder<T>? loadingMore;

  /// A change is being sent. By default like [refreshing].
  final Widget Function(BuildContext context, T? data)? submitting;

  /// A change was accepted. The content by default.
  final SmartContentBuilder<T>? submitSuccess;

  /// A change was not accepted. By default the content, or the error state
  /// when there is none.
  final Widget Function(BuildContext context, Object error, T? data)?
  submitFailure;
}

/// Shows a [SmartDataState] that comes from anywhere, such as a bloc, a
/// provider or a [SmartDataController].
class SmartStateView<T> extends StatelessWidget {
  /// Creates a view.
  const SmartStateView({
    super.key,
    required this.state,
    required this.builder,
    this.builders = const SmartStateBuilders(),
    this.onRetry,
  });

  /// The state to show.
  final SmartDataState<T> state;

  /// Builds the content.
  final SmartContentBuilder<T> builder;

  /// Builds the other states.
  final SmartStateBuilders<T> builders;

  /// Called by the retry button.
  final VoidCallback? onRetry;

  Widget _loading(BuildContext context) =>
      builders.loading?.call(context) ?? const SmartSkeleton();

  Widget _error(BuildContext context, Object error) =>
      builders.error?.call(context, error, onRetry) ??
      SmartErrorState(onRetry: onRetry);

  // The structure is the same whether busy or not, so the content keeps its
  // state, such as the scroll position, during a refresh.
  Widget _content(BuildContext context, T data, {bool busy = false}) => Stack(
    fit: StackFit.passthrough,
    children: [
      builder(context, data),
      if (busy)
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: LinearProgressIndicator(
            minHeight: 2,
            semanticsLabel: SmartDialogLocalizations.of(context).loading,
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => switch (state) {
    SmartDataInitial() => builders.initial?.call(context) ?? _loading(context),
    SmartDataLoading() => _loading(context),
    SmartDataSuccess(:final data) => _content(context, data),
    SmartDataEmpty() =>
      builders.empty?.call(context) ?? const SmartEmptyState(),
    SmartDataFailure(:final error) => _error(context, error),
    SmartDataRefreshing(:final data) =>
      builders.refreshing?.call(context, data) ??
          _content(context, data, busy: true),
    SmartDataLoadingMore(:final data) =>
      builders.loadingMore?.call(context, data) ?? _content(context, data),
    SmartDataSubmitting(:final data) =>
      builders.submitting?.call(context, data) ??
          (data == null
              ? _loading(context)
              : _content(context, data, busy: true)),
    SmartDataSubmitSuccess(:final data) =>
      builders.submitSuccess?.call(context, data) ?? _content(context, data),
    SmartDataSubmitFailure(:final error, :final data) =>
      builders.submitFailure?.call(context, error, data) ??
          (data == null ? _error(context, error) : _content(context, data)),
  };
}

/// Shows the state of a [SmartDataController] owned by the app.
class SmartDataBuilder<T> extends StatelessWidget {
  /// Creates a builder.
  const SmartDataBuilder({
    super.key,
    required this.controller,
    required this.builder,
    this.builders = const SmartStateBuilders(),
  });

  /// Holds the data.
  final SmartDataController<T> controller;

  /// Builds the content.
  final SmartContentBuilder<T> builder;

  /// Builds the other states.
  final SmartStateBuilders<T> builders;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => SmartStateView<T>(
      state: controller.value,
      builder: builder,
      builders: builders,
      onRetry: controller.retry,
    ),
  );
}

/// Loads data and shows it, without a controller to manage.
///
/// The data is requested once, when the widget appears, and not again when it
/// rebuilds. Give the widget another key to start over.
class SmartAsyncView<T> extends StatefulWidget {
  /// Loads with [fetch].
  const SmartAsyncView.future({
    super.key,
    required Future<T> Function() this.fetch,
    required this.builder,
    this.builders = const SmartStateBuilders(),
    this.initialData,
  }) : stream = null,
       resubscribe = null,
       listenable = null,
       select = null;

  /// Follows [stream].
  ///
  /// The retry button is only shown when [resubscribe] creates a new stream,
  /// because an ordinary stream can be listened to only once.
  const SmartAsyncView.stream({
    super.key,
    required Stream<T> this.stream,
    this.resubscribe,
    required this.builder,
    this.builders = const SmartStateBuilders(),
    this.initialData,
  }) : fetch = null,
       listenable = null,
       select = null;

  /// Follows [listenable] and reads the data with [select].
  const SmartAsyncView.listenable({
    super.key,
    required Listenable this.listenable,
    required T Function() this.select,
    required this.builder,
    this.builders = const SmartStateBuilders(),
  }) : fetch = null,
       stream = null,
       resubscribe = null,
       initialData = null;

  /// Loads the data.
  final Future<T> Function()? fetch;

  /// Delivers the data.
  final Stream<T>? stream;

  /// Creates a new stream after an error.
  final Stream<T> Function()? resubscribe;

  /// Tells when the data changed.
  final Listenable? listenable;

  /// Reads the data from [listenable].
  final T Function()? select;

  /// Data to show until the first answer.
  final T? initialData;

  /// Builds the content.
  final SmartContentBuilder<T> builder;

  /// Builds the other states.
  final SmartStateBuilders<T> builders;

  @override
  State<SmartAsyncView<T>> createState() => _SmartAsyncViewState<T>();
}

class _SmartAsyncViewState<T> extends State<SmartAsyncView<T>> {
  late SmartDataController<T> _controller;
  bool _subscribed = false;

  @override
  void initState() {
    super.initState();
    _create();
  }

  @override
  void didUpdateWidget(SmartAsyncView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A new fetch callback is usually just a new closure, so only a new
    // stream or listenable starts over.
    if (oldWidget.stream != widget.stream ||
        oldWidget.listenable != widget.listenable) {
      _controller.dispose();
      _create();
    }
  }

  void _create() {
    _subscribed = false;
    final fetch = widget.fetch;
    final listenable = widget.listenable;
    if (fetch != null) {
      _controller = SmartDataController<T>(
        fetch: fetch,
        initialData: widget.initialData,
      );
    } else if (listenable != null) {
      _controller = SmartDataController<T>.listenable(
        listenable,
        widget.select!,
      );
    } else {
      _controller = SmartDataController<T>.stream(() {
        final again = _subscribed ? widget.resubscribe : null;
        _subscribed = true;
        return again?.call() ?? widget.stream!;
      }, initialData: widget.initialData);
    }
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canRetry = widget.stream == null || widget.resubscribe != null;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => SmartStateView<T>(
        state: _controller.value,
        builder: widget.builder,
        builders: widget.builders,
        onRetry: canRetry ? _controller.retry : null,
      ),
    );
  }
}
