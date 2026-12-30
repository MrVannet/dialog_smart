import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../core/enums/smart_enums.dart';
import 'smart_product_data.dart';

/// Keeps track of the chosen options and quantity of a product.
///
/// Price, stock and pictures follow the choice. Call [updateProduct] when new
/// data arrives, such as from a stream.
class SmartProductController extends ChangeNotifier {
  /// Creates a controller. Without [selectedOptions], the first variant that
  /// is in stock is chosen.
  SmartProductController(
    SmartProductData product, {
    Map<String, String>? selectedOptions,
    this._quantity = 1,
    this.minQuantity = 1,
    this.maxQuantity,
  }) : _product = product,
       _options = {...?selectedOptions} {
    if (selectedOptions == null && product.variants.isNotEmpty) {
      final first = product.variants.firstWhere(
        _inStock,
        orElse: () => product.variants.first,
      );
      _options.addAll(first.options);
    }
    _clampQuantity();
  }

  /// Smallest quantity.
  final int minQuantity;

  /// Largest quantity per order, whatever the stock.
  final int? maxQuantity;

  SmartProductData _product;
  int _quantity;
  final Map<String, String> _options;

  /// The product.
  SmartProductData get product => _product;

  /// Chosen option ids by group id.
  Map<String, String> get selectedOptions => Map.unmodifiable(_options);

  /// How many.
  int get quantity => _quantity;

  /// The variant that matches all chosen options.
  SmartVariantData? get variant {
    for (final variant in _product.variants) {
      if (variant.options.length == _options.length &&
          variant.options.entries.every((e) => _options[e.key] == e.value)) {
        return variant;
      }
    }
    return null;
  }

  /// Price of one.
  num get unitPrice => variant?.price ?? _product.price;

  /// Price of one before the discount.
  num? get originalPrice =>
      variant?.price != null ? variant!.originalPrice : _product.originalPrice;

  /// Price of all.
  num get total => unitPrice * _quantity;

  /// How many are left of the current choice.
  int? get stock => variant?.stock ?? _product.stock;

  /// Pictures of the current choice.
  List<ImageProvider> get images => variant?.images ?? _product.images;

  /// Availability of the current choice.
  SmartStockStatus get stockStatus =>
      _product.variants.isNotEmpty && variant == null
      ? SmartStockStatus.outOfStock
      : smartStockStatus(
          stock,
          lowStockThreshold: _product.lowStockThreshold,
          isPreorder: _product.isPreorder,
        );

  /// Largest quantity that can be chosen now, or null without a limit.
  int? get effectiveMaxQuantity {
    final left = _product.isPreorder ? null : stock;
    if (left == null) return maxQuantity;
    return maxQuantity == null ? left : math.min(left, maxQuantity!);
  }

  /// Whether the current choice can be put in the cart.
  bool get canPurchase =>
      stockStatus != SmartStockStatus.outOfStock &&
      (effectiveMaxQuantity ?? minQuantity) >= minQuantity;

  /// The current choice as a result.
  SmartProductSelection toSelection([
    SmartProductAction action = SmartProductAction.addToCart,
  ]) => SmartProductSelection(
    product: _product,
    variant: variant,
    quantity: _quantity,
    action: action,
  );

  bool _inStock(SmartVariantData variant) =>
      _product.isPreorder || (variant.stock ?? _product.stock ?? 1) > 0;

  /// Whether [optionId] can be combined with the other chosen options and is
  /// in stock.
  bool isOptionAvailable(String groupId, String optionId) {
    if (_product.variants.isEmpty) return true;
    return _product.variants.any(
      (variant) =>
          variant.options[groupId] == optionId &&
          _inStock(variant) &&
          _options.entries.every(
            (e) => e.key == groupId || variant.options[e.key] == e.value,
          ),
    );
  }

  /// Chooses an option.
  void selectOption(String groupId, String optionId) {
    if (_options[groupId] == optionId) return;
    _options[groupId] = optionId;
    _clampQuantity();
    notifyListeners();
  }

  /// Changes the quantity, within the limits.
  set quantity(int value) {
    final before = _quantity;
    _quantity = value;
    _clampQuantity();
    if (_quantity != before) notifyListeners();
  }

  /// Replaces the product, keeping the choice.
  void updateProduct(SmartProductData product) {
    _product = product;
    _clampQuantity();
    notifyListeners();
  }

  void _clampQuantity() {
    final most = effectiveMaxQuantity;
    if (most != null && _quantity > most) _quantity = most;
    if (_quantity < minQuantity) _quantity = minQuantity;
  }
}
