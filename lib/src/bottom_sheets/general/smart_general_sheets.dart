import 'package:flutter/material.dart';

import '../../core/enums/smart_enums.dart';
import '../../core/presentation/smart_popup.dart';
import '../../dynamic_data/builders/smart_data_builder.dart';
import '../../styles/smart_popup_style.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import '../dynamic/smart_data_sheet.dart';
import '../selection/smart_selection_sheets.dart';
import 'smart_sheet_frame.dart';
import 'smart_sheet_options.dart';
import 'smart_sheet_widget.dart';

/// A bottom sheet with your own content, and the entry point for showing
/// sheets.
///
/// The static methods open a sheet with your content. [showData], [async],
/// [stream] and [listenable] build it from data; [select] and [multiSelect]
/// let people choose from a list.
class SmartBottomSheet<T extends Object?> extends SmartSheetWidget<T> {
  /// Creates a sheet.
  const SmartBottomSheet({
    super.key,
    this.title,
    this.subtitle,
    this.header,
    this.footer,
    this.actions = const [],
    this.scrollable = false,
    this.showClose = false,
    this.padding,
    this.semanticLabel,
    required this.builder,
  });

  /// Title.
  final String? title;

  /// Text below the title.
  final String? subtitle;

  /// Stays above the scrolling content.
  final Widget? header;

  /// Stays below the scrolling content.
  final Widget? footer;

  /// Buttons at the bottom, with the main one last.
  final List<SmartPopupAction<T>> actions;

  /// Whether the sheet makes the content scroll. Turn it on for content that
  /// is not a scroll view but may be taller than the screen.
  final bool scrollable;

  /// Whether a close button is shown.
  final bool showClose;

  /// Padding around the content.
  final EdgeInsets? padding;

  /// Name for screen readers, if there is no title.
  final String? semanticLabel;

  /// Builds the content.
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => _build(context);

  Widget _build(BuildContext context, {SmartPopupStyle? style}) =>
      SmartSheetFrame<T>(
        title: title,
        subtitle: subtitle,
        header: header,
        footer: footer,
        actions: actions,
        scrollable: scrollable,
        showClose: showClose,
        padding: padding,
        semanticLabel: semanticLabel,
        style: style,
        child: Builder(builder: builder),
      );

  /// Shows a sheet with your own content.
  ///
  /// The named parameters are shortcuts; [options] has everything else.
  static Future<T?> show<T extends Object?>(
    BuildContext context, {
    required WidgetBuilder builder,
    String? title,
    Widget? header,
    Widget? footer,
    List<SmartPopupAction<T>> actions = const [],
    bool scrollable = false,
    EdgeInsets? padding,
    SmartPopupStyle? style,
    bool? isFloating,
    bool? isDraggable,
    bool? isDismissible,
    bool? showHandle,
    SmartSnapPoints? snapPoints,
    SmartSheetLayout? layout,
    SmartSheetOptions? options,
  }) =>
      SmartBottomSheet<T>(
        title: title,
        header: header,
        footer: footer,
        actions: actions,
        scrollable: scrollable,
        padding: padding,
        builder: builder,
      ).open(
        context,
        SmartSheetOptions(
          style: style,
          isFloating: isFloating,
          isDraggable: isDraggable,
          isDismissible: isDismissible,
          showHandle: showHandle,
          snapPoints: snapPoints,
          layout: layout,
        ).merge(options),
      );

  /// Shows a sheet for an object you already have.
  static Future<Object?> showData<D>(
    BuildContext context, {
    required D data,
    required SmartContentBuilder<D> builder,
    String? title,
    SmartPopupStyle? style,
    SmartSheetOptions? options,
  }) => show<Object?>(
    context,
    title: title,
    style: style,
    options: options,
    builder: (context) => builder(context, data),
  );

  /// Shows a sheet at once and fills it when [fetch] completes.
  ///
  /// Use a [SmartDataSheet] if the sheet has a typed result.
  static Future<Object?> async<D>(
    BuildContext context, {
    required Future<D> Function() fetch,
    required SmartContentBuilder<D> builder,
    WidgetBuilder? loadingBuilder,
    WidgetBuilder? emptyBuilder,
    SmartErrorBuilder? errorBuilder,
    String? title,
    SmartPopupStyle? style,
    bool? isFloating,
    bool? isDraggable,
    SmartSnapPoints? snapPoints,
    SmartSheetOptions? options,
  }) =>
      SmartDataSheet<D, Object?>.future(
        title: title,
        fetch: fetch,
        builder: builder,
        builders: SmartStateBuilders(
          loading: loadingBuilder,
          empty: emptyBuilder,
          error: errorBuilder,
        ),
      ).open(
        context,
        SmartSheetOptions(
          style: style,
          isFloating: isFloating,
          isDraggable: isDraggable,
          snapPoints: snapPoints,
        ).merge(options),
      );

  /// Shows a sheet that follows [stream].
  ///
  /// Give [resubscribe] to offer a retry button after an error. The
  /// subscription ends when the sheet closes.
  static Future<Object?> stream<D>(
    BuildContext context, {
    required Stream<D> stream,
    required SmartContentBuilder<D> builder,
    Stream<D> Function()? resubscribe,
    D? initialData,
    WidgetBuilder? loadingBuilder,
    WidgetBuilder? emptyBuilder,
    SmartErrorBuilder? errorBuilder,
    String? title,
    SmartPopupStyle? style,
    SmartSheetOptions? options,
  }) => SmartDataSheet<D, Object?>.stream(
    title: title,
    stream: stream,
    resubscribe: resubscribe,
    initialData: initialData,
    builder: builder,
    builders: SmartStateBuilders(
      loading: loadingBuilder,
      empty: emptyBuilder,
      error: errorBuilder,
    ),
  ).open(context, SmartSheetOptions(style: style).merge(options));

  /// Shows a sheet that rebuilds when [listenable] changes.
  static Future<Object?> listenable<L extends Listenable>(
    BuildContext context, {
    required L listenable,
    required SmartContentBuilder<L> builder,
    String? title,
    SmartPopupStyle? style,
    SmartSheetOptions? options,
  }) => show<Object?>(
    context,
    title: title,
    style: style,
    options: options,
    builder: (context) => ListenableBuilder(
      listenable: listenable,
      builder: (context, _) => builder(context, listenable),
    ),
  );

  /// Lets people choose one of [items]. The result is the item, or null when
  /// dismissed.
  ///
  /// With [searchable] the items are filtered on the device. Give [onSearch]
  /// instead to search on a server.
  static Future<T?> select<T extends Object>(
    BuildContext context, {
    List<T> items = const [],
    Future<List<T>> Function(String query)? onSearch,
    required String Function(T item) itemLabel,
    String Function(T item)? itemSubtitle,
    Widget Function(BuildContext context, T item)? itemLeading,
    bool Function(T item)? itemEnabled,
    T? selected,
    bool searchable = false,
    String? title,
    SmartPopupStyle? style,
    SmartSheetOptions? options,
  }) => SmartSelectionSheet<T>(
    title: title,
    items: items,
    onSearch: onSearch,
    itemLabel: itemLabel,
    itemSubtitle: itemSubtitle,
    itemLeading: itemLeading,
    itemEnabled: itemEnabled,
    selected: selected,
    searchable: searchable,
  ).open(context, SmartSheetOptions(style: style).merge(options));

  /// Lets people choose any number of [items]. The result is the list of
  /// chosen items, or null when dismissed.
  static Future<List<T>?> multiSelect<T extends Object>(
    BuildContext context, {
    List<T> items = const [],
    Future<List<T>> Function(String query)? onSearch,
    required String Function(T item) itemLabel,
    String Function(T item)? itemSubtitle,
    Widget Function(BuildContext context, T item)? itemLeading,
    bool Function(T item)? itemEnabled,
    List<T> selected = const [],
    int minSelected = 0,
    int? maxSelected,
    bool searchable = false,
    String? title,
    SmartPopupStyle? style,
    SmartSheetOptions? options,
  }) => SmartMultiSelectionSheet<T>(
    title: title,
    items: items,
    onSearch: onSearch,
    itemLabel: itemLabel,
    itemSubtitle: itemSubtitle,
    itemLeading: itemLeading,
    itemEnabled: itemEnabled,
    selected: selected,
    minSelected: minSelected,
    maxSelected: maxSelected,
    searchable: searchable,
  ).open(context, SmartSheetOptions(style: style).merge(options));
}

/// A sheet that keeps a distance to the edges of the screen.
class SmartFloatingSheet<T extends Object?> extends SmartBottomSheet<T> {
  /// Creates a sheet.
  const SmartFloatingSheet({
    super.key,
    super.title,
    super.subtitle,
    super.header,
    super.footer,
    super.actions,
    super.scrollable,
    super.showClose,
    super.padding,
    super.semanticLabel,
    required super.builder,
  });

  @override
  SmartSheetOptions get defaultOptions =>
      const SmartSheetOptions(isFloating: true);
}

/// A sheet that is always drawn as glass.
class SmartGlassSheet<T extends Object?> extends SmartBottomSheet<T> {
  /// Creates a sheet.
  const SmartGlassSheet({
    super.key,
    super.title,
    super.subtitle,
    super.header,
    super.footer,
    super.actions,
    super.scrollable,
    super.showClose,
    super.padding,
    super.semanticLabel,
    required super.builder,
  });

  @override
  Widget build(BuildContext context) =>
      _build(context, style: SmartPopupStyle.liquidGlass);
}

/// A sheet with collapsed, medium and expanded snap points.
class SmartDraggableSheet<T extends Object?> extends SmartBottomSheet<T> {
  /// Creates a sheet.
  const SmartDraggableSheet({
    super.key,
    super.title,
    super.subtitle,
    super.header,
    super.footer,
    super.actions,
    super.scrollable,
    super.showClose,
    super.padding,
    super.semanticLabel,
    required super.builder,
  });

  @override
  SmartSheetOptions get defaultOptions =>
      const SmartSheetOptions(snapPoints: SmartSnapPoints.standard);
}

/// A sheet that opens at half height and expands when dragged up.
class SmartExpandableSheet<T extends Object?> extends SmartBottomSheet<T> {
  /// Creates a sheet.
  const SmartExpandableSheet({
    super.key,
    super.title,
    super.subtitle,
    super.header,
    super.footer,
    super.actions,
    super.scrollable,
    super.showClose,
    super.padding,
    super.semanticLabel,
    required super.builder,
  });

  @override
  SmartSheetOptions get defaultOptions =>
      const SmartSheetOptions(snapPoints: SmartSnapPoints.expandable);
}

/// A sheet that covers the screen below the status bar.
class SmartFullscreenSheet<T extends Object?> extends SmartBottomSheet<T> {
  /// Creates a sheet.
  const SmartFullscreenSheet({
    super.key,
    super.title,
    super.subtitle,
    super.header,
    super.footer,
    super.actions,
    super.scrollable,
    super.showClose = true,
    super.padding,
    super.semanticLabel,
    required super.builder,
  });

  @override
  SmartSheetOptions get defaultOptions => const SmartSheetOptions(
    snapPoints: SmartSnapPoints([1]),
    maxWidth: double.infinity,
  );
}

/// A bottom sheet on phones, a centred panel on tablets and a side panel in
/// desktop-sized windows. It adapts while the window is resized.
class SmartAdaptiveSheet<T extends Object?> extends SmartBottomSheet<T> {
  /// Creates a sheet.
  const SmartAdaptiveSheet({
    super.key,
    super.title,
    super.subtitle,
    super.header,
    super.footer,
    super.actions,
    super.scrollable,
    super.showClose,
    super.padding,
    super.semanticLabel,
    required super.builder,
  });

  @override
  SmartSheetOptions get defaultOptions =>
      const SmartSheetOptions(layout: SmartSheetLayout.adaptive);
}

/// One entry of a [SmartActionSheet].
@immutable
class SmartSheetAction<T extends Object?> {
  /// Creates an entry.
  const SmartSheetAction({
    required this.label,
    required this.value,
    this.subtitle,
    this.icon,
    this.isDestructive = false,
    this.isEnabled = true,
  });

  /// Text.
  final String label;

  /// Result of the sheet.
  final T value;

  /// Text below [label].
  final String? subtitle;

  /// Icon before the text.
  final IconData? icon;

  /// Whether the action destroys something. Colours the entry.
  final bool isDestructive;

  /// Whether the entry can be chosen.
  final bool isEnabled;
}

/// A menu of actions.
class SmartActionSheet<T extends Object?> extends SmartSheetWidget<T> {
  /// Creates a menu.
  const SmartActionSheet({
    super.key,
    this.title,
    this.message,
    required this.actions,
  });

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// The entries.
  final List<SmartSheetAction<T>> actions;

  @override
  Widget build(BuildContext context) => SmartSheetFrame<T>(
    title: title,
    subtitle: message,
    scrollable: true,
    padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
    child: Builder(
      builder: (context) {
        final theme = SmartPopupTheme.of(context);
        return Column(
          children: [
            for (final action in actions)
              ListTile(
                enabled: action.isEnabled,
                minTileHeight: 52,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(theme.radius.md),
                ),
                leading: action.icon == null ? null : Icon(action.icon),
                iconColor: action.isDestructive
                    ? theme.colors.error
                    : theme.colors.onSurface,
                textColor: action.isDestructive
                    ? theme.colors.error
                    : theme.colors.onSurface,
                title: Text(action.label),
                titleTextStyle: theme.usesIosControls
                    ? theme.label.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w400,
                      )
                    : theme.label,
                subtitle: action.subtitle == null
                    ? null
                    : Text(action.subtitle!, style: theme.caption),
                onTap: () => SmartPopup.close<T>(context, action.value),
              ),
          ],
        );
      },
    ),
  );
}
