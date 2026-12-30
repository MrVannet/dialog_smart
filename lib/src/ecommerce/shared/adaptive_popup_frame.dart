// Internal: not exported by the package.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/material.dart';

import '../../bottom_sheets/general/smart_sheet_frame.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/utilities/smart_value_builder.dart';
import '../../dialogs/general/smart_dialog_frame.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import '../../widgets/smart_states.dart';

/// Lets one body serve as a dialog and as a sheet.
class AdaptivePopupFrame<T extends Object?> extends StatelessWidget {
  const AdaptivePopupFrame({
    super.key,
    required this.isSheet,
    this.title,
    this.message,
    this.semanticLabel,
    this.header,
    this.footer,
    this.actions = const [],
    this.maxWidth,
    required this.child,
  });

  final bool isSheet;
  final String? title;
  final String? message;
  final String? semanticLabel;
  final Widget? header;
  final Widget? footer;
  final List<SmartPopupAction<T>> actions;
  final double? maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (isSheet) {
      return SmartSheetFrame<T>(
        title: title,
        subtitle: message,
        semanticLabel: semanticLabel,
        header: header,
        footer: footer,
        actions: actions,
        scrollable: true,
        child: child,
      );
    }
    final gap = SmartPopupTheme.raw(context).spacing;
    return SmartDialogFrame<T>(
      title: title,
      message: message,
      semanticLabel: semanticLabel,
      textAlign: TextAlign.start,
      showClose: true,
      maxWidth: maxWidth,
      actions: actions,
      child: header == null && footer == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null) ...[header!, SizedBox(height: gap.md)],
                child,
                if (footer != null) ...[SizedBox(height: gap.lg), footer!],
              ],
            ),
    );
  }
}

/// Lets people choose one of a few tiles and confirm.
class ChoicePopup<T extends Object> extends StatelessWidget {
  const ChoicePopup({
    super.key,
    required this.isSheet,
    required this.title,
    this.message,
    required this.items,
    required this.selected,
    required this.isEnabled,
    required this.confirmText,
    required this.tileBuilder,
    this.header,
    this.footer,
    this.emptyTitle,
    this.onConfirm,
  });

  final bool isSheet;
  final String title;
  final String? message;
  final List<T> items;
  final T? selected;
  final bool Function(T item) isEnabled;
  final String confirmText;
  final Widget Function(T item, bool isSelected, VoidCallback onTap)
  tileBuilder;
  final Widget? header;
  final Widget? footer;
  final String? emptyTitle;
  final FutureOr<bool> Function(T item)? onConfirm;

  @override
  Widget build(BuildContext context) => SmartValueBuilder<T?>(
    initial: selected,
    builder: (context, value, onChanged) => AdaptivePopupFrame<T>(
      isSheet: isSheet,
      title: title,
      message: message,
      header: header,
      footer: footer,
      actions: [
        if (items.isNotEmpty)
          SmartPopupAction<T>(
            label: confirmText,
            isEnabled: value != null && isEnabled(value),
            value: value,
            onPressed: onConfirm == null || value == null
                ? null
                : () => onConfirm!(value),
          ),
      ],
      child: items.isEmpty
          ? SmartEmptyState(title: emptyTitle)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SmartPopupTheme.raw(context).spacing.sm,
              children: [
                for (final item in items)
                  tileBuilder(item, item == value, () => onChanged(item)),
              ],
            ),
    ),
  );
}

/// A label and a value next to each other.
class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(flex: 2, child: Text(label, style: theme.body)),
            const SizedBox(width: 12),
            Flexible(
              flex: 3,
              child: Text(value, style: theme.label, textAlign: TextAlign.end),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tinted box around important details.
class DetailBox extends StatelessWidget {
  const DetailBox({super.key, required this.child, this.tone});

  final Widget child;
  final SmartTone? tone;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(theme.spacing.lg),
      decoration: BoxDecoration(
        color: tone == null
            ? theme.colors.fill
            : theme.colors.forTone(tone!).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(theme.radius.md),
      ),
      child: child,
    );
  }
}
