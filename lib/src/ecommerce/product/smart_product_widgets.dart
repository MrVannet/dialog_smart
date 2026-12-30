import 'package:flutter/material.dart';

import '../../accessibility/smart_accessibility.dart';
import '../../animations/smart_effects.dart';
import '../../core/constants/smart_defaults.dart';
import '../../core/enums/smart_enums.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../themes/smart_popup_theme.dart';
import 'smart_image.dart';
import 'smart_product_controller.dart';
import 'smart_product_data.dart';

/// A price, with the original price and the discount next to it.
///
/// Changes of the price are animated.
class SmartPriceView extends StatelessWidget {
  /// Creates a price.
  const SmartPriceView({
    super.key,
    required this.price,
    this.originalPrice,
    this.currencyCode,
    this.showDiscount = false,
    this.style,
  });

  /// Price to pay.
  final num price;

  /// Price before the discount. Only shown when it is higher.
  final num? originalPrice;

  /// ISO 4217 code of the currency. Without it no symbol is shown.
  final String? currencyCode;

  /// Whether the discount is shown as a badge.
  final bool showDiscount;

  /// Style of [price].
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final format = SmartFormat.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final discount = smartDiscount(price, originalPrice);
    final original = discount == null
        ? null
        : format.price(originalPrice!, currencyCode);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: theme.spacing.sm,
      runSpacing: 2,
      children: [
        SmartAnimatedValue(
          value: price,
          text: format.price(price, currencyCode),
          style: theme.price.merge(style),
        ),
        if (original != null)
          Text(
            original,
            // Struck through text is not announced as such.
            semanticsLabel: '${texts.originalPrice}: $original',
            style: theme.caption.copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ),
        if (showDiscount && discount != null)
          SmartDiscountBadge(discount: discount),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.color,
    this.onColor,
    this.icon,
  });

  final String text;
  final Color color;
  final Color? onColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final foreground = onColor ?? color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: onColor == null ? color.withValues(alpha: 0.12) : color,
        borderRadius: BorderRadius.circular(theme.radius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              style: theme.caption.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A badge such as "25% off".
class SmartDiscountBadge extends StatelessWidget {
  /// Creates a badge.
  const SmartDiscountBadge({super.key, required this.discount, this.label});

  /// Share that is saved, from 0 to 1.
  final double discount;

  /// Replaces the text.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = SmartPopupTheme.of(context).colors;
    return _Badge(
      text:
          label ??
          SmartDialogLocalizations.of(context)
              .percentOff(SmartFormat.of(context).percent(discount)),
      color: colors.error,
      onColor: colors.onError,
    );
  }
}

/// A badge that tells whether a product is available.
class SmartStockBadge extends StatelessWidget {
  /// Creates a badge.
  const SmartStockBadge({
    super.key,
    required this.status,
    this.stock,
    this.label,
  });

  /// Availability.
  final SmartStockStatus status;

  /// How many are left, for the low stock text.
  final int? stock;

  /// Replaces the text.
  final String? label;

  /// The text for [status].
  static String text(
    BuildContext context,
    SmartStockStatus status,
    int? stock,
  ) {
    final texts = SmartDialogLocalizations.of(context);
    return switch (status) {
      SmartStockStatus.inStock => texts.inStock,
      SmartStockStatus.lowStock when stock != null => texts.lowStock(stock),
      SmartStockStatus.lowStock => texts.inStock,
      SmartStockStatus.outOfStock => texts.outOfStock,
      SmartStockStatus.preorder => texts.preorder,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = SmartPopupTheme.of(context).colors;
    final (icon, color) = switch (status) {
      SmartStockStatus.inStock => (Icons.check_circle_rounded, colors.success),
      SmartStockStatus.lowStock => (Icons.bolt_rounded, colors.warning),
      SmartStockStatus.outOfStock => (Icons.block_rounded, colors.error),
      SmartStockStatus.preorder => (Icons.schedule_rounded, colors.info),
    };
    return _Badge(
      text: label ?? text(context, status, stock),
      icon: icon,
      color: color,
    );
  }
}

/// Buttons to change a quantity.
///
/// Screen readers can also adjust the value with a swipe.
class SmartQuantityStepper extends StatelessWidget {
  /// Creates a stepper.
  const SmartQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max,
    this.step = 1,
  }) : assert(step > 0);

  /// The quantity.
  final int value;

  /// Called with the new quantity. Null disables the stepper.
  final ValueChanged<int>? onChanged;

  /// Smallest quantity.
  final int min;

  /// Largest quantity, or null without a limit.
  final int? max;

  /// How much a tap changes.
  final int step;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    final less = onChanged != null && value - step >= min
        ? () => onChanged!(value - step)
        : null;
    final more = onChanged != null && (max == null || value + step <= max!)
        ? () => onChanged!(value + step)
        : null;
    Widget button(IconData icon, String label, VoidCallback? onPressed) =>
        IconButton(
          constraints: const BoxConstraints.tightFor(
            width: SmartDefaults.minTouchTarget,
            height: SmartDefaults.minTouchTarget,
          ),
          icon: Icon(icon, size: 20),
          color: theme.colors.onSurface,
          tooltip: label,
          onPressed: onPressed == null
              ? null
              : () {
                  SmartAccessibility.selectionClick(context);
                  onPressed();
                },
        );
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.fill,
          borderRadius: BorderRadius.circular(
            theme.usesIosControls ? 100 : theme.radius.button,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(Icons.remove_rounded, texts.decreaseQuantity, less),
            Semantics(
              container: true,
              label: texts.quantity,
              value: format.number(value),
              increasedValue: more == null ? null : format.number(value + step),
              decreasedValue: less == null ? null : format.number(value - step),
              onIncrease: more,
              onDecrease: less,
              liveRegion: true,
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 28),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: SmartAnimatedValue(
                      value: value,
                      text: format.number(value),
                      style: theme.label,
                    ),
                  ),
                ),
              ),
            ),
            button(Icons.add_rounded, texts.increaseQuantity, more),
          ],
        ),
      ),
    );
  }
}

/// Colour swatches.
class SmartColorSelector extends StatelessWidget {
  /// Creates a selector.
  const SmartColorSelector({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onSelected,
    this.isAvailable,
  });

  /// The colours. Options without a colour are shown in grey.
  final List<SmartOption> options;

  /// Id of the chosen option.
  final String? selectedId;

  /// Called with the id of the tapped option.
  final ValueChanged<String> onSelected;

  /// Whether an option can be bought. Unavailable ones are struck through but
  /// can still be chosen, so that people can look at them.
  final bool Function(String id)? isAvailable;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return Wrap(
      children: [
        for (final option in options)
          _buildSwatch(context, theme, option, option.id == selectedId),
      ],
    );
  }

  Widget _buildSwatch(
    BuildContext context,
    SmartResolvedTheme theme,
    SmartOption option,
    bool selected,
  ) {
    final available = isAvailable?.call(option.id) ?? true;
    final color = option.color ?? Colors.grey;
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return _OptionSemantics(
      label: option.label,
      isSelected: selected,
      isAvailable: available,
      child: InkResponse(
        onTap: () {
          SmartAccessibility.selectionClick(context);
          onSelected(option.id);
        },
        radius: SmartDefaults.minTouchTarget / 2,
        child: SizedBox.square(
          dimension: SmartDefaults.minTouchTarget,
          child: Center(
            child: AnimatedContainer(
              duration: theme.motion(const Duration(milliseconds: 160)),
              width: 38,
              height: 38,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? theme.colors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.colors.outline),
                ),
                child: !available
                    ? Icon(Icons.close_rounded, size: 18, color: onColor)
                    : selected
                    ? Icon(Icons.check_rounded, size: 18, color: onColor)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionSemantics extends StatelessWidget {
  const _OptionSemantics({
    required this.label,
    required this.isSelected,
    required this.isAvailable,
    required this.child,
  });

  final String label;
  final bool isSelected;
  final bool isAvailable;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: isSelected,
    inMutuallyExclusiveGroup: true,
    label: isAvailable
        ? label
        : '$label, ${SmartDialogLocalizations.of(context).outOfStock}',
    child: Material(
      type: MaterialType.transparency,
      child: Tooltip(message: label, excludeFromSemantics: true, child: child),
    ),
  );
}

/// Buttons for sizes and other text options.
class SmartSizeSelector extends StatelessWidget {
  /// Creates a selector.
  const SmartSizeSelector({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onSelected,
    this.isAvailable,
  });

  /// The options.
  final List<SmartOption> options;

  /// Id of the chosen option.
  final String? selectedId;

  /// Called with the id of the tapped option.
  final ValueChanged<String> onSelected;

  /// Whether an option can be bought. Unavailable ones are struck through but
  /// can still be chosen, so that people can look at them.
  final bool Function(String id)? isAvailable;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final colors = theme.colors;
    return Wrap(
      spacing: theme.spacing.sm,
      runSpacing: theme.spacing.sm,
      children: [
        for (final option in options)
          Builder(
            builder: (context) {
              final selected = option.id == selectedId;
              final available = isAvailable?.call(option.id) ?? true;
              final radius = BorderRadius.circular(theme.radius.md);
              return _OptionSemantics(
                label: option.label,
                isSelected: selected,
                isAvailable: available,
                child: InkWell(
                  borderRadius: radius,
                  onTap: () {
                    SmartAccessibility.selectionClick(context);
                    onSelected(option.id);
                  },
                  child: AnimatedContainer(
                    duration: theme.motion(const Duration(milliseconds: 160)),
                    constraints: const BoxConstraints(
                      minWidth: SmartDefaults.minTouchTarget,
                      minHeight: SmartDefaults.minTouchTarget,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: selected ? colors.primary : colors.fill,
                      borderRadius: radius,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: ExcludeSemantics(
                        child: Text(
                          option.label,
                          style: theme.label.copyWith(
                            color: selected
                                ? colors.onPrimary
                                : available
                                ? colors.onSurface
                                : colors.onSurfaceMuted,
                            decoration: available
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Selectors for all option groups of a product.
class SmartVariantSelector extends StatelessWidget {
  /// Creates a selector.
  const SmartVariantSelector({super.key, required this.controller});

  /// Holds the choice.
  final SmartProductController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final theme = SmartPopupTheme.of(context);
      final texts = SmartDialogLocalizations.of(context);
      final product = controller.product;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing.md,
        children: [
          for (final group in product.optionGroups)
            _buildGroup(theme, group, controller.selectedOptions[group.id]),
          if (product.variants.isNotEmpty && controller.variant == null)
            SmartLiveRegion(
              child: Text(
                texts.unavailableCombination,
                style: theme.caption.copyWith(color: theme.colors.error),
              ),
            ),
        ],
      );
    },
  );

  Widget _buildGroup(
    SmartResolvedTheme theme,
    SmartOptionGroup group,
    String? selected,
  ) {
    final chosen = group.options.where((option) => option.id == selected);
    void select(String id) => controller.selectOption(group.id, id);
    bool available(String id) => controller.isOptionAvailable(group.id, id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: group.label,
            style: theme.label,
            children: [
              if (chosen.isNotEmpty)
                TextSpan(text: '  ${chosen.first.label}', style: theme.body),
            ],
          ),
        ),
        SizedBox(height: theme.spacing.sm),
        if (group.isColor)
          SmartColorSelector(
            options: group.options,
            selectedId: selected,
            onSelected: select,
            isAvailable: available,
          )
        else
          SmartSizeSelector(
            options: group.options,
            selectedId: selected,
            onSelected: select,
            isAvailable: available,
          ),
      ],
    );
  }
}

/// Rating stars, for showing or for choosing.
class SmartRatingView extends StatelessWidget {
  /// Shows a [rating].
  const SmartRatingView({
    super.key,
    required this.rating,
    this.max = 5,
    this.reviewCount,
    this.showValue = true,
    this.size = 18,
  }) : onChanged = null;

  /// Lets people choose a rating.
  const SmartRatingView.input({
    super.key,
    required this.rating,
    required ValueChanged<double> this.onChanged,
    this.max = 5,
    this.size = 40,
  }) : reviewCount = null,
       showValue = false;

  /// The rating, from 0 to [max].
  final double rating;

  /// Number of stars.
  final int max;

  /// Number of reviews, shown in brackets.
  final int? reviewCount;

  /// Whether the rating is also shown as a number.
  final bool showValue;

  /// Size of a star.
  final double size;

  /// Called with a chosen rating.
  final ValueChanged<double>? onChanged;

  IconData _icon(int index) => rating >= index + 0.75
      ? Icons.star_rounded
      : rating >= index + 0.25
      ? Icons.star_half_rounded
      : Icons.star_outline_rounded;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    final color = theme.colors.rating;
    String describe(num value) =>
        texts.ratingOf(format.number(value), format.number(max));

    if (onChanged != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < max; i++)
            Flexible(
              child: Semantics(
                container: true,
                button: true,
                inMutuallyExclusiveGroup: true,
                selected: rating == i + 1,
                label: describe(i + 1),
                child: InkResponse(
                  onTap: () {
                    SmartAccessibility.selectionClick(context);
                    onChanged!(i + 1);
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: SmartDefaults.minTouchTarget,
                      minWidth: SmartDefaults.minTouchTarget,
                    ),
                    child: AnimatedScale(
                      scale: rating >= i + 1 && !theme.reduceMotion ? 1.08 : 1,
                      duration: const Duration(milliseconds: 160),
                      child: Icon(_icon(i), size: size, color: color),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }
    return Semantics(
      container: true,
      label: [
        describe(rating),
        if (reviewCount != null) texts.reviewCount(format.number(reviewCount!)),
      ].join(', '),
      child: ExcludeSemantics(
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < max; i++)
                  Icon(_icon(i), size: size, color: color),
              ],
            ),
            if (showValue || reviewCount != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 6),
                child: Text(
                  [
                    if (showValue) format.number(rating),
                    if (reviewCount != null) '(${format.number(reviewCount!)})',
                  ].join(' '),
                  style: theme.caption,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A review by a customer.
class SmartReviewCard extends StatelessWidget {
  /// Creates a review.
  const SmartReviewCard({
    super.key,
    required this.author,
    required this.rating,
    this.text,
    this.date,
    this.avatar,
    this.isVerified = false,
    this.footer,
  });

  /// Who wrote it.
  final String author;

  /// Rating out of five.
  final double rating;

  /// The text.
  final String? text;

  /// When it was written.
  final DateTime? date;

  /// Picture of the author. The first letter of the name by default.
  final ImageProvider? avatar;

  /// Whether the author bought the product.
  final bool isVerified;

  /// Shown below the text, such as pictures or a reply.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final gap = theme.spacing;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: theme.colors.primary.withValues(alpha: 0.14),
                  foregroundImage: avatar,
                  child: Text(
                    author.characters.firstOrNull ?? '',
                    style: theme.label,
                  ),
                ),
              ),
              SizedBox(width: gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(author, style: theme.label),
                    if (date != null)
                      Text(
                        SmartFormat.of(context).date(date!),
                        style: theme.caption,
                      ),
                  ],
                ),
              ),
              SmartRatingView(rating: rating, size: 16, showValue: false),
            ],
          ),
          if (text != null)
            Padding(
              padding: EdgeInsets.only(top: gap.sm),
              child: Text(text!, style: theme.body),
            ),
          if (isVerified)
            Padding(
              padding: EdgeInsets.only(top: gap.sm),
              child: _Badge(
                text: SmartDialogLocalizations.of(context).verifiedPurchase,
                icon: Icons.verified_rounded,
                color: theme.colors.success,
              ),
            ),
          if (footer != null)
            Padding(
              padding: EdgeInsets.only(top: gap.sm),
              child: footer,
            ),
        ],
      ),
    );
  }
}

/// Pictures to swipe through, with dots.
class SmartProductImageGallery extends StatefulWidget {
  /// Creates a gallery.
  const SmartProductImageGallery({
    super.key,
    required this.images,
    this.semanticLabel,
    this.aspectRatio = 1.25,
    this.radius,
    this.fit = BoxFit.cover,
    this.heroTag,
    this.onTap,
  });

  /// The pictures. The gallery returns to the first one when they change.
  final List<ImageProvider> images;

  /// What the pictures show, usually the name of the product.
  final String? semanticLabel;

  /// Width divided by height.
  final double aspectRatio;

  /// Corner radius.
  final double? radius;

  /// How the pictures fill the box.
  final BoxFit fit;

  /// Tag for a [Hero] around the gallery, for shared element transitions
  /// between pages. Flutter does not run them between a page and a popup; use
  /// `SmartAnimation.fromWidget` there.
  final Object? heroTag;

  /// Called with the index of a tapped picture.
  final ValueChanged<int>? onTap;

  @override
  State<SmartProductImageGallery> createState() =>
      _SmartProductImageGalleryState();
}

class _SmartProductImageGalleryState extends State<SmartProductImageGallery> {
  final PageController _pages = PageController();
  int _index = 0;

  @override
  void didUpdateWidget(SmartProductImageGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images.firstOrNull != widget.images.firstOrNull) {
      _index = 0;
      if (_pages.hasClients) _pages.jumpToPage(0);
    } else if (_index >= widget.images.length) {
      _index = 0;
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) {
    final theme = SmartPopupTheme.of(context);
    theme.reduceMotion
        ? _pages.jumpToPage(index)
        : _pages.animateToPage(
            index,
            duration: theme.animation.duration,
            curve: theme.animation.curve,
          );
  }

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final count = widget.images.length;
    String label(int index) => [
      ?widget.semanticLabel,
      if (count > 1) texts.imageOf(index + 1, count),
    ].join(', ');
    Widget gallery = AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: count == 0
          ? SmartImage(
              image: null,
              semanticLabel: widget.semanticLabel,
              radius: widget.radius,
            )
          : PageView.builder(
              controller: _pages,
              itemCount: count,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) => GestureDetector(
                onTap: widget.onTap == null ? null : () => widget.onTap!(index),
                child: SmartImage(
                  image: widget.images[index],
                  semanticLabel: label(index),
                  fit: widget.fit,
                  radius: widget.radius ?? theme.radius.lg,
                ),
              ),
            ),
    );
    if (widget.heroTag != null) {
      gallery = Hero(tag: widget.heroTag!, child: gallery);
    }
    if (count < 2) return gallery;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        gallery,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Swiping needs a pointer; the buttons work with a keyboard.
            _arrow(Icons.chevron_left_rounded, _index - 1, texts.imageOf),
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: theme.motion(const Duration(milliseconds: 180)),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _index ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _index
                      ? theme.colors.primary
                      : theme.colors.onSurfaceMuted.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            _arrow(Icons.chevron_right_rounded, _index + 1, texts.imageOf),
          ],
        ),
      ],
    );
  }

  Widget _arrow(
    IconData icon,
    int target,
    String Function(int index, int count) label,
  ) {
    final count = widget.images.length;
    final valid = target >= 0 && target < count;
    return IconButton(
      icon: Icon(icon),
      color: SmartPopupTheme.of(context).colors.onSurfaceMuted,
      tooltip: valid ? label(target + 1, count) : null,
      onPressed: valid ? () => _go(target) : null,
    );
  }
}

/// A heart button that shows and changes the wishlist status.
class SmartWishlistButton extends StatelessWidget {
  /// Creates a button.
  const SmartWishlistButton({
    super.key,
    required this.isWishlisted,
    required this.onChanged,
  });

  /// Whether the product is on the wishlist.
  final bool isWishlisted;

  /// Called with the new status.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    return Material(
      color: theme.colors.surface.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      child: IconButton(
        isSelected: isWishlisted,
        constraints: const BoxConstraints.tightFor(
          width: SmartDefaults.minTouchTarget,
          height: SmartDefaults.minTouchTarget,
        ),
        tooltip: isWishlisted ? texts.removeFromWishlist : texts.addToWishlist,
        onPressed: onChanged == null
            ? null
            : () {
                SmartAccessibility.lightImpact(context);
                onChanged!(!isWishlisted);
              },
        icon: AnimatedSwitcher(
          duration: theme.motion(const Duration(milliseconds: 200)),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            isWishlisted
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            key: ValueKey(isWishlisted),
            size: 20,
            color: isWishlisted ? theme.colors.error : theme.colors.onSurface,
          ),
        ),
      ),
    );
  }
}

/// A product in a grid or list.
class SmartProductCard extends StatelessWidget {
  /// Creates a card.
  const SmartProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.onWishlistChanged,
    this.imageAspectRatio = 1.1,
    this.heroTag,
    this.badge,
  });

  /// What to show.
  final SmartProductData product;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  /// Called by the cart button, which is hidden without it.
  final VoidCallback? onAddToCart;

  /// Called by the heart button, which is hidden without it.
  final ValueChanged<bool>? onWishlistChanged;

  /// Width of the picture divided by its height.
  final double imageAspectRatio;

  /// Tag for a [Hero] around the picture.
  final Object? heroTag;

  /// Replaces the discount badge.
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final gap = theme.spacing;
    final discount = product.discount;
    final status = product.stockStatus;
    final radius = BorderRadius.circular(theme.radius.lg);
    Widget image = SmartImage(
      image: product.images.firstOrNull,
      radius: theme.radius.md,
    );
    if (heroTag != null) image = Hero(tag: heroTag!, child: image);
    final badge =
        this.badge ??
        (discount == null ? null : SmartDiscountBadge(discount: discount));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: theme.shadows.card,
      ),
      child: Material(
        color: theme.colors.surface,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(gap.sm + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: imageAspectRatio,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      image,
                      if (badge != null)
                        PositionedDirectional(top: 8, start: 8, child: badge),
                      if (onWishlistChanged != null)
                        PositionedDirectional(
                          top: 2,
                          end: 2,
                          child: SmartWishlistButton(
                            isWishlisted: product.isWishlisted,
                            onChanged: onWishlistChanged,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: gap.sm + 2),
                if (product.brand != null)
                  Text(
                    product.brand!,
                    style: theme.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(
                  product.name,
                  style: theme.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (product.rating != null)
                  Padding(
                    padding: EdgeInsets.only(top: gap.xs),
                    child: SmartRatingView(
                      rating: product.rating!,
                      reviewCount: product.reviewCount,
                      showValue: false,
                      size: 15,
                    ),
                  ),
                SizedBox(height: gap.xs),
                Row(
                  children: [
                    Expanded(
                      child: SmartPriceView(
                        price: product.price,
                        originalPrice: product.originalPrice,
                        currencyCode: product.currencyCode,
                      ),
                    ),
                    if (onAddToCart != null)
                      IconButton.filledTonal(
                        tooltip: texts.addToCart,
                        constraints: const BoxConstraints.tightFor(
                          width: SmartDefaults.minTouchTarget,
                          height: SmartDefaults.minTouchTarget,
                        ),
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          size: 20,
                        ),
                        onPressed: status == SmartStockStatus.outOfStock
                            ? null
                            : onAddToCart,
                      ),
                  ],
                ),
                if (status != SmartStockStatus.inStock)
                  Padding(
                    padding: EdgeInsets.only(top: gap.xs),
                    child: SmartStockBadge(
                      status: status,
                      stock: product.stock,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
