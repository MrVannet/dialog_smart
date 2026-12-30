import 'dart:async';

import 'package:flutter/material.dart';

import '../../animations/smart_effects.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/utilities/smart_value_builder.dart';
import '../../ecommerce/product/smart_image.dart';
import '../../ecommerce/product/smart_product_data.dart';
import '../../ecommerce/product/smart_product_widgets.dart';
import '../../ecommerce/shared/adaptive_popup_frame.dart';
import '../../ecommerce/shared/product_popup.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import '../general/smart_dialog_frame.dart';
import '../general/smart_dialog_widget.dart';

/// Shows a product with all its details, options and quantity.
///
/// The result is the chosen variant and quantity.
class SmartProductDialog extends SmartDialogWidget<SmartProductSelection> {
  /// Creates a dialog.
  const SmartProductDialog({
    super.key,
    required this.product,
    this.updates,
    this.selectedOptions,
    this.quantity = 1,
    this.maxQuantity,
    this.confirmText,
    this.onAddToCart,
    this.onWishlistChanged,
    this.details,
  });

  /// What to show.
  final SmartProductData product;

  /// Newer versions of the product, such as live prices and stock.
  final Stream<SmartProductData>? updates;

  /// Chosen option ids by group id. The first variant in stock by default.
  final Map<String, String>? selectedOptions;

  /// Quantity to start with.
  final int quantity;

  /// Largest quantity per order.
  final int? maxQuantity;

  /// Text of the main button.
  final String? confirmText;

  /// Runs before the dialog closes. Return false to keep it open.
  final FutureOr<bool> Function(SmartProductSelection selection)? onAddToCart;

  /// Called by the heart button, which is hidden without it.
  final ValueChanged<bool>? onWishlistChanged;

  /// Shown at the end, such as reviews.
  final Widget? details;

  @override
  Widget build(BuildContext context) => ProductPopup(
    isSheet: false,
    kind: ProductPopupKind.details,
    product: product,
    updates: updates,
    selectedOptions: selectedOptions,
    quantity: quantity,
    maxQuantity: maxQuantity,
    confirmText: confirmText,
    onConfirm: onAddToCart,
    onWishlistChanged: onWishlistChanged,
    details: details,
  );
}

/// Shows the most important facts of a product, with a button for more.
///
/// Check [SmartProductSelection.action] to see which button was pressed.
class SmartProductQuickViewDialog
    extends SmartDialogWidget<SmartProductSelection> {
  /// Creates a dialog.
  const SmartProductQuickViewDialog({
    super.key,
    required this.product,
    this.updates,
    this.onAddToCart,
    this.onWishlistChanged,
  });

  /// What to show.
  final SmartProductData product;

  /// Newer versions of the product, such as live prices and stock.
  final Stream<SmartProductData>? updates;

  /// Runs before the dialog closes. Return false to keep it open.
  final FutureOr<bool> Function(SmartProductSelection selection)? onAddToCart;

  /// Called by the heart button, which is hidden without it.
  final ValueChanged<bool>? onWishlistChanged;

  @override
  Widget build(BuildContext context) => ProductPopup(
    isSheet: false,
    kind: ProductPopupKind.quickView,
    product: product,
    updates: updates,
    showQuantity: false,
    onConfirm: onAddToCart,
    onWishlistChanged: onWishlistChanged,
  );
}

/// Lets people choose the options and quantity of a product.
class SmartProductVariantDialog
    extends SmartDialogWidget<SmartProductSelection> {
  /// Creates a dialog.
  const SmartProductVariantDialog({
    super.key,
    required this.product,
    this.updates,
    this.selectedOptions,
    this.quantity = 1,
    this.maxQuantity,
    this.showQuantity = true,
    this.confirmText,
    this.onConfirm,
  });

  /// What to show.
  final SmartProductData product;

  /// Newer versions of the product, such as live prices and stock.
  final Stream<SmartProductData>? updates;

  /// Chosen option ids by group id. The first variant in stock by default.
  final Map<String, String>? selectedOptions;

  /// Quantity to start with.
  final int quantity;

  /// Largest quantity per order.
  final int? maxQuantity;

  /// Whether the quantity can be changed.
  final bool showQuantity;

  /// Text of the main button.
  final String? confirmText;

  /// Runs before the dialog closes. Return false to keep it open.
  final FutureOr<bool> Function(SmartProductSelection selection)? onConfirm;

  @override
  Widget build(BuildContext context) => ProductPopup(
    isSheet: false,
    kind: ProductPopupKind.variant,
    product: product,
    updates: updates,
    selectedOptions: selectedOptions,
    quantity: quantity,
    maxQuantity: maxQuantity,
    showQuantity: showQuantity,
    confirmText: confirmText,
    onConfirm: onConfirm,
  );
}

/// What people want to do after adding something to the cart.
enum SmartAddToCartAction {
  /// Look at the cart.
  viewCart,

  /// Go on shopping.
  continueShopping,
}

/// Tells that a product is in the cart. Show it after adding the product.
class SmartAddToCartDialog extends SmartDialogWidget<SmartAddToCartAction> {
  /// Creates a dialog.
  const SmartAddToCartDialog({
    super.key,
    required this.selection,
    this.variantLabel,
  });

  /// What was added.
  final SmartProductSelection selection;

  /// The chosen variant, such as "Red, M".
  final String? variantLabel;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<SmartAddToCartAction>(
      icon: const SmartCheckmark(),
      title: texts.addedToCart,
      actions: [
        SmartPopupAction(
          label: texts.continueShopping,
          kind: SmartActionKind.outlined,
          value: SmartAddToCartAction.continueShopping,
        ),
        SmartPopupAction(
          label: texts.viewCart,
          value: SmartAddToCartAction.viewCart,
        ),
      ],
      child: _ProductLine(
        product: selection.product,
        image: selection.variant?.images?.firstOrNull,
        details: [
          ?variantLabel,
          '${texts.quantity}: '
              '${SmartFormat.of(context).number(selection.quantity)}',
          SmartFormat.of(context)
              .price(selection.total, selection.product.currencyCode),
        ].join(' · '),
      ),
    );
  }
}

/// A small picture, the name and one line of details.
class _ProductLine extends StatelessWidget {
  const _ProductLine({required this.product, this.image, this.details});

  final SmartProductData product;
  final ImageProvider? image;
  final String? details;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return DetailBox(
      child: Row(
        children: [
          SizedBox.square(
            dimension: 56,
            child: SmartImage(image: image ?? product.images.firstOrNull),
          ),
          SizedBox(width: theme.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: theme.label),
                if (details != null) Text(details!, style: theme.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What to do with an item instead of keeping it in the cart.
enum SmartRemoveCartAction {
  /// Remove it.
  remove,

  /// Remove it and put it on the wishlist.
  moveToWishlist,
}

/// Asks before an item is removed from the cart. The result is null when the
/// item stays.
class SmartRemoveCartDialog extends SmartDialogWidget<SmartRemoveCartAction> {
  /// Creates a dialog.
  const SmartRemoveCartDialog({
    super.key,
    required this.productName,
    this.showMoveToWishlist = false,
    this.onRemove,
  });

  /// Name of the product.
  final String productName;

  /// Whether moving the item to the wishlist is offered.
  final bool showMoveToWishlist;

  /// Runs before the dialog closes. Return false to keep it open.
  final FutureOr<bool> Function()? onRemove;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<SmartRemoveCartAction>(
      icon: const SmartToneIcon(
        icon: Icons.remove_shopping_cart_outlined,
        tone: SmartTone.error,
      ),
      title: texts.removeItemTitle,
      message: productName,
      isAlert: true,
      actions: [
        SmartPopupAction(label: texts.cancel, kind: SmartActionKind.outlined),
        if (showMoveToWishlist)
          SmartPopupAction(
            label: texts.moveToWishlist,
            kind: SmartActionKind.tonal,
            value: SmartRemoveCartAction.moveToWishlist,
          ),
        SmartPopupAction(
          label: texts.remove,
          kind: SmartActionKind.danger,
          value: SmartRemoveCartAction.remove,
          onPressed: onRemove,
        ),
      ],
    );
  }
}

/// Asks for a quantity.
class SmartQuantityDialog extends SmartDialogWidget<int> {
  /// Creates a dialog.
  const SmartQuantityDialog({
    super.key,
    this.title,
    this.message,
    this.initialQuantity = 1,
    this.min = 1,
    this.max,
    this.unitPrice,
    this.currencyCode,
    this.confirmText,
  });

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Quantity to start with. Moved within [min] and [max].
  final int initialQuantity;

  /// Smallest quantity.
  final int min;

  /// Largest quantity, such as the stock.
  final int? max;

  /// Price of one, to show the total.
  final num? unitPrice;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  /// Text of the main button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    var initial = initialQuantity;
    if (max != null && initial > max!) initial = max!;
    if (initial < min) initial = min;
    return SmartValueBuilder<int>(
      initial: initial,
      builder: (context, value, onChanged) => SmartDialogFrame<int>(
        title: title ?? texts.quantity,
        message: message,
        actions: [
          SmartPopupAction(label: texts.cancel, kind: SmartActionKind.outlined),
          SmartPopupAction(
            label: confirmText ?? texts.confirm,
            value: value,
            isEnabled: max == null || value <= max!,
          ),
        ],
        child: Builder(
          builder: (context) => Column(
            children: [
              SmartQuantityStepper(
                value: value,
                min: min,
                max: max,
                onChanged: onChanged.call,
              ),
              if (unitPrice != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: SmartAnimatedValue(
                    value: unitPrice! * value,
                    text: SmartFormat.of(context)
                        .price(unitPrice! * value, currencyCode),
                    style: SmartPopupTheme.of(context).price,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tells that a product was put on or taken off the wishlist. The result is
/// true when people want to see the details.
class SmartWishlistDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartWishlistDialog({
    super.key,
    required this.product,
    required this.isWishlisted,
    this.viewText,
  });

  /// The product.
  final SmartProductData product;

  /// Whether it is on the wishlist now.
  final bool isWishlisted;

  /// Text of a second button, such as "View wishlist".
  final String? viewText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<bool>(
      icon: SmartToneIcon(
        icon: isWishlisted
            ? Icons.favorite_rounded
            : Icons.heart_broken_outlined,
        tone: isWishlisted ? SmartTone.error : SmartTone.neutral,
      ),
      title: isWishlisted ? texts.addedToWishlist : texts.removedFromWishlist,
      actions: [
        if (viewText != null)
          SmartPopupAction(
            label: viewText!,
            kind: SmartActionKind.outlined,
            value: true,
          ),
        SmartPopupAction(label: texts.ok, value: false),
      ],
      child: _ProductLine(product: product, details: product.brand),
    );
  }
}

/// Tells about a discount. The result is true for the main button.
class SmartDiscountDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartDiscountDialog({
    super.key,
    required this.discount,
    this.title,
    this.message,
    this.code,
    this.confirmText,
  });

  /// Share that is saved, from 0 to 1.
  final double discount;

  /// Title.
  final String? title;

  /// Conditions of the offer.
  final String? message;

  /// Coupon code to show.
  final String? code;

  /// Text of the main button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<bool>(
      icon: const SmartToneIcon(
        icon: Icons.local_offer_rounded,
        tone: SmartTone.error,
      ),
      title:
          title ?? texts.percentOff(SmartFormat.of(context).percent(discount)),
      message: message,
      showClose: true,
      actions: [
        SmartPopupAction(label: confirmText ?? texts.shopNow, value: true),
      ],
      child: code == null
          ? null
          : DetailBox(
              child: Builder(
                builder: (context) => Column(
                  children: [
                    Text(
                      texts.couponCode,
                      style: SmartPopupTheme.of(context).caption,
                    ),
                    SelectableText(
                      code!,
                      style: SmartPopupTheme.of(context).title,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Tells about a sale that ends soon, with a countdown. The button is disabled
/// when the time is over.
class SmartFlashSaleDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartFlashSaleDialog({
    super.key,
    required this.endsAt,
    this.product,
    this.title,
    this.message,
    this.confirmText,
    this.now = DateTime.now,
  });

  /// When the sale ends.
  final DateTime endsAt;

  /// The product on sale.
  final SmartProductData? product;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Text of the main button.
  final String? confirmText;

  /// The clock. Pass a server-based clock if the device time may be wrong.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) => _FlashSaleBody(this);
}

class _FlashSaleBody extends StatefulWidget {
  const _FlashSaleBody(this.dialog);

  final SmartFlashSaleDialog dialog;

  @override
  State<_FlashSaleBody> createState() => _FlashSaleBodyState();
}

class _FlashSaleBodyState extends State<_FlashSaleBody> {
  Timer? _timer;
  late Duration _left = _remaining();

  Duration _remaining() {
    final left = widget.dialog.endsAt.difference(widget.dialog.now());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _left = _remaining());
      if (_left == Duration.zero) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _clock {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(_left.inHours)}:${two(_left.inMinutes % 60)}:'
        '${two(_left.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final dialog = widget.dialog;
    final texts = SmartDialogLocalizations.of(context);
    final over = _left == Duration.zero;
    final product = dialog.product;
    return SmartDialogFrame<bool>(
      icon: const SmartToneIcon(
        icon: Icons.bolt_rounded,
        tone: SmartTone.warning,
      ),
      title: dialog.title ?? texts.flashSale,
      message: dialog.message,
      showClose: true,
      actions: [
        SmartPopupAction(
          label: over ? texts.saleEnded : dialog.confirmText ?? texts.shopNow,
          value: true,
          isEnabled: !over,
        ),
      ],
      child: Builder(
        builder: (context) {
          final theme = SmartPopupTheme.of(context);
          return Column(
            spacing: theme.spacing.md,
            children: [
              if (product != null) ...[
                _ProductLine(product: product),
                SmartPriceView(
                  price: product.price,
                  originalPrice: product.originalPrice,
                  currencyCode: product.currencyCode,
                  showDiscount: true,
                ),
              ],
              DetailBox(
                tone: SmartTone.warning,
                child: Column(
                  children: [
                    Text(
                      over ? texts.saleEnded : texts.endsIn,
                      style: theme.caption,
                    ),
                    if (!over)
                      Directionality(
                        // Clock digits read left to right in every language.
                        textDirection: TextDirection.ltr,
                        child: Text(
                          _clock,
                          style: theme.title.copyWith(
                            fontSize: 28,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Tells about the availability of a product. The result is true when people
/// want to be notified.
class SmartStockStatusDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartStockStatusDialog({
    super.key,
    required this.product,
    this.message,
    this.onNotify,
  });

  /// The product.
  final SmartProductData product;

  /// Explanation.
  final String? message;

  /// Runs when people ask to be notified. Return false to keep the dialog
  /// open. The button is only shown when the product is out of stock.
  final FutureOr<bool> Function()? onNotify;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    final status = product.stockStatus;
    final out = status == SmartStockStatus.outOfStock;
    return SmartDialogFrame<bool>(
      icon: SmartToneIcon(
        icon: out ? Icons.inventory_2_outlined : Icons.inventory_rounded,
        tone: switch (status) {
          SmartStockStatus.inStock => SmartTone.success,
          SmartStockStatus.lowStock => SmartTone.warning,
          SmartStockStatus.outOfStock => SmartTone.error,
          SmartStockStatus.preorder => SmartTone.info,
        },
      ),
      title: SmartStockBadge.text(context, status, product.stock),
      message: message,
      actions: [
        if (out && onNotify != null) ...[
          SmartPopupAction(
            label: texts.close,
            kind: SmartActionKind.outlined,
            value: false,
          ),
          SmartPopupAction(
            label: texts.notifyMe,
            value: true,
            onPressed: onNotify,
          ),
        ] else
          SmartPopupAction(label: texts.ok, value: false),
      ],
      child: _ProductLine(product: product, details: product.brand),
    );
  }
}

/// Tells that a price has changed since the product was put in the cart. The
/// result is true when the new price is accepted.
class SmartPriceChangeDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartPriceChangeDialog({
    super.key,
    required this.productName,
    required this.oldPrice,
    required this.newPrice,
    this.currencyCode,
    this.onAccept,
  });

  /// Name of the product.
  final String productName;

  /// Price before.
  final num oldPrice;

  /// Price now.
  final num newPrice;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  /// Runs before the dialog closes. Return false to keep it open.
  final FutureOr<bool> Function()? onAccept;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    final cheaper = newPrice < oldPrice;
    return SmartDialogFrame<bool>(
      icon: SmartToneIcon(
        icon: cheaper ? Icons.trending_down_rounded : Icons.trending_up_rounded,
        tone: cheaper ? SmartTone.success : SmartTone.warning,
      ),
      title: texts.priceChanged,
      message: productName,
      actions: [
        SmartPopupAction(
          label: texts.cancel,
          kind: SmartActionKind.outlined,
          value: false,
        ),
        SmartPopupAction(
          label: texts.acceptPrice,
          value: true,
          onPressed: onAccept,
        ),
      ],
      child: DetailBox(
        child: Column(
          children: [
            DetailRow(
              label: texts.previousPrice,
              value: format.price(oldPrice, currencyCode),
            ),
            DetailRow(
              label: texts.newPrice,
              value: format.price(newPrice, currencyCode),
            ),
          ],
        ),
      ),
    );
  }
}
