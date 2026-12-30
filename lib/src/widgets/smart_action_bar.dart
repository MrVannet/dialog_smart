import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../accessibility/smart_accessibility.dart';
import '../core/enums/smart_enums.dart';
import '../core/presentation/smart_popup.dart';
import '../localization/smart_dialog_localizations.dart';
import '../themes/smart_popup_theme.dart';
import 'smart_action_button.dart';

/// A button of a popup that closes it with a typed result.
@immutable
class SmartPopupAction<T extends Object?> {
  /// Creates an action.
  const SmartPopupAction({
    required this.label,
    this.value,
    this.resolve,
    this.onPressed,
    this.kind = SmartActionKind.primary,
    this.icon,
    this.isEnabled = true,
    this.closes = true,
    this.autofocus = false,
  });

  /// Text of the button.
  final String label;

  /// Result of the popup.
  final T? value;

  /// Computes the result at the time of the tap. Takes precedence over
  /// [value].
  final T? Function()? resolve;

  /// Runs before the popup closes. Return false to keep it open.
  ///
  /// While a future runs, the button shows progress, the other buttons are
  /// disabled and the popup cannot be dismissed. If it fails, an error is
  /// shown and the popup stays open.
  final FutureOr<bool> Function()? onPressed;

  /// Visual weight.
  final SmartActionKind kind;

  /// Icon before the label.
  final Widget? icon;

  /// Whether the button can be pressed.
  final bool isEnabled;

  /// Whether the popup closes.
  final bool closes;

  /// Whether the button takes the focus when the popup opens.
  final bool autofocus;
}

/// Lays out the buttons of a popup and runs their callbacks.
///
/// Buttons are placed side by side when their labels fit, and stacked
/// otherwise. When stacked, the last button, which is the main one, comes
/// first.
class SmartActionBar<T extends Object?> extends StatefulWidget {
  /// Creates an action bar.
  const SmartActionBar({
    super.key,
    required this.actions,
    this.errorText,
    this.onError,
  });

  /// The buttons, with the main one last.
  final List<SmartPopupAction<T>> actions;

  /// Turns an error from an action into a message. A general message by
  /// default.
  final String Function(Object error)? errorText;

  /// Called when an action fails, for logging.
  final void Function(Object error, StackTrace stackTrace)? onError;

  @override
  State<SmartActionBar<T>> createState() => _SmartActionBarState<T>();
}

class _SmartActionBarState<T extends Object?> extends State<SmartActionBar<T>> {
  int? _busy;
  String? _error;

  Future<void> _run(int index) async {
    if (_busy != null) return;
    final action = widget.actions[index];
    setState(() => _error = null);
    try {
      final result = action.onPressed?.call() ?? true;
      final bool mayClose;
      if (result is Future<bool>) {
        setState(() => _busy = index);
        mayClose = await result;
      } else {
        mayClose = result;
      }
      if (!mounted) return;
      if (mayClose && action.closes) {
        final resolve = action.resolve;
        SmartPopup.close<T>(
          context,
          resolve == null ? action.value : resolve(),
        );
      }
    } catch (error, stackTrace) {
      widget.onError?.call(error, stackTrace);
      if (!mounted) return;
      setState(
        () => _error =
            widget.errorText?.call(error) ??
            SmartDialogLocalizations.of(context).error,
      );
    } finally {
      if (mounted && _busy != null) setState(() => _busy = null);
    }
  }

  /// Width of the widest button, including its padding and icon.
  double _widest(BuildContext context, SmartResolvedTheme theme) {
    var widest = 0.0;
    for (final action in widget.actions) {
      final painter = TextPainter(
        text: TextSpan(text: action.label, style: theme.label),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      widest = math.max(
        widest,
        painter.width + 40 + (action.icon == null ? 0 : 28),
      );
      painter.dispose();
    }
    return widest;
  }

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final gap = theme.spacing.sm + 2;
    final count = widget.actions.length;
    if (count == 0) return const SizedBox.shrink();
    Widget button(int index) {
      final action = widget.actions[index];
      return SmartActionButton(
        label: action.label,
        kind: action.kind,
        icon: action.icon,
        expand: true,
        autofocus: action.autofocus,
        isLoading: _busy == index,
        onPressed: action.isEnabled && (_busy == null || _busy == index)
            ? () => _run(index)
            : null,
      );
    }

    return PopScope(
      canPop: _busy == null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null)
            Padding(
              padding: EdgeInsets.only(bottom: gap),
              child: SmartLiveRegion(
                child: Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: theme.caption.copyWith(color: theme.colors.error),
                ),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final available =
                  (constraints.maxWidth - gap * (count - 1)) / count;
              if (count <= 3 && _widest(context, theme) <= available) {
                return Row(
                  spacing: gap,
                  children: [
                    for (var i = 0; i < count; i++) Expanded(child: button(i)),
                  ],
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                spacing: gap,
                children: [for (var i = count - 1; i >= 0; i--) button(i)],
              );
            },
          ),
        ],
      ),
    );
  }
}
