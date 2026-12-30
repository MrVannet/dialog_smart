import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../animations/smart_effects.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/utilities/smart_value_builder.dart';
import '../../ecommerce/order/smart_order_timeline.dart';
import '../../ecommerce/order/smart_review_draft.dart';
import '../../ecommerce/product/smart_product_widgets.dart';
import '../../ecommerce/shared/adaptive_popup_frame.dart';
import '../../ecommerce/shared/checkout_popups.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../widgets/smart_action_bar.dart';
import '../../widgets/smart_selectable_tile.dart';
import '../general/smart_dialog_frame.dart';
import '../general/smart_dialog_widget.dart';
import 'smart_checkout_dialogs.dart';

/// Tells that an order was accepted. It says nothing about the payment.
class SmartOrderConfirmationDialog
    extends SmartDialogWidget<SmartOrderNextStep> {
  /// Creates a dialog.
  const SmartOrderConfirmationDialog({
    super.key,
    required this.orderNumber,
    this.title,
    this.message,
    this.estimatedDelivery,
    this.summary,
  });

  /// Number of the order.
  final String orderNumber;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Expected delivery date.
  final DateTime? estimatedDelivery;

  /// Shown at the end, such as a `SmartOrderSummary`.
  final Widget? summary;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<SmartOrderNextStep>(
      icon: const SmartCheckmark(size: 72),
      title: title ?? texts.orderConfirmed,
      message: message,
      actions: [
        SmartPopupAction(
          label: texts.continueShopping,
          kind: SmartActionKind.outlined,
          value: SmartOrderNextStep.continueShopping,
        ),
        SmartPopupAction(
          label: texts.trackOrder,
          value: SmartOrderNextStep.trackOrder,
        ),
      ],
      child: Column(
        spacing: 12,
        children: [
          DetailBox(
            child: Column(
              children: [
                DetailRow(label: texts.orderNumber, value: orderNumber),
                if (estimatedDelivery != null)
                  DetailRow(
                    label: texts.estimatedDelivery,
                    value: SmartFormat.of(context).date(estimatedDelivery!),
                  ),
              ],
            ),
          ),
          ?summary,
        ],
      ),
    );
  }
}

/// Asks why an order is cancelled. The result is the reason, an empty text
/// when no reasons were given, or null when the order is kept.
class SmartOrderCancelDialog extends SmartDialogWidget<String> {
  /// Creates a dialog.
  const SmartOrderCancelDialog({
    super.key,
    this.reasons = const [],
    this.title,
    this.message,
    this.onCancelOrder,
  });

  /// Reasons to choose from. One has to be chosen if there are any.
  final List<String> reasons;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Cancels the order. Return false to keep the dialog open.
  final FutureOr<bool> Function(String reason)? onCancelOrder;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartValueBuilder<String?>(
      initial: null,
      builder: (context, reason, onChanged) => SmartDialogFrame<String>(
        icon: const SmartToneIcon(
          icon: Icons.cancel_outlined,
          tone: SmartTone.error,
        ),
        title: title ?? texts.cancelOrderTitle,
        message: message ?? (reasons.isEmpty ? null : texts.cancelReason),
        isAlert: true,
        actions: [
          SmartPopupAction(
            label: texts.keepOrder,
            kind: SmartActionKind.outlined,
          ),
          SmartPopupAction(
            label: texts.cancelOrder,
            kind: SmartActionKind.danger,
            isEnabled: reasons.isEmpty || reason != null,
            value: reason ?? '',
            onPressed: onCancelOrder == null
                ? null
                : () => onCancelOrder!(reason ?? ''),
          ),
        ],
        child: reasons.isEmpty
            ? null
            : Column(
                children: [
                  for (final item in reasons)
                    SmartSelectableTile(
                      title: item,
                      isSelected: item == reason,
                      onTap: () => onChanged(item),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Shows the progress of an order.
class SmartOrderTrackingDialog extends SmartDialogWidget<void> {
  /// Creates a dialog.
  const SmartOrderTrackingDialog({
    super.key,
    required this.steps,
    this.orderNumber,
    this.estimatedDelivery,
    this.title,
    this.footer,
  });

  /// The steps. The dialog follows their changes.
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
    isSheet: false,
    steps: steps,
    orderNumber: orderNumber,
    estimatedDelivery: estimatedDelivery,
    title: title,
    footer: footer,
  );
}

/// Asks for a rating with a text.
class SmartReviewDialog extends SmartDialogWidget<SmartReviewDraft> {
  /// Creates a dialog.
  const SmartReviewDialog({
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

  /// Sends the review. Return false to keep the dialog open.
  final FutureOr<bool> Function(SmartReviewDraft review)? onSubmit;

  /// Title.
  final String? title;

  @override
  Widget build(BuildContext context) => ReviewPopup(
    isSheet: false,
    productName: productName,
    initial: initial,
    maxLength: maxLength,
    isTextRequired: isTextRequired,
    onSubmit: onSubmit,
    title: title,
  );
}

/// Asks for a rating without a text.
class SmartRatingDialog extends SmartDialogWidget<double> {
  /// Creates a dialog.
  const SmartRatingDialog({
    super.key,
    this.title,
    this.message,
    this.initialRating = 0,
    this.onSubmit,
  });

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Rating to start with.
  final double initialRating;

  /// Sends the rating. Return false to keep the dialog open.
  final FutureOr<bool> Function(double rating)? onSubmit;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartValueBuilder<double>(
      initial: initialRating,
      builder: (context, rating, onChanged) => SmartDialogFrame<double>(
        title: title ?? texts.rateProduct,
        message: message,
        actions: [
          SmartPopupAction(label: texts.notNow, kind: SmartActionKind.outlined),
          SmartPopupAction(
            label: texts.submit,
            isEnabled: rating > 0,
            value: rating,
            onPressed: onSubmit == null ? null : () => onSubmit!(rating),
          ),
        ],
        child: Center(
          child: SmartRatingView.input(
            rating: rating,
            onChanged: onChanged.call,
          ),
        ),
      ),
    );
  }
}

/// Asks to sign in before going on. The result is true when people want to.
class SmartLoginRequiredDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartLoginRequiredDialog({
    super.key,
    this.title,
    this.message,
    this.confirmText,
  });

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Text of the main button.
  final String? confirmText;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<bool>(
      icon: const SmartToneIcon(icon: Icons.person_outline_rounded),
      title: title ?? texts.loginRequired,
      message: message ?? texts.loginRequiredMessage,
      actions: [
        SmartPopupAction(
          label: texts.notNow,
          kind: SmartActionKind.outlined,
          value: false,
        ),
        SmartPopupAction(label: confirmText ?? texts.logIn, value: true),
      ],
    );
  }
}
