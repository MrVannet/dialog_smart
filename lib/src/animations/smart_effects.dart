import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../themes/smart_popup_theme.dart';

/// Fades and lifts its child in once, optionally after its siblings.
///
/// Give items of a list increasing [index] values for a staggered entrance.
class SmartEntrance extends StatefulWidget {
  /// Creates an entrance animation.
  const SmartEntrance({
    super.key,
    this.index = 0,
    this.offset = 12,
    required this.child,
  });

  /// Position in the staggered sequence. Only the first ten are delayed, so
  /// long lists do not make people wait.
  final int index;

  /// Distance moved, in logical pixels.
  final double offset;

  /// The content.
  final Widget child;

  @override
  State<SmartEntrance> createState() => _SmartEntranceState();
}

class _SmartEntranceState extends State<SmartEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  Timer? _delay;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final theme = SmartPopupTheme.of(context);
    if (theme.reduceMotion) {
      _controller.value = 1;
      return;
    }
    _controller.duration = theme.animation.duration;
    final delay = theme.animation.staggerInterval * math.min(widget.index, 10);
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _delay = Timer(delay, _controller.forward);
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, widget.offset * (1 - _curve.value)),
        child: child,
      ),
      child: widget.child,
    ),
  );
}

/// Expands and collapses its child.
class SmartExpandable extends StatelessWidget {
  /// Creates an expandable area.
  const SmartExpandable({
    super.key,
    required this.isExpanded,
    required this.child,
  });

  /// Whether [child] is shown.
  final bool isExpanded;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return ClipRect(
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: isExpanded ? 1 : 0,
        duration: theme.motion(),
        curve: theme.animation.curve,
        child: ExcludeSemantics(
          excluding: !isExpanded,
          child: ExcludeFocus(excluding: !isExpanded, child: child),
        ),
      ),
    );
  }
}

/// Text that slides when its value changes. Used for prices and quantities.
class SmartAnimatedValue extends StatelessWidget {
  /// Creates animated text.
  const SmartAnimatedValue({
    super.key,
    required this.value,
    required this.text,
    this.style,
    this.semanticLabel,
  });

  /// The number behind [text]. Decides the direction of the movement.
  final num value;

  /// The formatted text.
  final String text;

  /// Text style.
  final TextStyle? style;

  /// Read by screen readers instead of [text].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => _DirectionalSwitcher(
    value: value,
    child: Text(
      text,
      key: ValueKey(text),
      style: style,
      semanticsLabel: semanticLabel,
    ),
  );
}

class _DirectionalSwitcher extends StatefulWidget {
  const _DirectionalSwitcher({required this.value, required this.child});

  final num value;
  final Widget child;

  @override
  State<_DirectionalSwitcher> createState() => _DirectionalSwitcherState();
}

class _DirectionalSwitcherState extends State<_DirectionalSwitcher> {
  double _direction = 1;

  @override
  void didUpdateWidget(_DirectionalSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _direction = widget.value > oldWidget.value ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return AnimatedSwitcher(
      duration: theme.motion(const Duration(milliseconds: 220)),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          // The old text must not be read out while it leaves.
          for (final child in previous) ExcludeSemantics(child: child),
          ?current,
        ],
      ),
      transitionBuilder: (child, animation) {
        final isNew = child.key == widget.child.key;
        return ClipRect(
          child: SlideTransition(
            position: Tween(
              begin: Offset(0, isNew ? _direction : -_direction),
              end: Offset.zero,
            ).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// A checkmark that draws itself inside a circle.
class SmartCheckmark extends StatelessWidget {
  /// Creates a checkmark.
  const SmartCheckmark({super.key, this.size = 64, this.color, this.onColor});

  /// Diameter.
  final double size;

  /// Circle colour. The success colour by default.
  final Color? color;

  /// Check colour.
  final Color? onColor;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: theme.reduceMotion ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (context, t, _) => CustomPaint(
        size: Size.square(size),
        painter: _CheckmarkPainter(
          progress: t,
          color: color ?? theme.colors.success,
          onColor: onColor ?? theme.colors.onSuccess,
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter({
    required this.progress,
    required this.color,
    required this.onColor,
  });

  final double progress;
  final Color color;
  final Color onColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final circle = Curves.easeOutBack.transform(math.min(1, progress / 0.55));
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = color.withValues(alpha: color.a * 0.14),
    );
    canvas.drawCircle(
      center,
      math.max(0, radius * 0.74 * circle),
      Paint()..color = color,
    );
    final check = Curves.easeOut.transform(
      ((progress - 0.4) / 0.6).clamp(0, 1).toDouble(),
    );
    if (check == 0) return;
    final path = Path()
      ..moveTo(size.width * 0.35, size.height * 0.51)
      ..lineTo(size.width * 0.46, size.height * 0.62)
      ..lineTo(size.width * 0.66, size.height * 0.40);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * check),
      Paint()
        ..color = onColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * 0.07
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckmarkPainter old) =>
      progress != old.progress || color != old.color || onColor != old.onColor;
}

/// Shrinks its child slightly while [isPressed].
class SmartPressEffect extends StatelessWidget {
  /// Creates a press effect.
  const SmartPressEffect({
    super.key,
    required this.isPressed,
    required this.child,
  });

  /// Whether the child is being pressed.
  final bool isPressed;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return AnimatedScale(
      scale: isPressed && !theme.reduceMotion ? theme.animation.pressScale : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: child,
    );
  }
}
