// Internal: not exported by the package.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/enums/smart_enums.dart';
import '../../core/utilities/smart_value_builder.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import '../../widgets/smart_action_button.dart';
import '../../widgets/smart_selectable_tile.dart';
import '../../widgets/smart_text_field.dart';
import '../cart/smart_cart_data.dart';
import '../cart/smart_cart_widgets.dart';
import '../checkout/smart_checkout_data.dart';
import '../order/smart_order_timeline.dart';
import '../order/smart_review_draft.dart';
import '../payment/smart_payment_method_tile.dart';
import '../product/smart_product_widgets.dart';
import '../shipping/smart_shipping_widgets.dart';
import 'adaptive_popup_frame.dart';

class PaymentPopup extends StatelessWidget {
  const PaymentPopup({
    super.key,
    required this.isSheet,
    required this.methods,
    this.selected,
    this.amount,
    this.currencyCode,
    this.title,
    this.confirmText,
    this.onConfirm,
  });

  final bool isSheet;
  final List<SmartPaymentMethod> methods;
  final SmartPaymentMethod? selected;
  final num? amount;
  final String? currencyCode;
  final String? title;
  final String? confirmText;
  final FutureOr<bool> Function(SmartPaymentMethod method)? onConfirm;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return ChoicePopup<SmartPaymentMethod>(
      isSheet: isSheet,
      title: title ?? texts.paymentMethod,
      items: methods,
      selected: selected,
      isEnabled: (method) => method.isEnabled,
      confirmText: confirmText ?? texts.continueText,
      onConfirm: onConfirm,
      footer: amount == null
          ? null
          : DetailRow(
              label: texts.total,
              value: SmartFormat.of(context).price(amount!, currencyCode),
            ),
      tileBuilder: (method, isSelected, onTap) => SmartPaymentMethodTile(
        method: method,
        isSelected: isSelected,
        onTap: onTap,
      ),
    );
  }
}

class ShippingPopup extends StatelessWidget {
  const ShippingPopup({
    super.key,
    required this.isSheet,
    required this.methods,
    this.selected,
    this.title,
    this.confirmText,
  });

  final bool isSheet;
  final List<SmartShippingMethod> methods;
  final SmartShippingMethod? selected;
  final String? title;
  final String? confirmText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return ChoicePopup<SmartShippingMethod>(
      isSheet: isSheet,
      title: title ?? texts.shippingMethod,
      items: methods,
      selected: selected,
      isEnabled: (method) => method.isEnabled,
      confirmText: confirmText ?? texts.confirm,
      tileBuilder: (method, isSelected, onTap) => SmartShippingMethodTile(
        method: method,
        isSelected: isSelected,
        onTap: onTap,
      ),
    );
  }
}

class AddressPopup extends StatelessWidget {
  const AddressPopup({
    super.key,
    required this.isSheet,
    required this.addresses,
    this.selected,
    this.onAdd,
    this.onEdit,
    this.title,
    this.confirmText,
  });

  final bool isSheet;
  final List<SmartAddress> addresses;
  final SmartAddress? selected;
  final VoidCallback? onAdd;
  final ValueChanged<SmartAddress>? onEdit;
  final String? title;
  final String? confirmText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return ChoicePopup<SmartAddress>(
      isSheet: isSheet,
      title: title ?? texts.shippingAddress,
      items: addresses,
      selected:
          selected ??
          addresses.where((address) => address.isDefault).firstOrNull,
      isEnabled: (_) => true,
      confirmText: confirmText ?? texts.confirm,
      footer: onAdd == null
          ? null
          : SmartActionButton(
              label: texts.addAddress,
              kind: SmartActionKind.text,
              icon: const Icon(Icons.add_rounded),
              onPressed: onAdd,
            ),
      tileBuilder: (address, isSelected, onTap) => SmartAddressCard(
        address: address,
        isSelected: isSelected,
        onTap: onTap,
        onEdit: onEdit == null ? null : () => onEdit!(address),
      ),
    );
  }
}

class CouponPopup extends StatelessWidget {
  const CouponPopup({
    super.key,
    required this.isSheet,
    required this.coupons,
    this.selected,
    this.onCodeEntered,
    this.title,
    this.confirmText,
  });

  final bool isSheet;
  final List<SmartCoupon> coupons;
  final SmartCoupon? selected;
  final FutureOr<String?> Function(String code)? onCodeEntered;
  final String? title;
  final String? confirmText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    return ChoicePopup<SmartCoupon>(
      isSheet: isSheet,
      title: title ?? texts.coupons,
      items: coupons,
      selected: selected,
      isEnabled: (coupon) => coupon.isEnabled,
      confirmText: confirmText ?? texts.apply,
      header: onCodeEntered == null
          ? null
          : SmartCouponInput(onApply: onCodeEntered!),
      tileBuilder: (coupon, isSelected, onTap) => SmartSelectableTile(
        title: coupon.title,
        leading: const Icon(Icons.local_offer_outlined),
        subtitle: Text(
          [
            coupon.code,
            ?coupon.description,
            if (coupon.expiresAt != null)
              '${texts.endsIn}: ${format.date(coupon.expiresAt!)}',
          ].join('\n'),
        ),
        isSelected: isSelected,
        isOutlined: true,
        onTap: coupon.isEnabled ? onTap : null,
      ),
    );
  }
}

class CheckoutPopup extends StatelessWidget {
  const CheckoutPopup({
    super.key,
    required this.isSheet,
    required this.checkout,
    this.onChangeAddress,
    this.onChangeShipping,
    this.onChangePayment,
    this.onPlaceOrder,
    this.title,
    this.confirmText,
  });

  final bool isSheet;
  final ValueListenable<SmartCheckoutData> checkout;
  final VoidCallback? onChangeAddress;
  final VoidCallback? onChangeShipping;
  final VoidCallback? onChangePayment;
  final FutureOr<bool> Function()? onPlaceOrder;
  final String? title;
  final String? confirmText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    final gap = SmartPopupTheme.raw(context).spacing;
    Widget section(
      IconData icon,
      String label,
      String? value,
      VoidCallback? f,
    ) => f == null
        ? DetailRow(label: label, value: value ?? '–')
        : SmartSelectableTile(
            title: label,
            subtitle: Text(value ?? '–'),
            leading: Icon(icon),
            trailing: const Icon(Icons.chevron_right_rounded, size: 22),
            showMark: false,
            isSelected: false,
            isOutlined: true,
            onTap: f,
          );
    return ValueListenableBuilder<SmartCheckoutData>(
      valueListenable: checkout,
      builder: (context, data, _) => AdaptivePopupFrame<bool>(
        isSheet: isSheet,
        title: title ?? texts.checkout,
        maxWidth: 480,
        actions: [
          SmartPopupAction(
            label: confirmText ?? texts.placeOrder,
            isEnabled: data.canPlaceOrder,
            value: true,
            onPressed: onPlaceOrder,
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap.sm,
          children: [
            if (data.address != null || onChangeAddress != null)
              section(
                Icons.location_on_outlined,
                texts.shippingAddress,
                data.address?.address,
                onChangeAddress,
              ),
            if (data.shippingMethod != null || onChangeShipping != null)
              section(
                Icons.local_shipping_outlined,
                texts.shippingMethod,
                data.shippingMethod?.label,
                onChangeShipping,
              ),
            if (data.paymentMethod != null || onChangePayment != null)
              section(
                Icons.credit_card_rounded,
                texts.paymentMethod,
                data.paymentMethod?.label,
                onChangePayment,
              ),
            SmartOrderSummary(
              items: data.cart.items,
              lines: data.cart.lines,
              currencyCode: data.cart.currencyCode,
            ),
          ],
        ),
      ),
    );
  }
}

class OrderTrackingPopup extends StatelessWidget {
  const OrderTrackingPopup({
    super.key,
    required this.isSheet,
    required this.steps,
    this.orderNumber,
    this.estimatedDelivery,
    this.title,
    this.footer,
  });

  final bool isSheet;
  final ValueListenable<List<SmartOrderStep>> steps;
  final String? orderNumber;
  final DateTime? estimatedDelivery;
  final String? title;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    final gap = SmartPopupTheme.raw(context).spacing;
    return AdaptivePopupFrame<void>(
      isSheet: isSheet,
      title: title ?? texts.orderTracking,
      footer: footer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap.lg,
        children: [
          if (orderNumber != null || estimatedDelivery != null)
            DetailBox(
              child: Column(
                children: [
                  if (orderNumber != null)
                    DetailRow(label: texts.orderNumber, value: orderNumber!),
                  if (estimatedDelivery != null)
                    DetailRow(
                      label: texts.estimatedDelivery,
                      value: SmartFormat.of(context).date(estimatedDelivery!),
                    ),
                ],
              ),
            ),
          ValueListenableBuilder<List<SmartOrderStep>>(
            valueListenable: steps,
            builder: (context, value, _) => SmartOrderTimeline(steps: value),
          ),
        ],
      ),
    );
  }
}

class ReviewPopup extends StatefulWidget {
  const ReviewPopup({
    super.key,
    required this.isSheet,
    this.productName,
    this.initial,
    this.maxLength = 1000,
    this.isTextRequired = false,
    this.onSubmit,
    this.title,
  });

  final bool isSheet;
  final String? productName;
  final SmartReviewDraft? initial;
  final int maxLength;
  final bool isTextRequired;
  final FutureOr<bool> Function(SmartReviewDraft review)? onSubmit;
  final String? title;

  @override
  State<ReviewPopup> createState() => _ReviewPopupState();
}

class _ReviewPopupState extends State<ReviewPopup> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial?.text,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartValueBuilder<double>(
      initial: widget.initial?.rating ?? 0,
      builder: (context, rating, onChanged) => ListenableBuilder(
        listenable: _text,
        builder: (context, _) {
          SmartReviewDraft draft() =>
              SmartReviewDraft(rating: rating, text: _text.text.trim());
          return AdaptivePopupFrame<SmartReviewDraft>(
            isSheet: widget.isSheet,
            title: widget.title ?? texts.writeReview,
            message: widget.productName,
            actions: [
              SmartPopupAction(
                label: texts.submit,
                isEnabled:
                    rating > 0 &&
                    (!widget.isTextRequired || _text.text.trim().isNotEmpty),
                resolve: draft,
                onPressed: widget.onSubmit == null
                    ? null
                    : () => widget.onSubmit!(draft()),
              ),
            ],
            child: Column(
              spacing: SmartPopupTheme.raw(context).spacing.lg,
              children: [
                SmartRatingView.input(
                  rating: rating,
                  onChanged: onChanged.call,
                ),
                SmartTextField(
                  controller: _text,
                  hint: texts.reviewHint,
                  maxLines: 4,
                  maxLength: widget.maxLength,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
