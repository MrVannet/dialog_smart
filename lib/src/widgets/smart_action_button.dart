import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../accessibility/smart_accessibility.dart';
import '../animations/smart_effects.dart';
import '../core/constants/smart_defaults.dart';
import '../core/enums/smart_enums.dart';
import '../localization/smart_dialog_localizations.dart';
import '../styles/ios/ios_styles.dart';
import '../themes/smart_popup_theme.dart';

/// A button that shows progress while its callback runs.
///
/// If [onPressed] returns a future, further taps are ignored until it
/// completes. An error is passed to [onError], or reported to Flutter without
/// it.
class SmartActionButton extends StatefulWidget {
  /// Creates a button.
  const SmartActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = SmartActionKind.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.autofocus = false,
    this.onError,
  });

  /// Text of the button.
  final String label;

  /// Called on a tap. Null disables the button.
  final FutureOr<void> Function()? onPressed;

  /// Visual weight.
  final SmartActionKind kind;

  /// Icon before the label.
  final Widget? icon;

  /// Shows progress, whatever [onPressed] does.
  final bool isLoading;

  /// Whether the button takes all available width.
  final bool expand;

  /// Whether the button takes the focus when it appears.
  final bool autofocus;

  /// Called when [onPressed] fails.
  final void Function(Object error, StackTrace stackTrace)? onError;

  @override
  State<SmartActionButton> createState() => _SmartActionButtonState();
}

class _SmartActionButtonState extends State<SmartActionButton> {
  final WidgetStatesController _states = WidgetStatesController();
  final ValueNotifier<bool> _pressed = ValueNotifier(false);
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _states.addListener(_readPressed);
  }

  void _readPressed() {
    final pressed = _states.value.contains(WidgetState.pressed);
    if (pressed == _pressed.value) return;
    // The button may change its states while it is being built, when no other
    // widget can be told to rebuild.
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) {
        if (mounted) _pressed.value = pressed;
      });
    } else {
      _pressed.value = pressed;
    }
  }

  @override
  void dispose() {
    _pressed.dispose();
    _states.dispose();
    super.dispose();
  }

  Future<void> _press() async {
    if (_busy || widget.isLoading) return;
    SmartAccessibility.lightImpact(context);
    try {
      final result = widget.onPressed!();
      if (result is! Future<void>) return;
      setState(() => _busy = true);
      await result;
    } catch (error, stackTrace) {
      final onError = widget.onError;
      if (onError == null) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'dialog_smart',
            context: ErrorDescription('while running "${widget.label}"'),
          ),
        );
      } else {
        onError(error, stackTrace);
      }
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final colors = theme.colors;
    final busy = _busy || widget.isLoading;
    final ios = theme.usesIosControls;
    final (background, foreground, border) = switch (widget.kind) {
      // In the dark, the blue of text is too light for white text on it.
      SmartActionKind.primary
          when ios &&
              theme.theme.colors == null &&
              theme.brightness == Brightness.dark =>
        (const Color(0xFF0A66E0), Colors.white, null),
      SmartActionKind.tonal || SmartActionKind.outlined when ios => (
        colors.fill,
        colors.onSurface,
        null,
      ),
      SmartActionKind.primary => (colors.primary, colors.onPrimary, null),
      SmartActionKind.tonal => (
        colors.primary.withValues(alpha: 0.13),
        colors.onSurface,
        null,
      ),
      SmartActionKind.outlined => (
        Colors.transparent,
        colors.onSurface,
        BorderSide(color: colors.outline),
      ),
      SmartActionKind.text => (Colors.transparent, colors.primary, null),
      SmartActionKind.muted => (
        Colors.transparent,
        colors.onSurfaceMuted,
        null,
      ),
      SmartActionKind.danger => (colors.error, colors.onError, null),
      SmartActionKind.success => (colors.success, colors.onSuccess, null),
      SmartActionKind.glass => (
        Colors.white.withValues(
          alpha: theme.brightness == Brightness.dark ? 0.14 : 0.55,
        ),
        colors.onSurface,
        BorderSide(
          color: Colors.white.withValues(
            alpha: theme.brightness == Brightness.dark ? 0.24 : 0.9,
          ),
        ),
      ),
    };
    final button = TextButton(
      statesController: _states,
      autofocus: widget.autofocus,
      // Stays enabled while busy, so it keeps the focus and its colours.
      onPressed: widget.onPressed == null ? null : _press,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(SmartDefaults.minTouchTarget, SmartDefaults.minTouchTarget),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: WidgetStatePropertyAll(
          ios ? theme.label.copyWith(fontSize: 17) : theme.label,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? background.a == 0
                    ? background
                    : colors.fill
              : background,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? colors.onSurface.withValues(alpha: 0.38)
              : foreground,
        ),
        overlayColor: WidgetStateProperty.resolveWith(
          (states) => foreground.withValues(
            alpha: states.contains(WidgetState.pressed) ? 0.12 : 0.08,
          ),
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? BorderSide(
                  color: widget.kind == SmartActionKind.primary
                      ? colors.onSurface
                      : colors.primary,
                  width: 2,
                )
              : border,
        ),
        shape: WidgetStatePropertyAll(
          ios
              ? const StadiumBorder()
              : RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(theme.radius.button),
                ),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Keeps its size while busy, so the layout does not jump.
          Opacity(
            opacity: busy ? 0 : 1,
            alwaysIncludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  IconTheme.merge(
                    data: const IconThemeData(size: 20),
                    child: widget.icon!,
                  ),
                  SizedBox(width: theme.spacing.sm),
                ],
                Flexible(
                  child: Text(widget.label, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
          if (busy)
            Builder(
              builder: (context) => SmartSpinner(
                color: DefaultTextStyle.of(context).style.color,
                semanticsLabel: SmartDialogLocalizations.of(context).loading,
              ),
            ),
        ],
      ),
    );
    return ValueListenableBuilder<bool>(
      valueListenable: _pressed,
      builder: (context, pressed, child) =>
          SmartPressEffect(isPressed: pressed, child: child!),
      child: widget.expand
          ? SizedBox(width: double.infinity, child: button)
          : button,
    );
  }
}
