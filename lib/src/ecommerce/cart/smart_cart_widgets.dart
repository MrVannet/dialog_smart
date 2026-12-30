import 'dart:async';

import 'package:flutter/material.dart';

import '../../accessibility/smart_accessibility.dart';
import '../../animations/smart_effects.dart';
import '../../core/enums/smart_enums.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_button.dart';
import '../../widgets/smart_text_field.dart';
import '../product/smart_image.dart';
import '../product/smart_product_widgets.dart';

/// A line in the cart, for display.
@immutable
class SmartCartItemData {
  /// Creates a line.
  const SmartCartItemData({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    this.currencyCode,
    this.quantity = 1,
    this.maxQuantity,
    this.image,
    this.variantLabel,
  });

  /// Identifies the line.
  final String id;

  /// Name of the product.
  final String name;

  /// Price of one.
  final num price;

  /// Price of one before the discount.
  final num? originalPrice;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  /// How many.
  final int quantity;

  /// Largest quantity.
  final int? maxQuantity;

  /// Picture.
  final ImageProvider? image;

  /// The chosen variant, such as "Red, M".
  final String? variantLabel;

  /// Price of the line, for display.
  num get total => price * quantity;
}

/// A line of the cart, with a quantity stepper and a remove button.
class SmartCartItem extends StatelessWidget {
  /// Creates a line. Without callbacks it is read-only.
  const SmartCartItem({
    super.key,
    required this.item,
    this.onQuantityChanged,
    this.onRemove,
    this.onTap,
  });

  /// What to show.
  final SmartCartItemData item;

  /// Called with a new quantity.
  final ValueChanged<int>? onQuantityChanged;

  /// Called by the remove button.
  final VoidCallback? onRemove;

  /// Called when the line is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    final editable = onQuantityChanged != null || onRemove != null;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(theme.radius.md),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: theme.spacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(
                dimension: editable ? 80 : 56,
                child: SmartImage(image: item.image),
              ),
              SizedBox(width: theme.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: theme.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.variantLabel != null)
                      Text(item.variantLabel!, style: theme.caption),
                    if (!editable)
                      Text(
                        '${texts.quantity}: ${format.number(item.quantity)}',
                        style: theme.caption,
                      ),
                    SizedBox(height: theme.spacing.xs),
                    SmartPriceView(
                      price: item.total,
                      originalPrice: item.originalPrice == null
                          ? null
                          : item.originalPrice! * item.quantity,
                      currencyCode: item.currencyCode,
                      style: const TextStyle(fontSize: 16),
                    ),
                    if (editable)
                      Wrap(
                        spacing: theme.spacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (onQuantityChanged != null)
                            SmartQuantityStepper(
                              value: item.quantity,
                              max: item.maxQuantity,
                              onChanged: onQuantityChanged,
                            ),
                          if (onRemove != null)
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded),
                              color: theme.colors.onSurfaceMuted,
                              tooltip: '${texts.remove}: ${item.name}',
                              onPressed: onRemove,
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How a [SmartPriceLine] is shown.
enum SmartPriceLineKind {
  /// A normal amount.
  normal,

  /// An amount that is subtracted. Give it as a positive number.
  discount,

  /// The final amount.
  total,
}

/// A line of a [SmartPriceBreakdown].
@immutable
class SmartPriceLine {
  /// Creates a line.
  const SmartPriceLine(
    this.label,
    this.amount, {
    this.kind = SmartPriceLineKind.normal,
    this.isFree = false,
  });

  /// Text.
  final String label;

  /// Amount.
  final num amount;

  /// How the line is shown.
  final SmartPriceLineKind kind;

  /// Whether to show "Free" instead of the amount.
  final bool isFree;
}

/// Subtotal, discount, shipping, tax and total.
///
/// The amounts come from the app. The widget adds nothing up.
class SmartPriceBreakdown extends StatelessWidget {
  /// Creates a breakdown.
  const SmartPriceBreakdown({
    super.key,
    required this.lines,
    this.currencyCode,
  });

  /// The lines.
  final List<SmartPriceLine> lines;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in lines) ...[
          if (line.kind == SmartPriceLineKind.total)
            Divider(height: theme.spacing.xl, color: theme.colors.outline),
          MergeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      line.label,
                      style: line.kind == SmartPriceLineKind.total
                          ? theme.label
                          : theme.body,
                    ),
                  ),
                  SizedBox(width: theme.spacing.md),
                  Flexible(
                    child: SmartAnimatedValue(
                      value: line.amount,
                      text: line.isFree
                          ? texts.free
                          : format.price(
                              line.kind == SmartPriceLineKind.discount
                                  ? -line.amount
                                  : line.amount,
                              currencyCode,
                            ),
                      style: switch (line.kind) {
                        SmartPriceLineKind.total => theme.price,
                        SmartPriceLineKind.discount => theme.label.copyWith(
                          color: theme.colors.success,
                        ),
                        SmartPriceLineKind.normal => theme.label,
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// The items and prices of an order. The list of items can be collapsed.
class SmartOrderSummary extends StatefulWidget {
  /// Creates a summary.
  const SmartOrderSummary({
    super.key,
    required this.items,
    required this.lines,
    this.currencyCode,
    this.title,
    this.initiallyExpanded = false,
  });

  /// The items.
  final List<SmartCartItemData> items;

  /// The prices.
  final List<SmartPriceLine> lines;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  /// Title.
  final String? title;

  /// Whether the items are visible at first.
  final bool initiallyExpanded;

  @override
  State<SmartOrderSummary> createState() => _SmartOrderSummaryState();
}

class _SmartOrderSummaryState extends State<SmartOrderSummary> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final count = widget.items.fold(0, (sum, item) => sum + item.quantity);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          type: MaterialType.transparency,
          child: MergeSemantics(
            child: Semantics(
              expanded: _expanded,
              button: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(theme.radius.md),
                onTap: () => setState(() => _expanded = !_expanded),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title ?? texts.orderSummary,
                          style: theme.label,
                        ),
                      ),
                      Text(texts.itemCount(count), style: theme.caption),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: theme.motion(),
                        child: const Icon(Icons.expand_more_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SmartExpandable(
          isExpanded: _expanded,
          child: Column(
            children: [
              for (final item in widget.items) SmartCartItem(item: item),
            ],
          ),
        ),
        SmartPriceBreakdown(
          lines: widget.lines,
          currencyCode: widget.currencyCode,
        ),
      ],
    );
  }
}

/// A field to enter a coupon code.
class SmartCouponInput extends StatefulWidget {
  /// Creates a field.
  const SmartCouponInput({
    super.key,
    required this.onApply,
    this.appliedCode,
    this.onRemove,
    this.hint,
  });

  /// Checks a code. Return an error text, or null when it was accepted.
  final FutureOr<String?> Function(String code) onApply;

  /// The code in use. It is shown instead of the field.
  final String? appliedCode;

  /// Called to remove [appliedCode].
  final VoidCallback? onRemove;

  /// Hint inside the empty field.
  final String? hint;

  @override
  State<SmartCouponInput> createState() => _SmartCouponInputState();
}

class _SmartCouponInputState extends State<SmartCouponInput> {
  final TextEditingController _controller = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final code = _controller.text.trim();
    if (code.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      error = await widget.onApply(code);
    } catch (_) {
      if (mounted) error = SmartDialogLocalizations.of(context).error;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final applied = widget.appliedCode;
    if (applied != null) {
      return SmartLiveRegion(
        child: Row(
          children: [
            Icon(Icons.local_offer_rounded, color: theme.colors.success),
            SizedBox(width: theme.spacing.sm),
            Expanded(
              child: Text(
                applied,
                style: theme.label.copyWith(color: theme.colors.success),
              ),
            ),
            if (widget.onRemove != null)
              SmartActionButton(
                label: texts.remove,
                kind: SmartActionKind.text,
                onPressed: widget.onRemove,
              ),
          ],
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Material(
            type: MaterialType.transparency,
            child: SmartTextField(
              controller: _controller,
              label: texts.couponCode,
              hint: widget.hint,
              errorText: _error,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _apply(),
            ),
          ),
        ),
        SizedBox(width: theme.spacing.sm),
        SmartActionButton(
          label: texts.apply,
          kind: SmartActionKind.tonal,
          isLoading: _busy,
          onPressed: _apply,
        ),
      ],
    );
  }
}
