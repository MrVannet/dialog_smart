import 'dart:async';

import 'package:flutter/material.dart';

import '../../ecommerce/product/smart_product_data.dart';
import '../../ecommerce/shared/product_popup.dart';
import '../general/smart_sheet_options.dart';
import '../general/smart_sheet_widget.dart';

/// Shows a product with all its details, options and quantity.
///
/// The result is the chosen variant and quantity.
class SmartProductSheet extends SmartSheetWidget<SmartProductSelection> {
  /// Creates a sheet.
  const SmartProductSheet({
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

  /// Runs before the sheet closes. Return false to keep it open.
  final FutureOr<bool> Function(SmartProductSelection selection)? onAddToCart;

  /// Called by the heart button, which is hidden without it.
  final ValueChanged<bool>? onWishlistChanged;

  /// Shown at the end, such as reviews.
  final Widget? details;

  @override
  SmartSheetOptions get defaultOptions => const SmartSheetOptions(
    snapPoints: SmartSnapPoints([0.6, 0.95], initialIndex: 1),
  );

  @override
  Widget build(BuildContext context) => ProductPopup(
    isSheet: true,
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

/// Lets people choose the options and quantity of a product.
class SmartProductVariantSheet extends SmartSheetWidget<SmartProductSelection> {
  /// Creates a sheet.
  const SmartProductVariantSheet({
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

  /// Runs before the sheet closes. Return false to keep it open.
  final FutureOr<bool> Function(SmartProductSelection selection)? onConfirm;

  @override
  Widget build(BuildContext context) => ProductPopup(
    isSheet: true,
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
