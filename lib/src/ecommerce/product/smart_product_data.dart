import 'package:flutter/widgets.dart';

import '../../core/enums/smart_enums.dart';

/// Turns your own product model into what the components display.
///
/// ```dart
/// SmartProductData toView(Product p) =>
///     SmartProductData(id: p.sku, name: p.title, price: p.priceInCents / 100);
/// ```
typedef SmartProductAdapter<T> = SmartProductData Function(T product);

/// What the product components display.
///
/// This is a view of a product, not a business model: only [id], [name] and
/// [price] are required, and nothing is shown for values that are missing.
/// Keep your own model and convert it with a [SmartProductAdapter].
@immutable
class SmartProductData {
  /// Creates product data.
  const SmartProductData({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    this.currencyCode,
    this.description,
    this.images = const [],
    this.stock,
    this.lowStockThreshold = 5,
    this.isPreorder = false,
    this.rating,
    this.reviewCount,
    this.brand,
    this.category,
    this.optionGroups = const [],
    this.variants = const [],
    this.shippingInfo,
    this.estimatedDelivery,
    this.isWishlisted = false,
  });

  /// Identifies the product.
  final String id;

  /// Name.
  final String name;

  /// Price to pay for one.
  final num price;

  /// Price before the discount.
  final num? originalPrice;

  /// ISO 4217 code of the currency, such as USD or KHR.
  final String? currencyCode;

  /// Description.
  final String? description;

  /// Pictures.
  final List<ImageProvider> images;

  /// How many are left, or null when that is not known.
  final int? stock;

  /// From this many on, the stock counts as low.
  final int lowStockThreshold;

  /// Whether the product can be ordered before it is released.
  final bool isPreorder;

  /// Average rating.
  final double? rating;

  /// Number of reviews.
  final int? reviewCount;

  /// Brand.
  final String? brand;

  /// Category.
  final String? category;

  /// What can be chosen, such as colour and size.
  final List<SmartOptionGroup> optionGroups;

  /// The combinations that exist.
  final List<SmartVariantData> variants;

  /// Shipping text, such as "Free delivery".
  final String? shippingInfo;

  /// Expected delivery date.
  final DateTime? estimatedDelivery;

  /// Whether the product is on the wishlist.
  final bool isWishlisted;

  /// Share of the original price that is saved, from 0 to 1, or null without a
  /// discount.
  double? get discount => smartDiscount(price, originalPrice);

  /// Availability.
  SmartStockStatus get stockStatus => smartStockStatus(
    stock,
    lowStockThreshold: lowStockThreshold,
    isPreorder: isPreorder,
  );
}

/// Share of [original] that is saved at [price], or null without a discount.
double? smartDiscount(num price, num? original) =>
    original == null || original <= price || original <= 0
    ? null
    : (original - price) / original;

/// Availability for a number of items left. An unknown number counts as
/// available.
SmartStockStatus smartStockStatus(
  int? stock, {
  int lowStockThreshold = 5,
  bool isPreorder = false,
}) => switch (stock) {
  _ when isPreorder => SmartStockStatus.preorder,
  null => SmartStockStatus.inStock,
  <= 0 => SmartStockStatus.outOfStock,
  _ when stock <= lowStockThreshold => SmartStockStatus.lowStock,
  _ => SmartStockStatus.inStock,
};

/// One value of a [SmartOptionGroup], such as Red or XL.
@immutable
class SmartOption {
  /// Creates an option.
  const SmartOption({required this.id, required this.label, this.color});

  /// Identifies the option.
  final String id;

  /// Text. Also read out for colours.
  final String label;

  /// Shown as a swatch.
  final Color? color;
}

/// Something that can be chosen, such as colour or size.
@immutable
class SmartOptionGroup {
  /// Creates a group.
  const SmartOptionGroup({
    required this.id,
    required this.label,
    required this.options,
  });

  /// Identifies the group.
  final String id;

  /// Title.
  final String label;

  /// The values.
  final List<SmartOption> options;

  /// Whether the values are shown as colour swatches.
  bool get isColor =>
      options.isNotEmpty && options.every((option) => option.color != null);
}

/// A combination of options that can be bought.
@immutable
class SmartVariantData {
  /// Creates a variant. Values left out are those of the product.
  const SmartVariantData({
    required this.id,
    required this.options,
    this.price,
    this.originalPrice,
    this.stock,
    this.images,
  });

  /// Identifies the variant.
  final String id;

  /// Option ids by group id, such as `{'color': 'red', 'size': 'm'}`.
  final Map<String, String> options;

  /// Price of this variant.
  final num? price;

  /// Price of this variant before the discount.
  final num? originalPrice;

  /// How many of this variant are left.
  final int? stock;

  /// Pictures of this variant.
  final List<ImageProvider>? images;
}

/// The result of choosing a product: which variant and how many.
@immutable
class SmartProductSelection {
  /// Creates a selection.
  const SmartProductSelection({
    required this.product,
    this.variant,
    this.quantity = 1,
    this.action = SmartProductAction.addToCart,
  });

  /// The product.
  final SmartProductData product;

  /// The variant, or null when the product has none.
  final SmartVariantData? variant;

  /// How many.
  final int quantity;

  /// Which button was pressed.
  final SmartProductAction action;

  /// Price of one.
  num get unitPrice => variant?.price ?? product.price;

  /// Price of all, before shipping and tax. For display only.
  num get total => unitPrice * quantity;
}

/// What to do with a chosen product.
enum SmartProductAction {
  /// Put it in the cart.
  addToCart,

  /// Open the product page.
  viewDetails,
}
