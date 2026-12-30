import 'dart:async';

import 'package:flutter/material.dart';

import '../../animations/smart_effects.dart';
import '../../core/enums/smart_enums.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../widgets/smart_action_bar.dart';
import '../../widgets/smart_text_field.dart';
import 'smart_dialog_frame.dart';
import 'smart_dialog_widget.dart';

/// A dialog with a title, a message, optional content and any actions.
class SmartAlertDialog<T extends Object?> extends SmartDialogWidget<T> {
  /// Creates an alert.
  const SmartAlertDialog({
    super.key,
    this.icon,
    this.title,
    this.message,
    this.content,
    this.actions,
    this.showClose = false,
  });

  /// Shown above the title.
  final Widget? icon;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Custom content below the text.
  final Widget? content;

  /// Buttons, with the main one last. A single OK button by default.
  final List<SmartPopupAction<T>>? actions;

  /// Whether a close button is shown in the corner.
  final bool showClose;

  @override
  Widget build(BuildContext context) => SmartDialogFrame<T>(
    icon: icon,
    title: title,
    message: message,
    showClose: showClose,
    actions:
        actions ??
        [SmartPopupAction<T>(label: SmartDialogLocalizations.of(context).ok)],
    child: content,
  );
}

/// Asks a yes-or-no question. The result is true when confirmed, false when
/// cancelled and null when dismissed.
class SmartConfirmDialog extends SmartDialogWidget<bool> {
  /// Creates a question.
  const SmartConfirmDialog({
    super.key,
    this.icon,
    this.title,
    this.message,
    this.content,
    this.confirmText,
    this.cancelText,
    this.isDestructive = false,
    this.onConfirm,
  });

  /// Shown above the title.
  final Widget? icon;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Custom content below the text.
  final Widget? content;

  /// Text of the confirm button.
  final String? confirmText;

  /// Text of the cancel button.
  final String? cancelText;

  /// Whether confirming destroys something. Colours the button.
  final bool isDestructive;

  /// Runs before the dialog closes. Return false to keep it open.
  final FutureOr<bool> Function()? onConfirm;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<bool>(
      icon: icon,
      title: title,
      message: message,
      isAlert: isDestructive,
      actions: [
        SmartPopupAction(
          label: cancelText ?? texts.cancel,
          kind: SmartActionKind.outlined,
          value: false,
        ),
        SmartPopupAction(
          label: confirmText ?? texts.confirm,
          kind: isDestructive
              ? SmartActionKind.danger
              : SmartActionKind.primary,
          value: true,
          onPressed: onConfirm,
        ),
      ],
      child: content,
    );
  }
}

/// Asks for a line of text. The result is the text, or null when cancelled.
class SmartInputDialog extends SmartDialogWidget<String> {
  /// Creates a prompt.
  const SmartInputDialog({
    super.key,
    this.icon,
    this.title,
    this.message,
    this.initialValue = '',
    this.label,
    this.hint,
    this.validator,
    this.onSubmit,
    this.submitErrorText,
    this.confirmText,
    this.cancelText,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
    this.maxLength,
  });

  /// Shown above the title.
  final Widget? icon;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Text to start with.
  final String initialValue;

  /// Label of the field.
  final String? label;

  /// Hint inside the empty field.
  final String? hint;

  /// Returns an error text, or null when the text is valid.
  final String? Function(String value)? validator;

  /// Runs with the valid text before the dialog closes. Return false to keep
  /// it open.
  final FutureOr<bool> Function(String value)? onSubmit;

  /// Turns an error of [onSubmit] into a message.
  final String Function(Object error)? submitErrorText;

  /// Text of the confirm button.
  final String? confirmText;

  /// Text of the cancel button.
  final String? cancelText;

  /// Keyboard for the field.
  final TextInputType? keyboardType;

  /// Whether to hide the text.
  final bool obscureText;

  /// Lines of the field.
  final int maxLines;

  /// Longest text.
  final int? maxLength;

  @override
  Widget build(BuildContext context) => _InputDialogBody(this);
}

class _InputDialogBody extends StatefulWidget {
  const _InputDialogBody(this.dialog);

  final SmartInputDialog dialog;

  @override
  State<_InputDialogBody> createState() => _InputDialogBodyState();
}

class _InputDialogBodyState extends State<_InputDialogBody> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.dialog.initialValue,
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _validate() {
    final error = widget.dialog.validator?.call(_controller.text);
    setState(() => _error = error);
    return error == null;
  }

  @override
  Widget build(BuildContext context) {
    final dialog = widget.dialog;
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<String>(
      icon: dialog.icon,
      title: dialog.title,
      message: dialog.message,
      actionErrorText: dialog.submitErrorText,
      actions: [
        SmartPopupAction(
          label: dialog.cancelText ?? texts.cancel,
          kind: SmartActionKind.outlined,
        ),
        SmartPopupAction(
          label: dialog.confirmText ?? texts.submit,
          resolve: () => _controller.text,
          onPressed: () {
            if (!_validate()) return false;
            return dialog.onSubmit?.call(_controller.text) ?? true;
          },
        ),
      ],
      child: SmartTextField(
        controller: _controller,
        autofocus: true,
        label: dialog.label,
        hint: dialog.hint,
        errorText: _error,
        keyboardType: dialog.keyboardType,
        obscureText: dialog.obscureText,
        maxLines: dialog.maxLines,
        maxLength: dialog.maxLength,
        onChanged: (_) {
          if (_error != null) _validate();
        },
      ),
    );
  }
}

/// Explains why a permission is needed, before the system asks for it.
///
/// The dialog does not request the permission itself. The result is true when
/// the person wants to go on.
class SmartPermissionDialog extends SmartDialogWidget<bool> {
  /// Creates an explanation.
  const SmartPermissionDialog({
    super.key,
    this.icon = Icons.lock_open_rounded,
    required this.title,
    this.message,
    this.reasons = const [],
    this.allowText,
    this.denyText,
    this.onAllow,
  });

  /// The icon.
  final IconData icon;

  /// Title.
  final String title;

  /// Text below the title.
  final String? message;

  /// What the permission is used for, one line each.
  final List<String> reasons;

  /// Text of the allow button.
  final String? allowText;

  /// Text of the deny button.
  final String? denyText;

  /// Runs before the dialog closes, for example to request the permission.
  final FutureOr<bool> Function()? onAllow;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return SmartDialogFrame<bool>(
      icon: SmartToneIcon(icon: icon),
      title: title,
      message: message,
      actions: [
        SmartPopupAction(
          label: denyText ?? texts.notNow,
          kind: SmartActionKind.outlined,
          value: false,
        ),
        SmartPopupAction(
          label: allowText ?? texts.allow,
          value: true,
          onPressed: onAllow,
        ),
      ],
      child: reasons.isEmpty
          ? null
          : Column(
              children: [
                for (final (index, reason) in reasons.indexed)
                  SmartEntrance(
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ExcludeSemantics(
                            child: Icon(Icons.check_rounded, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(reason)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
