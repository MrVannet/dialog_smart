import 'package:flutter/material.dart';

import '../themes/smart_popup_theme.dart';

/// A text field that follows the popup theme.
class SmartTextField extends StatelessWidget {
  /// Creates a field.
  const SmartTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.errorText,
    this.prefix,
    this.suffix,
    this.autofocus = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  });

  /// Holds the text.
  final TextEditingController? controller;

  /// Holds the focus.
  final FocusNode? focusNode;

  /// Label.
  final String? label;

  /// Hint inside the empty field.
  final String? hint;

  /// Error below the field.
  final String? errorText;

  /// Shown before the text.
  final Widget? prefix;

  /// Shown after the text.
  final Widget? suffix;

  /// Whether the field takes the focus when it appears.
  final bool autofocus;

  /// Whether to hide the text.
  final bool obscureText;

  /// Keyboard.
  final TextInputType? keyboardType;

  /// Action key of the keyboard.
  final TextInputAction? textInputAction;

  /// Lines.
  final int maxLines;

  /// Longest text.
  final int? maxLength;

  /// Called for every change.
  final ValueChanged<String>? onChanged;

  /// Called by the action key.
  final ValueChanged<String>? onSubmitted;

  /// Whether the text can be changed.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final colors = theme.colors;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(theme.radius.md),
          borderSide: BorderSide(color: color, width: width),
        );
    final outline = theme.usesIosControls ? Colors.transparent : colors.outline;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      maxLength: maxLength,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: theme.body.copyWith(color: colors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        errorMaxLines: 3,
        prefixIcon: prefix,
        suffixIcon: suffix,
        filled: true,
        fillColor: colors.fill,
        labelStyle: theme.body,
        hintStyle: theme.body,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        enabledBorder: border(outline),
        disabledBorder: border(outline),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
      ),
    );
  }
}
