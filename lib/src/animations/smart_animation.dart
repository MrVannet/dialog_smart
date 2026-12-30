import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// How a popup moves while it appears and disappears.
enum SmartAnimationType {
  /// Appears at once.
  none,

  /// Fades.
  fade,

  /// Fades and grows slightly.
  scale,

  /// Fades and moves up.
  slideUp,

  /// Fades and moves down.
  slideDown,

  /// Moves in from the end edge.
  slideEnd,

  /// Fades while its content comes into focus.
  blur,

  /// Grows out of a rectangle, such as the button that opened it.
  origin,
}

/// A popup animation: a movement, its curve and its duration.
///
/// Use one of the presets, [copyWith] a preset, or create your own:
///
/// ```dart
/// const SmartAnimation(
///   SmartAnimationType.slideUp,
///   duration: Duration(milliseconds: 220),
///   curve: Curves.easeOutExpo,
/// )
/// ```
@immutable
class SmartAnimation {
  /// Creates an animation. Values left out come from the theme.
  const SmartAnimation(
    this.type, {
    this.duration,
    this.reverseDuration,
    this.curve,
    this.reverseCurve,
    this.origin,
  });

  /// Grows out of the widget that owns [context], such as a tapped card.
  ///
  /// Falls back to [scale] when the widget has not been laid out.
  factory SmartAnimation.fromWidget(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return scale;
    return SmartAnimation(
      SmartAnimationType.origin,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      origin: box.localToGlobal(Offset.zero) & box.size,
    );
  }

  /// Appears at once.
  static const none = SmartAnimation(
    SmartAnimationType.none,
    duration: Duration.zero,
    reverseDuration: Duration.zero,
  );

  /// Fades.
  static const fade = SmartAnimation(SmartAnimationType.fade);

  /// Fades and grows slightly.
  static const scale = SmartAnimation(SmartAnimationType.scale);

  /// Fades and moves up.
  static const slideUp = SmartAnimation(SmartAnimationType.slideUp);

  /// Fades and moves down.
  static const slideDown = SmartAnimation(SmartAnimationType.slideDown);

  /// Moves in from the end edge.
  static const slideEnd = SmartAnimation(SmartAnimationType.slideEnd);

  /// Fades while the content comes into focus.
  static const blur = SmartAnimation(SmartAnimationType.blur);

  /// Grows with a light spring.
  static const spring = SmartAnimation(
    SmartAnimationType.scale,
    duration: Duration(milliseconds: 350),
    curve: SmartSpringCurve(),
  );

  /// Grows and bounces once at the end.
  static const bounce = SmartAnimation(
    SmartAnimationType.scale,
    duration: Duration(milliseconds: 350),
    curve: SmartSpringCurve(bounce: 0.45),
  );

  /// Grows and wobbles like rubber.
  static const elastic = SmartAnimation(
    SmartAnimationType.scale,
    duration: Duration(milliseconds: 600),
    curve: ElasticOutCurve(0.6),
  );

  /// The presets by name, for galleries and settings.
  static const Map<String, SmartAnimation> presets = {
    'fade': fade,
    'scale': scale,
    'slideUp': slideUp,
    'slideDown': slideDown,
    'slideEnd': slideEnd,
    'spring': spring,
    'bounce': bounce,
    'elastic': elastic,
    'blur': blur,
    'none': none,
  };

  /// The movement.
  final SmartAnimationType type;

  /// Time to appear.
  final Duration? duration;

  /// Time to disappear.
  final Duration? reverseDuration;

  /// Curve while appearing.
  final Curve? curve;

  /// Curve while disappearing.
  final Curve? reverseCurve;

  /// Global rectangle that [SmartAnimationType.origin] grows from.
  final Rect? origin;

  /// A copy with some values replaced.
  SmartAnimation copyWith({
    SmartAnimationType? type,
    Duration? duration,
    Duration? reverseDuration,
    Curve? curve,
    Curve? reverseCurve,
    Rect? origin,
  }) => SmartAnimation(
    type ?? this.type,
    duration: duration ?? this.duration,
    reverseDuration: reverseDuration ?? this.reverseDuration,
    curve: curve ?? this.curve,
    reverseCurve: reverseCurve ?? this.reverseCurve,
    origin: origin ?? this.origin,
  );
}

/// A critically or under-damped spring that settles at the end of the
/// animation.
class SmartSpringCurve extends Curve {
  /// Creates a spring. A [bounce] of 0 does not overshoot; 1 never settles.
  const SmartSpringCurve({this.bounce = 0.22});

  /// How much the spring overshoots, from 0 up to 1.
  final double bounce;

  @override
  double transformInternal(double t) {
    // The simulation is stretched so that it has visibly settled at t = 1.
    final spring = SpringSimulation(
      SpringDescription.withDurationAndBounce(
        duration: const Duration(milliseconds: 500),
        bounce: bounce,
      ),
      0,
      1,
      0,
    );
    final x = spring.x(t);
    // Removes the small remaining distance so the curve ends at exactly 1.
    return x + (1 - spring.x(1)) * math.pow(t, 3);
  }
}
