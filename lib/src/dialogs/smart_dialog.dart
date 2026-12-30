import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../animations/smart_animation.dart';
import '../core/enums/smart_enums.dart';
import '../core/presentation/smart_popup.dart';
import '../dynamic_data/builders/smart_data_builder.dart';
import '../ecommerce/payment/smart_payment_result.dart';
import '../localization/smart_dialog_localizations.dart';
import '../styles/smart_popup_style.dart';
import '../widgets/smart_action_bar.dart';
import 'ecommerce/smart_checkout_dialogs.dart';
import 'feedback/smart_feedback_dialogs.dart';
import 'feedback/smart_floating_dialog.dart';
import 'general/smart_dialog_frame.dart';
import 'general/smart_dialog_options.dart';
import 'general/smart_dialog_widget.dart';
import 'general/smart_general_dialogs.dart';

/// Opens dialogs.
///
/// Every method takes [SmartDialogOptions] for the less common settings.
/// `style` and `animation` are shortcuts and win over the options. Dialogs
/// without a method here, such as the e-commerce ones, are widgets with an
/// `open` method:
///
/// ```dart
/// final quantity = await const SmartQuantityDialog(max: 5).open(context);
/// ```
abstract final class SmartDialog {
  static SmartDialogOptions _options(
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options, {
    bool? barrierDismissible,
    SmartDialogLayout? layout,
  }) => SmartDialogOptions(
    style: style,
    animation: animation,
    barrierDismissible: barrierDismissible,
    layout: layout,
  ).merge(options);

  /// Shows a message with any actions. A single OK button by default.
  static Future<T?> show<T extends Object?>(
    BuildContext context, {
    String? title,
    String? message,
    Widget? icon,
    Widget? content,
    List<SmartPopupAction<T>>? actions,
    bool showClose = false,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    bool? barrierDismissible,
    SmartDialogOptions? options,
  }) =>
      SmartAlertDialog<T>(
        icon: icon,
        title: title,
        message: message,
        content: content,
        actions: actions,
        showClose: showClose,
      ).open(
        context,
        _options(
          style,
          animation,
          options,
          barrierDismissible: barrierDismissible,
        ),
      );

  /// Asks a yes-or-no question. True only when confirmed, so that a dismissed
  /// dialog counts as no.
  static Future<bool> confirm(
    BuildContext context, {
    String? title,
    String? message,
    Widget? icon,
    String? confirmText,
    String? cancelText,
    bool isDestructive = false,
    FutureOr<bool> Function()? onConfirm,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) async =>
      await SmartConfirmDialog(
        icon: icon,
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        isDestructive: isDestructive,
        onConfirm: onConfirm,
      ).open(context, _options(style, animation, options)) ??
      false;

  /// Reports a success. True when the button was pressed.
  static Future<bool?> success(
    BuildContext context, {
    String? title,
    String? message,
    String? confirmText,
    String? cancelText,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartSuccessDialog(
    title: title,
    message: message,
    confirmText: confirmText,
    cancelText: cancelText,
  ).open(context, _options(style, animation, options));

  /// Reports an error. True when the main button was pressed.
  static Future<bool?> error(
    BuildContext context, {
    String? title,
    String? message,
    String? confirmText,
    String? cancelText,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartErrorDialog(
    title: title,
    message: message,
    confirmText: confirmText,
    cancelText: cancelText,
  ).open(context, _options(style, animation, options));

  /// Warns about something. True when the main button was pressed.
  static Future<bool?> warning(
    BuildContext context, {
    String? title,
    String? message,
    String? confirmText,
    String? cancelText,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartWarningDialog(
    title: title,
    message: message,
    confirmText: confirmText,
    cancelText: cancelText,
  ).open(context, _options(style, animation, options));

  /// Informs about something. True when the main button was pressed.
  static Future<bool?> info(
    BuildContext context, {
    String? title,
    String? message,
    String? confirmText,
    String? cancelText,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartInfoDialog(
    title: title,
    message: message,
    confirmText: confirmText,
    cancelText: cancelText,
  ).open(context, _options(style, animation, options));

  /// Shows a message with a badge on the top edge and round, coloured buttons.
  /// True when the main button was pressed.
  static Future<bool?> badge(
    BuildContext context, {
    SmartTone tone = SmartTone.warning,
    String? title,
    String? message,
    Widget? icon,
    Color? badgeColor,
    String? confirmText,
    String? cancelText,
    FutureOr<bool> Function()? onConfirm,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartBadgeDialog(
    tone: tone,
    title: title,
    message: message,
    icon: icon,
    badgeColor: badgeColor,
    confirmText: confirmText,
    cancelText: cancelText,
    onConfirm: onConfirm,
  ).open(context, _options(style, animation, options));

  /// Shows a message below a coloured header with an animated icon.
  /// True when the main button was pressed.
  static Future<bool?> header(
    BuildContext context, {
    SmartTone tone = SmartTone.success,
    String? title,
    String? message,
    Widget? icon,
    Color? headerColor,
    String? confirmText,
    String? cancelText,
    FutureOr<bool> Function()? onConfirm,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartHeaderDialog(
    tone: tone,
    title: title,
    message: message,
    icon: icon,
    headerColor: headerColor,
    confirmText: confirmText,
    cancelText: cancelText,
    onConfirm: onConfirm,
  ).open(context, _options(style, animation, options));

  /// Shows a message that floats over the page and closes itself after
  /// [duration]. True when it was tapped.
  ///
  /// People can go on using the page. Needs no `await`.
  static Future<bool?> floating(
    BuildContext context, {
    SmartTone tone = SmartTone.info,
    String? title,
    String? message,
    Widget? icon,
    Color? color,
    Duration? duration = SmartFloatingDialog.defaultDuration,
    SmartFloatingPosition position = SmartFloatingPosition.top,
    bool showClose = true,
    VoidCallback? onTap,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartFloatingDialog(
    tone: tone,
    title: title,
    message: message,
    icon: icon,
    color: color,
    duration: duration,
    position: position,
    showClose: showClose,
    onTap: onTap,
  ).open(context, _options(style, animation, options));

  /// Asks for a line of text. Null when cancelled.
  static Future<String?> input(
    BuildContext context, {
    String? title,
    String? message,
    String initialValue = '',
    String? label,
    String? hint,
    String? Function(String value)? validator,
    FutureOr<bool> Function(String value)? onSubmit,
    String? confirmText,
    TextInputType? keyboardType,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartInputDialog(
    title: title,
    message: message,
    initialValue: initialValue,
    label: label,
    hint: hint,
    validator: validator,
    onSubmit: onSubmit,
    confirmText: confirmText,
    keyboardType: keyboardType,
  ).open(context, _options(style, animation, options));

  /// Shows a loading dialog and returns a controller to close it.
  static SmartPopupController<void> loading(
    BuildContext context, {
    String? message,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) =>
      SmartLoadingDialog(message: message)
          .present(context, _options(style, animation, options));

  /// Shows a loading dialog while [task] runs, and returns its result.
  ///
  /// Errors are passed on after the dialog has closed.
  static Future<T> whileLoading<T>(
    BuildContext context,
    Future<T> Function() task, {
    String? message,
    SmartPopupStyle? style,
    SmartDialogOptions? options,
  }) async {
    final controller = loading(
      context,
      message: message,
      style: style,
      options: options,
    );
    try {
      return await task();
    } finally {
      controller.close();
    }
  }

  /// Shows a progress dialog and returns a controller to close it.
  static SmartPopupController<void> progress(
    BuildContext context, {
    required ValueListenable<double?> progress,
    String? title,
    String? message,
    VoidCallback? onCancel,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => SmartProgressDialog(
    progress: progress,
    title: title,
    message: message,
    onCancel: onCancel,
  ).present(context, _options(style, animation, options));

  /// Shows an object you already have.
  static Future<Object?> showData<D>(
    BuildContext context, {
    required D data,
    required SmartContentBuilder<D> builder,
    String? title,
    bool scrollable = true,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => _ContentDialog(
    title: title,
    scrollable: scrollable,
    builder: (context) => builder(context, data),
  ).open(context, _options(style, animation, options));

  /// Opens at once and shows the data when [fetch] completes.
  ///
  /// [fetch] runs once, and again when people try again after an error. For
  /// a typed result, put a [SmartAsyncView] in the content of [show].
  static Future<Object?> async<D>(
    BuildContext context, {
    required Future<D> Function() fetch,
    required SmartContentBuilder<D> builder,
    WidgetBuilder? loadingBuilder,
    WidgetBuilder? emptyBuilder,
    SmartErrorBuilder? errorBuilder,
    String? title,
    bool scrollable = true,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => _ContentDialog(
    title: title,
    scrollable: scrollable,
    builder: (_) => SmartAsyncView<D>.future(
      fetch: fetch,
      builder: builder,
      builders: SmartStateBuilders(
        loading: loadingBuilder,
        empty: emptyBuilder,
        error: errorBuilder,
      ),
    ),
  ).open(context, _options(style, animation, options));

  /// Shows the latest value of [stream] until the dialog closes.
  ///
  /// Give [resubscribe] to offer a retry button after an error; an ordinary
  /// stream cannot be listened to twice.
  static Future<Object?> stream<D>(
    BuildContext context, {
    required Stream<D> stream,
    required SmartContentBuilder<D> builder,
    Stream<D> Function()? resubscribe,
    D? initialData,
    WidgetBuilder? loadingBuilder,
    WidgetBuilder? emptyBuilder,
    SmartErrorBuilder? errorBuilder,
    String? title,
    bool scrollable = true,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => _ContentDialog(
    title: title,
    scrollable: scrollable,
    builder: (_) => SmartAsyncView<D>.stream(
      stream: stream,
      resubscribe: resubscribe,
      initialData: initialData,
      builder: builder,
      builders: SmartStateBuilders(
        loading: loadingBuilder,
        empty: emptyBuilder,
        error: errorBuilder,
      ),
    ),
  ).open(context, _options(style, animation, options));

  /// Rebuilds the content when [listenable], such as a [ValueNotifier] or
  /// [ChangeNotifier], changes.
  static Future<Object?> listenable<L extends Listenable>(
    BuildContext context, {
    required L listenable,
    required SmartContentBuilder<L> builder,
    String? title,
    bool scrollable = true,
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) => _ContentDialog(
    title: title,
    scrollable: scrollable,
    builder: (context) => ListenableBuilder(
      listenable: listenable,
      builder: (context, _) => builder(context, listenable),
    ),
  ).open(context, _options(style, animation, options));

  /// Shows the dialog that fits the outcome of a payment.
  ///
  /// The success dialog only appears for a [SmartPaymentConfirmed]. A pending
  /// payment is shown as pending.
  static Future<SmartPaymentNextStep?> paymentResult(
    BuildContext context,
    SmartPaymentResult result, {
    SmartPopupStyle? style,
    SmartAnimation? animation,
    SmartDialogOptions? options,
  }) async {
    final merged = _options(style, animation, options);
    switch (result) {
      case SmartPaymentConfirmed():
        final next = await SmartPaymentSuccessDialog(confirmation: result)
            .open(context, merged);
        return switch (next) {
          SmartOrderNextStep.trackOrder => SmartPaymentNextStep.trackOrder,
          SmartOrderNextStep.continueShopping =>
            SmartPaymentNextStep.continueShopping,
          null => null,
        };
      case SmartPaymentPending():
        final texts = SmartDialogLocalizations.of(context);
        await SmartInfoDialog(
          title: texts.paymentPending,
          message: result.message ?? texts.paymentPendingMessage,
        ).open(context, merged);
        return null;
      case SmartPaymentDeclined():
        final next = await SmartPaymentFailedDialog(failure: result)
            .open(context, merged);
        return switch (next) {
          SmartPaymentFailedAction.retry => SmartPaymentNextStep.retry,
          SmartPaymentFailedAction.changeMethod =>
            SmartPaymentNextStep.changeMethod,
          null => null,
        };
    }
  }
}

/// Shows the content of [SmartDialog.showData], [SmartDialog.async],
/// [SmartDialog.stream] and [SmartDialog.listenable].
class _ContentDialog extends SmartDialogWidget<Object?> {
  const _ContentDialog({
    this.title,
    required this.scrollable,
    required this.builder,
  });

  final String? title;
  final bool scrollable;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => SmartDialogFrame<Object?>(
    title: title,
    scrollable: scrollable,
    textAlign: TextAlign.start,
    child: Builder(builder: builder),
  );
}

/// What people want to do after [SmartDialog.paymentResult].
enum SmartPaymentNextStep {
  /// Follow the order. After a confirmed payment.
  trackOrder,

  /// Go on shopping. After a confirmed payment.
  continueShopping,

  /// Try again. After a declined payment.
  retry,

  /// Choose another payment method. After a declined payment.
  changeMethod,
}
