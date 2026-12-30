import 'package:flutter/foundation.dart';

import '../checkout/smart_checkout_data.dart';
import 'smart_cart_widgets.dart';

/// The contents of a cart, for display.
@immutable
class SmartCartData {
  /// Creates cart data.
  const SmartCartData({
    this.items = const [],
    this.lines = const [],
    this.currencyCode,
    this.couponCode,
  });

  /// The items.
  final List<SmartCartItemData> items;

  /// Subtotal, discount, shipping, tax and total, as computed by the app.
  final List<SmartPriceLine> lines;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  /// The coupon in use.
  final String? couponCode;
}

/// Everything shown at the checkout.
@immutable
class SmartCheckoutData {
  /// Creates checkout data.
  const SmartCheckoutData({
    required this.cart,
    this.address,
    this.shippingMethod,
    this.paymentMethod,
    this.canPlaceOrder = true,
  });

  /// The cart.
  final SmartCartData cart;

  /// Where to deliver.
  final SmartAddress? address;

  /// How to ship.
  final SmartShippingMethod? shippingMethod;

  /// How to pay.
  final SmartPaymentMethod? paymentMethod;

  /// Whether the order is complete. The app decides.
  final bool canPlaceOrder;
}
