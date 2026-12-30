import 'package:flutter/material.dart';

import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../themes/smart_popup_theme.dart';

/// Whether a step of an order has happened.
enum SmartOrderStepStatus {
  /// It has happened.
  completed,

  /// It is happening.
  current,

  /// It will happen.
  upcoming,
}

/// A step of an order, such as "Shipped".
@immutable
class SmartOrderStep {
  /// Creates a step.
  const SmartOrderStep({
    required this.title,
    this.description,
    this.time,
    this.status = SmartOrderStepStatus.upcoming,
    this.icon,
  });

  /// Text.
  final String title;

  /// More about the step.
  final String? description;

  /// When it happened, or is expected to happen.
  final DateTime? time;

  /// Whether it has happened.
  final SmartOrderStepStatus status;

  /// Icon. A default for the status when null.
  final IconData? icon;
}

/// The progress of an order from top to bottom.
class SmartOrderTimeline extends StatelessWidget {
  /// Creates a timeline.
  const SmartOrderTimeline({super.key, required this.steps});

  /// The steps, first one first.
  final List<SmartOrderStep> steps;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (index, step) in steps.indexed)
        _Step(
          step: step,
          isLast: index == steps.length - 1,
          nextReached:
              index < steps.length - 1 &&
              steps[index + 1].status != SmartOrderStepStatus.upcoming,
        ),
    ],
  );
}

class _Step extends StatelessWidget {
  const _Step({
    required this.step,
    required this.isLast,
    required this.nextReached,
  });

  final SmartOrderStep step;
  final bool isLast;
  final bool nextReached;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final colors = theme.colors;
    final (background, foreground, icon, status) = switch (step.status) {
      SmartOrderStepStatus.completed => (
        colors.success,
        colors.onSuccess,
        Icons.check_rounded,
        texts.stepCompleted,
      ),
      SmartOrderStepStatus.current => (
        colors.primary,
        colors.onPrimary,
        Icons.more_horiz_rounded,
        texts.stepCurrent,
      ),
      SmartOrderStepStatus.upcoming => (
        colors.fill,
        colors.onSurfaceMuted,
        Icons.circle_outlined,
        texts.stepUpcoming,
      ),
    };
    return MergeSemantics(
      child: CustomPaint(
        // Painted, so that the line follows the height of the text without a
        // second layout pass.
        painter: isLast
            ? null
            : _LinePainter(
                color: nextReached ? colors.success : colors.outline,
                direction: Directionality.of(context),
              ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label: status,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Color.alphaBlend(background, colors.surface),
                  shape: BoxShape.circle,
                ),
                child: Icon(step.icon ?? icon, size: 18, color: foreground),
              ),
            ),
            SizedBox(width: theme.spacing.md),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  top: 4,
                  bottom: isLast ? 0 : theme.spacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: theme.label.copyWith(
                        color: step.status == SmartOrderStepStatus.upcoming
                            ? colors.onSurfaceMuted
                            : null,
                      ),
                    ),
                    if (step.description != null)
                      Text(step.description!, style: theme.caption),
                    if (step.time != null)
                      Text(
                        SmartFormat.of(context).dateTime(step.time!),
                        style: theme.caption,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({required this.color, required this.direction});

  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final x = direction == TextDirection.ltr ? 16.0 : size.width - 16;
    canvas.drawLine(
      Offset(x, 36),
      Offset(x, size.height - 4),
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      color != old.color || direction != old.direction;
}
