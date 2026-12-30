import 'package:flutter/material.dart';

import '../../core/enums/smart_enums.dart';
import '../../core/presentation/smart_popup.dart';
import '../../core/utilities/smart_value_builder.dart';
import '../../dynamic_data/builders/smart_data_builder.dart';
import '../../dynamic_data/controllers/smart_search_controller.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import '../../widgets/smart_action_button.dart';
import '../../widgets/smart_selectable_tile.dart';
import '../../widgets/smart_skeleton.dart';
import '../../widgets/smart_states.dart';
import '../../widgets/smart_text_field.dart';
import '../general/smart_sheet_frame.dart';
import '../general/smart_sheet_options.dart';
import '../general/smart_sheet_widget.dart';

/// What the selection sheets have in common.
abstract class SmartSelectionSheetBase<T extends Object, R extends Object?>
    extends SmartSheetWidget<R> {
  /// Creates a sheet.
  const SmartSelectionSheetBase({
    super.key,
    this.title,
    this.items = const [],
    this.onSearch,
    required this.itemLabel,
    this.itemSubtitle,
    this.itemLeading,
    this.itemEnabled,
    this.searchable = false,
    this.searchHint,
  });

  /// Title.
  final String? title;

  /// The choices, when they are known.
  final List<T> items;

  /// Finds the choices on a server. Outdated answers are ignored.
  final Future<List<T>> Function(String query)? onSearch;

  /// Text of an item. Also used by the local search.
  final String Function(T item) itemLabel;

  /// Text below [itemLabel].
  final String Function(T item)? itemSubtitle;

  /// Shown before the text, such as a picture.
  final Widget Function(BuildContext context, T item)? itemLeading;

  /// Whether an item can be chosen.
  final bool Function(T item)? itemEnabled;

  /// Whether a search field is shown.
  final bool searchable;

  /// Hint of the search field.
  final String? searchHint;

  Widget _buildList({
    required bool Function(T item) isSelected,
    required ValueChanged<T> onTap,
    required bool isMultiple,
    required Widget Function(Widget? header, Widget list) frame,
  }) => _SearchableList<T>(
    sheet: this,
    isSelected: isSelected,
    onTap: onTap,
    isMultiple: isMultiple,
    frame: frame,
  );
}

class _SearchableList<T extends Object> extends StatefulWidget {
  const _SearchableList({
    required this.sheet,
    required this.isSelected,
    required this.onTap,
    required this.isMultiple,
    required this.frame,
  });

  final SmartSelectionSheetBase<T, Object?> sheet;
  final bool Function(T item) isSelected;
  final ValueChanged<T> onTap;
  final bool isMultiple;
  final Widget Function(Widget? header, Widget list) frame;

  @override
  State<_SearchableList<T>> createState() => _SearchableListState<T>();
}

class _SearchableListState<T extends Object> extends State<_SearchableList<T>> {
  late final SmartSearchController<T> _search;

  @override
  void initState() {
    super.initState();
    final sheet = widget.sheet;
    final remote = sheet.onSearch;
    _search = remote != null
        ? SmartSearchController<T>.remote(remote)
        : SmartSearchController<T>.local(
            items: sheet.items,
            matches: (item, query) =>
                sheet.itemLabel(item).toLowerCase().contains(query) ||
                (sheet.itemSubtitle?.call(item).toLowerCase().contains(query) ??
                    false),
          );
  }

  @override
  void didUpdateWidget(_SearchableList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sheet.items != widget.sheet.items) {
      _search.updateItems(widget.sheet.items);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;
    final searchable = sheet.searchable || sheet.onSearch != null;
    return widget.frame(
      searchable
          ? SmartSearchField(
              hint: sheet.searchHint,
              onChanged: (value) => _search.query = value,
            )
          : null,
      ListenableBuilder(
        listenable: _search,
        builder: (context, _) => SmartStateView<List<T>>(
          state: _search.value,
          onRetry: _search.retry,
          builders: SmartStateBuilders(
            loading: (_) => const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: SmartSkeleton.list(),
            ),
            empty: (context) => SmartEmptyState(
              icon: Icons.search_off_rounded,
              title: SmartDialogLocalizations.of(context).noResults,
            ),
          ),
          builder: (context, items) => ListView.builder(
            // Only as tall as needed, but still built lazily.
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final subtitle = sheet.itemSubtitle?.call(item);
              return SmartSelectableTile(
                title: sheet.itemLabel(item),
                subtitle: subtitle == null ? null : Text(subtitle),
                leading: sheet.itemLeading?.call(context, item),
                isSelected: widget.isSelected(item),
                isMultiple: widget.isMultiple,
                onTap: sheet.itemEnabled?.call(item) ?? true
                    ? () => widget.onTap(item)
                    : null,
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A search field with a clear button.
class SmartSearchField extends StatefulWidget {
  /// Creates a field.
  const SmartSearchField({
    super.key,
    required this.onChanged,
    this.hint,
    this.autofocus = false,
  });

  /// Called for every change.
  final ValueChanged<String> onChanged;

  /// Hint. A general text by default.
  final String? hint;

  /// Whether the field takes the focus when it appears.
  final bool autofocus;

  @override
  State<SmartSearchField> createState() => _SmartSearchFieldState();
}

class _SmartSearchFieldState extends State<SmartSearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => SmartTextField(
        controller: _controller,
        autofocus: widget.autofocus,
        hint: widget.hint ?? texts.search,
        prefix: const Icon(Icons.search_rounded),
        textInputAction: TextInputAction.search,
        suffix: _controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: texts.clearSearch,
                onPressed: () {
                  _controller.clear();
                  widget.onChanged('');
                },
              ),
        onChanged: widget.onChanged,
      ),
    );
  }
}

const EdgeInsets _listPadding = EdgeInsets.symmetric(horizontal: 10);

/// Lets people choose one item. A tap closes the sheet with it.
class SmartSelectionSheet<T extends Object>
    extends SmartSelectionSheetBase<T, T> {
  /// Creates a sheet.
  const SmartSelectionSheet({
    super.key,
    super.title,
    super.items,
    super.onSearch,
    required super.itemLabel,
    super.itemSubtitle,
    super.itemLeading,
    super.itemEnabled,
    super.searchable,
    super.searchHint,
    this.selected,
  });

  /// The current choice.
  final T? selected;

  @override
  Widget build(BuildContext context) => _buildList(
    isMultiple: false,
    isSelected: (item) => item == selected,
    onTap: (item) => SmartPopup.close<T>(context, item),
    frame: (header, list) => SmartSheetFrame<T>(
      title: title,
      header: header,
      padding: _listPadding,
      child: list,
    ),
  );
}

/// Lets people choose several items, and returns them when done.
class SmartMultiSelectionSheet<T extends Object>
    extends SmartSelectionSheetBase<T, List<T>> {
  /// Creates a sheet.
  const SmartMultiSelectionSheet({
    super.key,
    super.title,
    super.items,
    super.onSearch,
    required super.itemLabel,
    super.itemSubtitle,
    super.itemLeading,
    super.itemEnabled,
    super.searchable,
    super.searchHint,
    this.selected = const [],
    this.minSelected = 0,
    this.maxSelected,
    this.confirmText,
  });

  /// The current choices.
  final List<T> selected;

  /// Fewest choices to go on.
  final int minSelected;

  /// Most choices allowed.
  final int? maxSelected;

  /// Text of the done button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartValueBuilder<List<T>>(
      initial: selected,
      builder: (context, chosen, onChanged) => _buildList(
        isMultiple: true,
        isSelected: chosen.contains,
        onTap: (item) {
          final current = onChanged.current;
          if (current.contains(item)) {
            onChanged([
              for (final other in current)
                if (other != item) other,
            ]);
          } else if (maxSelected == null || current.length < maxSelected!) {
            onChanged([...current, item]);
          }
        },
        frame: (header, list) => SmartSheetFrame<List<T>>(
          title: title,
          subtitle: texts.selectedCount(chosen.length),
          header: header,
          padding: _listPadding,
          actions: [
            SmartPopupAction(
              label: texts.reset,
              kind: SmartActionKind.outlined,
              isEnabled: chosen.isNotEmpty,
              closes: false,
              onPressed: () {
                onChanged([]);
                return false;
              },
            ),
            SmartPopupAction(
              label: confirmText ?? texts.done,
              isEnabled: chosen.length >= minSelected,
              resolve: () => onChanged.current,
            ),
          ],
          child: list,
        ),
      ),
    );
  }
}

/// A tall sheet with a search field. A tap on a result closes it.
class SmartSearchSheet<T extends Object> extends SmartSelectionSheetBase<T, T> {
  /// Creates a sheet. Give either [items] or [onSearch].
  const SmartSearchSheet({
    super.key,
    super.title,
    super.items,
    super.onSearch,
    required super.itemLabel,
    super.itemSubtitle,
    super.itemLeading,
    super.itemEnabled,
    super.searchHint,
  }) : super(searchable: true);

  @override
  SmartSheetOptions get defaultOptions => const SmartSheetOptions(
    snapPoints: SmartSnapPoints([0.6, 0.95], initialIndex: 1),
  );

  @override
  Widget build(BuildContext context) => _buildList(
    isMultiple: false,
    isSelected: (_) => false,
    onTap: (item) => SmartPopup.close<T>(context, item),
    frame: (header, list) => SmartSheetFrame<T>(
      title: title,
      header: header,
      padding: _listPadding,
      child: list,
    ),
  );
}

/// Lets people choose the order of a list.
class SmartSortSheet<T extends Object> extends SmartSelectionSheet<T> {
  /// Creates a sheet.
  const SmartSortSheet({
    super.key,
    super.title,
    required super.items,
    required super.itemLabel,
    super.itemSubtitle,
    super.selected,
  });

  @override
  Widget build(BuildContext context) => SmartSelectionSheet<T>(
    title: title ?? SmartDialogLocalizations.of(context).sortBy,
    items: items,
    itemLabel: itemLabel,
    itemSubtitle: itemSubtitle,
    selected: selected,
  );
}

/// A choice within a [SmartFilterGroup].
@immutable
class SmartFilterOption {
  /// Creates an option.
  const SmartFilterOption({required this.id, required this.label, this.count});

  /// Identifies the option.
  final String id;

  /// Text.
  final String label;

  /// Number of matching items, shown behind the text.
  final int? count;
}

/// A titled group of options.
@immutable
class SmartFilterGroup {
  /// Creates a group.
  const SmartFilterGroup({
    required this.id,
    required this.label,
    required this.options,
    this.isMultiple = true,
  });

  /// Identifies the group.
  final String id;

  /// Title.
  final String label;

  /// The choices.
  final List<SmartFilterOption> options;

  /// Whether several options can be chosen.
  final bool isMultiple;
}

/// The chosen filters.
@immutable
class SmartFilterSelection {
  /// Creates a selection.
  const SmartFilterSelection({this.options = const {}, this.priceRange});

  /// Chosen option ids by group id.
  final Map<String, Set<String>> options;

  /// Chosen price range, or null for all prices.
  final RangeValues? priceRange;

  /// Number of chosen options, counting a price range as one.
  int get count =>
      options.values.fold(0, (sum, ids) => sum + ids.length) +
      (priceRange == null ? 0 : 1);

  /// Whether [option] in [group] is chosen.
  bool contains(String group, String option) =>
      options[group]?.contains(option) ?? false;

  /// A copy with [option] switched on or off.
  SmartFilterSelection toggle(SmartFilterGroup group, String option) {
    final current = options[group.id] ?? const <String>{};
    final next = current.contains(option)
        ? current.difference({option})
        : {if (group.isMultiple) ...current, option};
    return SmartFilterSelection(
      options: {
        for (final entry in options.entries)
          if (entry.key != group.id) entry.key: entry.value,
        if (next.isNotEmpty) group.id: next,
      },
      priceRange: priceRange,
    );
  }

  /// A copy with another price range.
  SmartFilterSelection withPriceRange(RangeValues? range) =>
      SmartFilterSelection(options: options, priceRange: range);
}

/// Lets people filter a list by options and price.
class SmartFilterSheet extends SmartSheetWidget<SmartFilterSelection> {
  /// Creates a sheet.
  const SmartFilterSheet({
    super.key,
    this.title,
    required this.groups,
    this.selected = const SmartFilterSelection(),
    this.priceBounds,
    this.currencyCode,
    this.applyText,
  });

  /// Title.
  final String? title;

  /// The groups.
  final List<SmartFilterGroup> groups;

  /// The current filters.
  final SmartFilterSelection selected;

  /// Lowest and highest price. Without it there is no price filter.
  final RangeValues? priceBounds;

  /// ISO 4217 code of the currency, such as USD.
  final String? currencyCode;

  /// Text of the apply button.
  final String? applyText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartValueBuilder<SmartFilterSelection>(
      initial: selected,
      builder: (context, value, onChanged) =>
          SmartSheetFrame<SmartFilterSelection>(
            title: title ?? texts.filters,
            trailing: SmartActionButton(
              label: texts.reset,
              kind: SmartActionKind.text,
              onPressed: value.count == 0
                  ? null
                  : () => onChanged(const SmartFilterSelection()),
            ),
            scrollable: true,
            actions: [
              SmartPopupAction(
                label: value.count == 0
                    ? applyText ?? texts.apply
                    : '${applyText ?? texts.apply} '
                          '(${SmartFormat.of(context).number(value.count)})',
                resolve: () => onChanged.current,
              ),
            ],
            child: Builder(
              builder: (context) => _buildGroups(context, value, onChanged),
            ),
          ),
    );
  }

  Widget _buildGroups(
    BuildContext context,
    SmartFilterSelection value,
    SmartValueSetter<SmartFilterSelection> onChanged,
  ) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    final bounds = priceBounds;
    final range = value.priceRange ?? bounds;
    Widget heading(String text) => Padding(
      padding: EdgeInsets.only(top: theme.spacing.sm, bottom: theme.spacing.sm),
      child: Semantics(header: true, child: Text(text, style: theme.label)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in groups) ...[
          heading(group.label),
          Wrap(
            spacing: theme.spacing.sm,
            runSpacing: theme.spacing.xs,
            children: [
              for (final option in group.options)
                FilterChip(
                  label: Text(
                    option.count == null
                        ? option.label
                        : '${option.label} (${format.number(option.count!)})',
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  selected: value.contains(group.id, option.id),
                  onSelected: (_) =>
                      onChanged(onChanged.current.toggle(group, option.id)),
                ),
            ],
          ),
          SizedBox(height: theme.spacing.sm),
        ],
        if (bounds != null && range != null) ...[
          heading(texts.priceRange),
          Text(
            '${format.price(range.start.round(), currencyCode)} – '
            '${format.price(range.end.round(), currencyCode)}',
            style: theme.body,
          ),
          RangeSlider(
            values: range,
            min: bounds.start,
            max: bounds.end,
            labels: RangeLabels(
              format.price(range.start.round(), currencyCode),
              format.price(range.end.round(), currencyCode),
            ),
            semanticFormatterCallback: (price) =>
                format.price(price.round(), currencyCode),
            onChanged: (next) => onChanged(
              onChanged.current.withPriceRange(next == bounds ? null : next),
            ),
          ),
        ],
      ],
    );
  }
}
