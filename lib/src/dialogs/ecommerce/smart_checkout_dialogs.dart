import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../animations/smart_effects.dart';
import '../../core/enums/smart_enums.dart';
import '../../ecommerce/cart/smart_cart_data.dart';
import '../../ecommerce/checkout/smart_checkout_data.dart';
import '../../ecommerce/payment/smart_payment_result.dart';
import '../../ecommerce/shared/adaptive_popup_frame.dart';
import '../../ecommerce/shared/checkout_popups.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../widgets/smart_action_bar.dart';
import '../general/smart_dialog_frame.dart';
import '../general/smart_dialog_widget.dart';

/// Lets people choose a coupon or enter a code.
class SmartCouponDialog extends SmartDialogWidget<SmartCoupon> {
  /// Creates a dialog.
  const SmartCouponDialog({
    super.key,
    required this.coupons,
    this.selected,
    this.onCodeEntered,
    this.title,
    this.confirmText,
  });

  /// The coupons.
  final List<SmartCoupon> coupons;

  /// The coupon in use.
  final SmartCoupon? selected;

  /// Checks an entered code. Return an error text, or null when it was
  /// accepted. The field is hidden without it.
  final FutureOr<String?> Function(String code)? onCodeEntered;

  /// Title.
  final String? title;

  /// Text of the main button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) => CouponPopup(
    isSheet: false,
    coupons: coupons,
    selected: selected,
    onCodeEntered: onCodeEntered,
    title: title,
    confirmText: confirmText,
  );
}

/// Shows an order for a last check. The result is true when it was placed.
class SmartCheckoutDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartCheckoutDialog({
    super.key,
    required this.checkout,
    this.onChangeAddress,
    this.onChangeShipping,
    this.onChangePayment,
    this.onPlaceOrder,
    this.title,
    this.confirmText,
  });

  /// The order. The dialog follows its changes.
  final ValueListenable<SmartCheckoutData> checkout;

  /// Called to choose another address.
  final VoidCallback? onChangeAddress;

  /// Called to choose another shipping method.
  final VoidCallback? onChangeShipping;

  /// Called to choose another payment method.
  final VoidCallback? onChangePayment;

  /// Places the order. Return false to keep the dialog open.
  final FutureOr<bool> Function()? onPlaceOrder;

  /// Title.
  final String? title;

  /// Text of the main button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) => CheckoutPopup(
    isSheet: false,
    checkout: checkout,
    onChangeAddress: onChangeAddress,
    onChangeShipping: onChangeShipping,
    onChangePayment: onChangePayment,
    onPlaceOrder: onPlaceOrder,
    title: title,
    confirmText: confirmText,
  );
}

/// Lets people choose how to pay. It does not take a payment.
class SmartPaymentDialog extends SmartDialogWidget<SmartPaymentMethod> {
  /// Creates a dialog.
  const SmartPaymentDialog({
    super.key,
    required this.methods,
    this.selected,
    this.amount,
    this.currencyCode,
    this.title,
    this.confirmText,
    this.onConfirm,
  });

  /// The payment methods.
  final List<SmartPaymentMethod> methods;

  /// The current choice.
  final SmartPaymentMethod? selected;

  /// Amount to pay.
  final num? amount;

  /// ISO 4217 code of the currency.
  final String? currencyCode;

  /// Title.
  final String? title;

  /// Text of the main button.
  final String? confirmText;

  /// Runs before the dialog closes. Return false to keep it open.
  final FutureOr<bool> Function(SmartPaymentMethod method)? onConfirm;

  @override
  Widget build(BuildContext context) => PaymentPopup(
    isSheet: false,
    methods: methods,
    selected: selected,
    amount: amount,
    currencyCode: currencyCode,
    title: title,
    confirmText: confirmText,
    onConfirm: onConfirm,
  );
}

/// Lets people choose how an order is shipped.
class SmartShippingDialog extends SmartDialogWidget<SmartShippingMethod> {
  /// Creates a dialog.
  const SmartShippingDialog({
    super.key,
    required this.methods,
    this.selected,
    this.title,
    this.confirmText,
  });

  /// The shipping methods.
  final List<SmartShippingMethod> methods;

  /// The current choice.
  final SmartShippingMethod? selected;

  /// Title.
  final String? title;

  /// Text of the main button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) => ShippingPopup(
    isSheet: false,
    methods: methods,
    selected: selected,
    title: title,
    confirmText: confirmText,
  );
}

/// Lets people choose a delivery address.
class SmartAddressDialog extends SmartDialogWidget<SmartAddress> {
  /// Creates a dialog.
  const SmartAddressDialog({
    super.key,
    required this.addresses,
    this.selected,
    this.onAdd,
    this.onEdit,
    this.title,
    this.confirmText,
  });

  /// The addresses.
  final List<SmartAddress> addresses;

  /// The current choice. The default address when null.
  final SmartAddress? selected;

  /// Called to add an address. The button is hidden without it.
  final VoidCallback? onAdd;

  /// Called to change an address. The buttons are hidden without it.
  final ValueChanged<SmartAddress>? onEdit;

  /// Title.
  final String? title;

  /// Text of the main button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) => AddressPopup(
    isSheet: false,
    addresses: addresses,
    selected: selected,
    onAdd: onAdd,
    onEdit: onEdit,
    title: title,
    confirmText: confirmText,
  );
}

/// What people want to do after an order is done.
enum SmartOrderNextStep {
  /// Follow the order.
  trackOrder,

  /// Go on shopping.
  continueShopping,
}

/// Tells that a payment succeeded.
///
/// It needs a [SmartPaymentConfirmed], which the app creates only after its
/// server or payment provider has confirmed the payment. If the outcome can be
/// anything, use `SmartDialog.paymentResult`.
class SmartPaymentSuccessDialog extends SmartDialogWidget<SmartOrderNextStep> {
  /// Creates a dialog.
  const SmartPaymentSuccessDialog({
    super.key,
    required this.confirmation,
    this.title,
    this.message,
    this.showTrackOrder = true,
    this.notice,
  });

  /// Proof of the payment.
  final SmartPaymentConfirmed confirmation;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Whether tracking the order is offered.
  final bool showTrackOrder;

  /// Shown at the end, such as a label for test payments.
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    return SmartDialogFrame<SmartOrderNextStep>(
      icon: const SmartCheckmark(size: 72),
      title: title ?? texts.paymentSuccess,
      message: message,
      actions: [
        if (showTrackOrder)
          SmartPopupAction(
            label: texts.trackOrder,
            kind: SmartActionKind.outlined,
            value: SmartOrderNextStep.trackOrder,
          ),
        SmartPopupAction(
          label: texts.continueShopping,
          value: SmartOrderNextStep.continueShopping,
        ),
      ],
      child: Column(
        spacing: 12,
        children: [
          DetailBox(
            child: Column(
              children: [
                DetailRow(
                  label: texts.amountPaid,
                  value: format.price(
                    confirmation.amount,
                    confirmation.currencyCode,
                  ),
                ),
                if (confirmation.methodLabel != null)
                  DetailRow(
                    label: texts.paymentMethod,
                    value: confirmation.methodLabel!,
                  ),
                DetailRow(
                  label: texts.reference,
                  value: confirmation.reference,
                ),
                if (confirmation.paidAt != null)
                  DetailRow(
                    label: texts.date,
                    value: format.dateTime(confirmation.paidAt!),
                  ),
              ],
            ),
          ),
          ?notice,
        ],
      ),
    );
  }
}

/// What to do after a payment failed.
enum SmartPaymentFailedAction {
  /// Try again.
  retry,

  /// Choose another payment method.
  changeMethod,
}

/// Tells that a payment did not succeed.
class SmartPaymentFailedDialog
    extends SmartDialogWidget<SmartPaymentFailedAction> {
  /// Creates a dialog.
  const SmartPaymentFailedDialog({
    super.key,
    this.failure = const SmartPaymentDeclined(),
    this.title,
    this.showChangeMethod = true,
  });

  /// What went wrong.
  final SmartPaymentDeclined failure;

  /// Title.
  final String? title;

  /// Whether choosing another payment method is offered.
  final bool showChangeMethod;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<SmartPaymentFailedAction>(
      icon: const SmartToneIcon(
        icon: Icons.credit_card_off_rounded,
        tone: SmartTone.error,
      ),
      title: title ?? texts.paymentFailed,
      message: failure.message,
      isAlert: true,
      showClose: true,
      actions: [
        if (showChangeMethod)
          SmartPopupAction(
            label: texts.changePaymentMethod,
            kind: SmartActionKind.outlined,
            value: SmartPaymentFailedAction.changeMethod,
          ),
        SmartPopupAction(
          label: texts.retry,
          value: SmartPaymentFailedAction.retry,
        ),
      ],
      child: failure.code == null
          ? null
          : DetailBox(
              child: DetailRow(label: texts.reference, value: failure.code!),
            ),
    );
  }
}
