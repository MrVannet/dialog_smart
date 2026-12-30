import 'package:flutter/material.dart';

import '../accessibility/smart_accessibility.dart';
import '../core/enums/smart_enums.dart';
import '../dialogs/general/smart_dialog_frame.dart';
import '../localization/smart_dialog_localizations.dart';
import '../themes/smart_popup_theme.dart';
import 'smart_action_button.dart';

/// Shown when there is nothing to show.
class SmartEmptyState extends StatelessWidget {
  /// Creates an empty state.
  const SmartEmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// The icon.
  final IconData icon;

  /// Title. A general text by default.
  final String? title;

  /// Explanation.
  final String? message;

  /// Text of the button, shown together with [onAction].
  final String? actionLabel;

  /// Called by the button.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _StateLayout(
    icon: icon,
    tone: SmartTone.neutral,
    title: title ?? SmartDialogLocalizations.of(context).emptyTitle,
    message: message,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

/// Shown when something failed.
class SmartErrorState extends StatelessWidget {
  /// Creates an error state.
  const SmartErrorState({
    super.key,
    this.icon = Icons.cloud_off_rounded,
    this.title,
    this.message,
    this.retryLabel,
    this.onRetry,
  });

  /// The icon.
  final IconData icon;

  /// Title. A general text by default.
  final String? title;

  /// Explanation. Technical errors are not shown by default.
  final String? message;

  /// Text of the retry button.
  final String? retryLabel;

  /// Tries again. Without it no button is shown.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    return _StateLayout(
      icon: icon,
      tone: SmartTone.error,
      title: title ?? texts.error,
      message: message,
      actionLabel: retryLabel ?? texts.retry,
      onAction: onRetry,
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.tone,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final SmartTone tone;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return Center(
      heightFactor: 1,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: theme.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SmartToneIcon(icon: icon, tone: tone, size: 56),
            SizedBox(height: theme.spacing.md),
            SmartLiveRegion(
              child: Column(
                children: [
                  Text(title, style: theme.label, textAlign: TextAlign.center),
                  if (message != null)
                    Padding(
                      padding: EdgeInsets.only(top: theme.spacing.xs),
                      child: Text(
                        message!,
                        style: theme.caption,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            if (onAction != null && actionLabel != null) ...[
              SizedBox(height: theme.spacing.lg),
              SmartActionButton(
                label: actionLabel!,
                kind: SmartActionKind.tonal,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
