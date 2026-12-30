import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../accessibility/smart_accessibility.dart';
import '../../animations/smart_effects.dart';
import '../../core/enums/smart_enums.dart';
import '../../design_tokens/smart_tokens.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../styles/ios/ios_styles.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import '../general/smart_dialog_frame.dart';
import '../general/smart_dialog_options.dart';
import '../general/smart_dialog_widget.dart';

/// Base of the dialogs that report something.
///
/// The result is true for the confirm button, false for the cancel button and
/// null when dismissed.
abstract class SmartFeedbackDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartFeedbackDialog({
    super.key,
    this.icon,
    this.title,
    this.message,
    this.content,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
  });

  /// Replaces the default icon.
  final Widget? icon;

  /// Title. A general text by default.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Custom content below the text.
  final Widget? content;

  /// Text of the confirm button. OK by default.
  final String? confirmText;

  /// Text of the cancel button. Without it there is only one button.
  final String? cancelText;

  /// Runs before the dialog closes. Return false to keep it open.
  final FutureOr<bool> Function()? onConfirm;

  /// The icon used when [icon] is null.
  @protected
  Widget buildIcon(BuildContext context);

  /// The title used when [title] is null.
  @protected
  String defaultTitle(SmartDialogLocalizations texts);

  /// Whether the dialog interrupts.
  @protected
  bool get isAlert => false;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<bool>(
      icon: icon ?? buildIcon(context),
      title: title ?? defaultTitle(texts),
      message: message,
      isAlert: isAlert,
      actions: [
        if (cancelText != null)
          SmartPopupAction(
            label: cancelText!,
            kind: SmartActionKind.outlined,
            value: false,
          ),
        SmartPopupAction(
          label: confirmText ?? texts.ok,
          value: true,
          onPressed: onConfirm,
        ),
      ],
      child: content,
    );
  }
}

/// Reports a success with an animated checkmark.
class SmartSuccessDialog extends SmartFeedbackDialog {
  /// Creates a dialog.
  const SmartSuccessDialog({
    super.key,
    super.icon,
    super.title,
    super.message,
    super.content,
    super.confirmText,
    super.cancelText,
    super.onConfirm,
  });

  @override
  Widget buildIcon(BuildContext context) => const SmartCheckmark(size: 72);

  @override
  String defaultTitle(SmartDialogLocalizations texts) => texts.success;
}

/// Reports an error.
class SmartErrorDialog extends SmartFeedbackDialog {
  /// Creates a dialog.
  const SmartErrorDialog({
    super.key,
    super.icon,
    super.title,
    super.message,
    super.content,
    super.confirmText,
    super.cancelText,
    super.onConfirm,
  });

  @override
  Widget buildIcon(BuildContext context) => const SmartToneIcon(
    icon: Icons.priority_high_rounded,
    tone: SmartTone.error,
  );

  @override
  String defaultTitle(SmartDialogLocalizations texts) => texts.error;

  @override
  bool get isAlert => true;
}

/// Warns about something.
class SmartWarningDialog extends SmartFeedbackDialog {
  /// Creates a dialog.
  const SmartWarningDialog({
    super.key,
    super.icon,
    super.title,
    super.message,
    super.content,
    super.confirmText,
    super.cancelText,
    super.onConfirm,
  });

  @override
  Widget buildIcon(BuildContext context) => const SmartToneIcon(
    icon: Icons.warning_amber_rounded,
    tone: SmartTone.warning,
  );

  @override
  String defaultTitle(SmartDialogLocalizations texts) => texts.warning;

  @override
  bool get isAlert => true;
}

/// Informs about something.
class SmartInfoDialog extends SmartFeedbackDialog {
  /// Creates a dialog.
  const SmartInfoDialog({
    super.key,
    super.icon,
    super.title,
    super.message,
    super.content,
    super.confirmText,
    super.cancelText,
    super.onConfirm,
  });

  @override
  Widget buildIcon(BuildContext context) => const SmartToneIcon(
    icon: Icons.info_outline_rounded,
    tone: SmartTone.info,
  );

  @override
  String defaultTitle(SmartDialogLocalizations texts) => texts.info;
}

/// Base of the dialogs with a bright colour and pill-shaped buttons.
abstract class _SmartToneDialog extends SmartFeedbackDialog {
  const _SmartToneDialog({
    super.key,
    required this.tone,
    required this.confirmKind,
    required this.cancelKind,
    super.icon,
    super.title,
    super.message,
    super.content,
    super.confirmText,
    super.cancelText,
    super.onConfirm,
  });

  /// The meaning, which decides the colour, icon and general title.
  final SmartTone tone;

  /// Look of the confirm button.
  final SmartActionKind confirmKind;

  /// Look of the cancel button.
  final SmartActionKind cancelKind;

  /// Colour that replaces the one of [tone].
  Color? get _color;

  @override
  Widget buildIcon(BuildContext context) => Icon(switch (tone) {
    SmartTone.neutral => Icons.notifications_rounded,
    SmartTone.info => Icons.info_rounded,
    SmartTone.success => Icons.check_rounded,
    SmartTone.warning => Icons.priority_high_rounded,
    SmartTone.error => Icons.close_rounded,
  });

  @override
  String defaultTitle(SmartDialogLocalizations texts) => switch (tone) {
    SmartTone.neutral || SmartTone.info => texts.info,
    SmartTone.success => texts.success,
    SmartTone.warning => texts.warning,
    SmartTone.error => texts.error,
  };

  @override
  bool get isAlert => tone == SmartTone.warning || tone == SmartTone.error;

  /// Brighter than the theme, whose colours suit text. The coloured parts are
  /// decoration: the title says the same.
  Color _background(BuildContext context) =>
      _color ??
      switch (tone) {
        SmartTone.neutral => Theme.of(context).colorScheme.primary,
        SmartTone.info => const Color(0xFF3B82F6),
        SmartTone.success => const Color(0xFF22C55E),
        SmartTone.warning => const Color(0xFFFBAF1C),
        SmartTone.error => const Color(0xFFEF4444),
      };

  Color _foreground(BuildContext context) =>
      tone == SmartTone.neutral && _color == null
      ? Theme.of(context).colorScheme.onPrimary
      : Colors.white;

  Widget _buildFrame(BuildContext context, {Widget? badge, Widget? header}) {
    final texts = SmartDialogLocalizations.of(context);
    final theme = SmartPopupTheme.raw(context);
    return SmartPopupScope(
      theme: theme.copyWith(
        radius: SmartRadiusTokens(
          sm: theme.radius.sm,
          md: theme.radius.md,
          lg: theme.radius.lg,
          popup: theme.radius.popup,
          button: 100,
        ),
      ),
      style: SmartPopupScope.maybeOf(context)?.style,
      child: SmartDialogFrame<bool>(
        badge: badge,
        header: header,
        title: title ?? defaultTitle(texts),
        message: message,
        isAlert: isAlert,
        actions: [
          if (cancelText != null)
            SmartPopupAction(
              label: cancelText!,
              kind: cancelKind,
              value: false,
            ),
          SmartPopupAction(
            label: confirmText ?? texts.ok,
            kind: confirmKind,
            value: true,
            onPressed: onConfirm,
          ),
        ],
        child: content,
      ),
    );
  }
}

/// A message with a bright badge on its top edge and round, coloured buttons.
///
/// ```dart
/// final confirmed = await const SmartBadgeDialog(
///   title: 'Leave without saving?',
///   message: 'Your changes will be lost.',
///   cancelText: 'Cancel',
/// ).open(context);
/// ```
class SmartBadgeDialog extends _SmartToneDialog {
  /// Creates a dialog.
  const SmartBadgeDialog({
    super.key,
    super.tone = SmartTone.warning,
    this.badgeColor,
    super.confirmKind = SmartActionKind.success,
    super.cancelKind = SmartActionKind.danger,
    super.icon,
    super.title,
    super.message,
    super.content,
    super.confirmText,
    super.cancelText,
    super.onConfirm,
  });

  /// Colour of the badge, if it should not follow [tone].
  final Color? badgeColor;

  @override
  Color? get _color => badgeColor;

  @override
  Widget build(BuildContext context) => _buildFrame(
    context,
    badge: ExcludeSemantics(
      child: Builder(
        builder: (context) => DecoratedBox(
          decoration: BoxDecoration(
            color: _background(context),
            shape: BoxShape.circle,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: _foreground(context), size: 48),
            child: Center(child: icon ?? buildIcon(context)),
          ),
        ),
      ),
    ),
  );
}

/// A message below a coloured header with an animated icon.
///
/// ```dart
/// final leave = await const SmartHeaderDialog(
///   title: 'Are you sure?',
///   message: 'Do you want to log out?',
///   confirmText: 'Yes',
///   cancelText: 'No',
/// ).open(context);
/// ```
class SmartHeaderDialog extends _SmartToneDialog {
  /// Creates a dialog.
  const SmartHeaderDialog({
    super.key,
    super.tone = SmartTone.success,
    this.headerColor,
    this.headerHeight = 148,
    super.confirmKind = SmartActionKind.success,
    super.cancelKind = SmartActionKind.muted,
    super.icon,
    super.title,
    super.message,
    super.content,
    super.confirmText,
    super.cancelText,
    super.onConfirm,
  });

  /// Colour of the header, if it should not follow [tone].
  final Color? headerColor;

  /// Height of the header.
  final double headerHeight;

  @override
  Color? get _color =>
      headerColor ??
      (tone == SmartTone.success ? const Color(0xFF2EC4B6) : null);

  @override
  Widget build(BuildContext context) {
    return _buildFrame(
      context,
      header: ExcludeSemantics(
        child: Builder(
          builder: (context) {
            final color = _foreground(context);
            return ColoredBox(
              color: _background(context),
              child: SizedBox(
                height: headerHeight,
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(
                      begin: SmartPopupTheme.of(context).reduceMotion ? 1 : 0,
                      end: 1,
                    ),
                    duration: const Duration(milliseconds: 700),
                    // The ring grows first, then the icon.
                    builder: (context, t, child) => Transform.scale(
                      scale: const Interval(
                        0,
                        0.7,
                        curve: Curves.easeOutBack,
                      ).transform(t),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color.withValues(alpha: 0.6),
                            width: 3,
                          ),
                        ),
                        child: Transform.scale(
                          scale: const Interval(
                            0.35,
                            1,
                            curve: Curves.easeOutBack,
                          ).transform(t),
                          child: child,
                        ),
                      ),
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(color: color, size: 48),
                      child: Center(child: icon ?? buildIcon(context)),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Shows that something is running. The app closes it.
///
/// `SmartDialog.loading` returns a controller for that, and
/// `SmartDialog.whileLoading` closes it by itself.
class SmartLoadingDialog extends SmartDialogWidget<void> {
  /// Creates a dialog.
  const SmartLoadingDialog({super.key, this.message, this.indicator});

  /// Text next to the indicator.
  final String? message;

  /// Replaces the spinner.
  final Widget? indicator;

  @override
  SmartDialogOptions get defaultOptions =>
      const SmartDialogOptions(barrierDismissible: false);

  @override
  Widget build(BuildContext context) {
    final text = message ?? SmartDialogLocalizations.of(context).loading;
    return SmartDialogFrame<void>(
      maxWidth: 280,
      semanticLabel: text,
      child: SmartLiveRegion(
        label: text,
        child: Builder(
          builder: (context) {
            final theme = SmartPopupTheme.of(context);
            return Column(
              children: [
                indicator ?? const SmartSpinner(size: 40, strokeWidth: 3.5),
                SizedBox(height: theme.spacing.lg),
                Text(text, style: theme.label, textAlign: TextAlign.center),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Shows how far something is. The app closes it.
class SmartProgressDialog extends SmartDialogWidget<void> {
  /// Creates a dialog.
  const SmartProgressDialog({
    super.key,
    required this.progress,
    this.title,
    this.message,
    this.onCancel,
    this.cancelText,
  });

  /// Progress from 0 to 1, or null while it is unknown.
  final ValueListenable<double?> progress;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Called by the cancel button, which is hidden without it.
  final VoidCallback? onCancel;

  /// Text of the cancel button.
  final String? cancelText;

  @override
  SmartDialogOptions get defaultOptions =>
      const SmartDialogOptions(barrierDismissible: false);

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<void>(
      title: title ?? texts.loading,
      message: message,
      actions: [
        if (onCancel != null)
          SmartPopupAction(
            label: cancelText ?? texts.cancel,
            kind: SmartActionKind.outlined,
            onPressed: () {
              onCancel!();
              return true;
            },
          ),
      ],
      child: ValueListenableBuilder<double?>(
        valueListenable: progress,
        builder: (context, value, _) {
          final theme = SmartPopupTheme.of(context);
          return Column(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: value ?? 0),
                duration: theme.motion(),
                builder: (context, animated, _) => LinearProgressIndicator(
                  value: value == null ? null : animated,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: theme.colors.fill,
                  semanticsLabel: title ?? texts.loading,
                ),
              ),
              if (value != null)
                Padding(
                  padding: EdgeInsets.only(top: theme.spacing.sm),
                  // The indicator already reads the value out.
                  child: ExcludeSemantics(
                    child: Text(
                      SmartFormat.of(context).percent(value),
                      style: theme.caption,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
