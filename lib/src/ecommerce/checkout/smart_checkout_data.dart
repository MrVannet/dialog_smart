import 'package:flutter/widgets.dart';

/// A coupon, for display.
@immutable
class SmartCoupon {
  /// Creates a coupon.
  const SmartCoupon({
    required this.code,
    required this.title,
    this.description,
    this.expiresAt,
    this.isEnabled = true,
  });

  /// The code.
  final String code;

  /// What it gives, such as "10% off".
  final String title;

  /// Conditions, or why it cannot be used.
  final String? description;

  /// Last day.
  final DateTime? expiresAt;

  /// Whether it can be used for this order. The app decides.
  final bool isEnabled;
}

/// A delivery address, for display.
@immutable
class SmartAddress {
  /// Creates an address.
  const SmartAddress({
    required this.id,
    required this.name,
    required this.address,
    this.label,
    this.phone,
    this.isDefault = false,
  });

  /// Identifies the address.
  final String id;

  /// Who receives the order.
  final String name;

  /// The address, already formatted for its country.
  final String address;

  /// Such as "Home" or "Office".
  final String? label;

  /// Phone number.
  final String? phone;

  /// Whether this is the usual address.
  final bool isDefault;
}

/// A way to ship an order, for display.
@immutable
class SmartShippingMethod {
  /// Creates a shipping method.
  const SmartShippingMethod({
    required this.id,
    required this.label,
    required this.price,
    this.currencyCode,
    this.description,
    this.estimatedDelivery,
    this.icon,
    this.isEnabled = true,
  });

  /// Identifies the method.
  final String id;

  /// Name.
  final String label;

  /// Price. Zero is shown as free.
  final num price;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  /// More about the method.
  final String? description;

  /// Expected delivery date.
  final DateTime? estimatedDelivery;

  /// Icon or logo.
  final Widget? icon;

  /// Whether the method can be chosen.
  final bool isEnabled;
}

/// A way to pay, for display.
@immutable
class SmartPaymentMethod {
  /// Creates a payment method.
  const SmartPaymentMethod({
    required this.id,
    required this.label,
    this.description,
    this.icon,
    this.isEnabled = true,
  });

  /// Identifies the method.
  final String id;

  /// Name.
  final String label;

  /// Such as the last digits of a card. Never show a full card number.
  final String? description;

  /// Icon or logo.
  final Widget? icon;

  /// Whether the method can be chosen.
  final bool isEnabled;
}
