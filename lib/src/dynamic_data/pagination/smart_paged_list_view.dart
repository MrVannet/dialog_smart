import 'dart:async';

import 'package:flutter/material.dart';

import '../../accessibility/smart_accessibility.dart';
import '../../core/enums/smart_enums.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_button.dart';
import '../builders/smart_data_builder.dart';
import '../states/smart_data_state.dart';
import 'smart_pagination_controller.dart';

/// A lazily built list that loads the next page while scrolling, with
/// pull-to-refresh.
class SmartPagedListView<T> extends StatefulWidget {
  /// Creates a list.
  const SmartPagedListView({
    super.key,
    required this.controller,
    required this.itemBuilder,
    this.separatorBuilder,
    this.builders = const SmartStateBuilders(),
    this.padding,
    this.prefetchDistance = 3,
    this.enableRefresh = true,
    this.shrinkWrap = false,
    this.scrollController,
  });

  /// Loads the pages. The app creates and disposes it.
  final SmartPaginationController<T> controller;

  /// Builds an item.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Builds what is between two items.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Builds the loading, empty and error states.
  final SmartStateBuilders<List<T>> builders;

  /// Padding around the items.
  final EdgeInsetsGeometry? padding;

  /// How many items before the end the next page is requested.
  final int prefetchDistance;

  /// Whether pulling down reloads the list.
  final bool enableRefresh;

  /// Whether the list is only as tall as its items.
  final bool shrinkWrap;

  /// Scroll controller. The primary one by default.
  final ScrollController? scrollController;

  @override
  State<SmartPagedListView<T>> createState() => _SmartPagedListViewState<T>();
}

class _SmartPagedListViewState<T> extends State<SmartPagedListView<T>> {
  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  @override
  void didUpdateWidget(SmartPagedListView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) _loadFirst();
  }

  void _loadFirst() {
    if (widget.controller.value is SmartDataInitial<List<T>>) {
      unawaited(widget.controller.refresh());
    }
  }

  void _requestMore() {
    final controller = widget.controller;
    if (!controller.hasMore || controller.loadMoreError != null) return;
    // Called while building, when listeners must not be notified.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(controller.loadMore());
    });
  }

  Widget _buildList(BuildContext context, List<T> items) {
    final controller = widget.controller;
    final showsFooter = controller.hasMore;
    final list = ListView.separated(
      controller: widget.scrollController,
      padding: widget.padding,
      shrinkWrap: widget.shrinkWrap,
      physics: widget.enableRefresh
          ? const AlwaysScrollableScrollPhysics()
          : null,
      itemCount: items.length + (showsFooter ? 1 : 0),
      separatorBuilder: (context, index) =>
          index >= items.length - 1 || widget.separatorBuilder == null
          ? const SizedBox.shrink()
          : widget.separatorBuilder!(context, index),
      itemBuilder: (context, index) {
        if (index >= items.length - widget.prefetchDistance) _requestMore();
        return index < items.length
            ? widget.itemBuilder(context, items[index], index)
            : _Footer(controller: controller);
      },
    );
    return widget.enableRefresh
        ? RefreshIndicator(onRefresh: controller.refresh, child: list)
        : list;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) => SmartStateView<List<T>>(
      state: widget.controller.value,
      builder: _buildList,
      builders: widget.builders,
      onRetry: widget.controller.refresh,
    ),
  );
}

class _Footer extends StatelessWidget {
  const _Footer({required this.controller});

  final SmartPaginationController<Object?> controller;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.all(theme.spacing.lg),
      child: Center(
        child: controller.loadMoreError == null
            ? SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  semanticsLabel: texts.loading,
                ),
              )
            : Column(
                children: [
                  SmartLiveRegion(
                    child: Text(texts.loadMoreFailed, style: theme.caption),
                  ),
                  SmartActionButton(
                    label: texts.retry,
                    kind: SmartActionKind.text,
                    onPressed: controller.loadMore,
                  ),
                ],
              ),
      ),
    );
  }
}
