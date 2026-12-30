import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../ecommerce/cart/smart_cart_data.dart';
import '../../ecommerce/cart/smart_cart_widgets.dart';
import '../../ecommerce/checkout/smart_checkout_data.dart';
import '../../ecommerce/order/smart_order_timeline.dart';
import '../../ecommerce/order/smart_review_draft.dart';
import '../../ecommerce/shared/checkout_popups.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../widgets/smart_action_bar.dart';
import '../../widgets/smart_states.dart';
import '../general/smart_sheet_frame.dart';
import '../general/smart_sheet_widget.dart';

/// Shows the cart. The result is true when people want to check out.
class SmartCartSheet extends SmartSheetWidget<bool> {
  /// Creates a sheet.
  const SmartCartSheet({
    super.key,
    required this.cart,
    this.onQuantityChanged,
    this.onRemove,
    this.onApplyCoupon,
    this.onRemoveCoupon,
    this.title,
    this.checkoutText,
  });

  /// The cart. The sheet follows its changes.
  final ValueListenable<SmartCartData> cart;

  /// Called with a new quantity. Update [cart] in response.
  final void Function(SmartCartItemData item, int quantity)? onQuantityChanged;

  /// Called to remove an item. Update [cart] in response.
  final ValueChanged<SmartCartItemData>? onRemove;

  /// Checks a coupon code. Return an error text, or null when it was accepted.
  /// The field is hidden without it.
  final FutureOr<String?> Function(String code)? onApplyCoupon;

  /// Called to remove the coupon.
  final VoidCallback? onRemoveCoupon;

  /// Title.
  final String? title;

  /// Text of the main button.
  final String? checkoutText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return ValueListenableBuilder<SmartCartData>(
      valueListenable: cart,
      builder: (context, data, _) {
        final count = data.items.fold(0, (sum, item) => sum + item.quantity);
        final isEmpty = data.items.isEmpty;
        return SmartSheetFrame<bool>(
          title: title ?? texts.cart,
          subtitle: isEmpty ? null : texts.itemCount(count),
          footer: isEmpty || data.lines.isEmpty
              ? null
              : SmartPriceBreakdown(
                  lines: data.lines,
                  currencyCode: data.currencyCode,
                ),
          actions: [
            if (!isEmpty)
              SmartPopupAction(
                label: checkoutText ?? texts.checkout,
                value: true,
              ),
          ],
          child: isEmpty
              ? SmartEmptyState(
                  icon: Icons.shopping_cart_outlined,
                  title: texts.cartEmpty,
                )
              : ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount:
                      data.items.length + (onApplyCoupon == null ? 0 : 1),
                  itemBuilder: (context, index) {
                    if (index == data.items.length) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: SmartCouponInput(
                          onApply: onApplyCoupon!,
                          appliedCode: data.couponCode,
                          onRemove: onRemoveCoupon,
                        ),
                      );
                    }
                    final item = data.items[index];
                    return SmartCartItem(
                      key: ValueKey(item.id),
                      item: item,
                      onQuantityChanged: onQuantityChanged == null
                          ? null
                          : (value) => onQuantityChanged!(item, value),
                      onRemove: onRemove == null ? null : () => onRemove!(item),
                    );
                  },
                ),
        );
      },
    );
  }
}

/// Lets people choose a coupon or enter a code.
class SmartCouponSheet extends SmartSheetWidget<SmartCoupon> {
  /// Creates a sheet.
  const SmartCouponSheet({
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
    isSheet: true,
    coupons: coupons,
    selected: selected,
    onCodeEntered: onCodeEntered,
    title: title,
    confirmText: confirmText,
  );
}

/// Shows an order for a last check. The result is true when it was placed.
class SmartCheckoutSheet extends SmartSheetWidget<bool> {
  /// Creates a sheet.
  const SmartCheckoutSheet({
    super.key,
    required this.checkout,
    this.onChangeAddress,
    this.onChangeShipping,
    this.onChangePayment,
    this.onPlaceOrder,
    this.title,
    this.confirmText,
  });

  /// The order. The sheet follows its changes.
  final ValueListenable<SmartCheckoutData> checkout;

  /// Called to choose another address.
  final VoidCallback? onChangeAddress;

  /// Called to choose another shipping method.
  final VoidCallback? onChangeShipping;

  /// Called to choose another payment method.
  final VoidCallback? onChangePayment;

  /// Places the order. Return false to keep the sheet open.
  final FutureOr<bool> Function()? onPlaceOrder;

  /// Title.
  final String? title;

  /// Text of the main button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) => CheckoutPopup(
    isSheet: true,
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
class SmartPaymentMethodSheet extends SmartSheetWidget<SmartPaymentMethod> {
  /// Creates a sheet.
  const SmartPaymentMethodSheet({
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

  /// Runs before the sheet closes. Return false to keep it open.
  final FutureOr<bool> Function(SmartPaymentMethod method)? onConfirm;

  @override
  Widget build(BuildContext context) => PaymentPopup(
    isSheet: true,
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
class SmartShippingMethodSheet extends SmartSheetWidget<SmartShippingMethod> {
  /// Creates a sheet.
  const SmartShippingMethodSheet({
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
    isSheet: true,
    methods: methods,
    selected: selected,
    title: title,
    confirmText: confirmText,
  );
}

/// Lets people choose a delivery address.
class SmartAddressSheet extends SmartSheetWidget<SmartAddress> {
  /// Creates a sheet.
  const SmartAddressSheet({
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
    isSheet: true,
    addresses: addresses,
    selected: selected,
    onAdd: onAdd,
    onEdit: onEdit,
    title: title,
    confirmText: confirmText,
  );
}

/// Shows the progress of an order.
class SmartOrderTrackingSheet extends SmartSheetWidget<void> {
  /// Creates a sheet.
  const SmartOrderTrackingSheet({
    super.key,
    required this.steps,
    this.orderNumber,
    this.estimatedDelivery,
    this.title,
    this.footer,
  });

  /// The steps. The sheet follows their changes.
  final ValueListenable<List<SmartOrderStep>> steps;

  /// Number of the order.
  final String? orderNumber;

  /// Expected delivery date.
  final DateTime? estimatedDelivery;

  /// Title.
  final String? title;

  /// Shown below the steps, such as a button to contact the courier.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => OrderTrackingPopup(
    isSheet: true,
    steps: steps,
    orderNumber: orderNumber,
    estimatedDelivery: estimatedDelivery,
    title: title,
    footer: footer,
  );
}

/// Asks for a rating with a text.
class SmartReviewSheet extends SmartSheetWidget<SmartReviewDraft> {
  /// Creates a sheet.
  const SmartReviewSheet({
    super.key,
    this.productName,
    this.initial,
    this.maxLength = 1000,
    this.isTextRequired = false,
    this.onSubmit,
    this.title,
  });

  /// What is reviewed.
  final String? productName;

  /// Review to start with.
  final SmartReviewDraft? initial;

  /// Longest text.
  final int maxLength;

  /// Whether a text is needed. A rating always is.
  final bool isTextRequired;

  /// Sends the review. Return false to keep the sheet open.
  final FutureOr<bool> Function(SmartReviewDraft review)? onSubmit;

  /// Title.
  final String? title;

  @override
  Widget build(BuildContext context) => ReviewPopup(
    isSheet: true,
    productName: productName,
    initial: initial,
    maxLength: maxLength,
    isTextRequired: isTextRequired,
    onSubmit: onSubmit,
    title: title,
  );
}
