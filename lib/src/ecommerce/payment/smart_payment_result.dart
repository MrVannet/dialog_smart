import 'package:flutter/foundation.dart';

/// The outcome of a payment, as reported by the host app.
///
/// The package does not process payments and never assumes that one succeeded.
@immutable
sealed class SmartPaymentResult {
  const SmartPaymentResult();
}

/// The payment is confirmed.
///
/// Create this only after your server or payment provider has confirmed the
/// payment. The success dialog cannot be opened without it.
final class SmartPaymentConfirmed extends SmartPaymentResult {
  /// Creates a confirmation.
  const SmartPaymentConfirmed({
    required this.reference,
    required this.amount,
    this.currencyCode,
    this.paidAt,
    this.methodLabel,
  });

  /// Reference of the payment provider.
  final String reference;

  /// Amount that was paid.
  final num amount;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  /// When it was paid.
  final DateTime? paidAt;

  /// How it was paid, such as "Card ending in 4242".
  final String? methodLabel;
}

/// The payment has been started, but its outcome is not known yet.
final class SmartPaymentPending extends SmartPaymentResult {
  /// Creates a pending result.
  const SmartPaymentPending({this.message, this.reference});

  /// Explanation.
  final String? message;

  /// Reference of the payment provider.
  final String? reference;
}

/// The payment did not succeed.
final class SmartPaymentDeclined extends SmartPaymentResult {
  /// Creates a failure.
  const SmartPaymentDeclined({this.message, this.code});

  /// Explanation for the customer.
  final String? message;

  /// Error code for support.
  final String? code;
}
