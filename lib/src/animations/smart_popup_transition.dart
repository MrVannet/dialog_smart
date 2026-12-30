import 'package:flutter/material.dart';

import '../themes/smart_popup_theme.dart';
import 'smart_animation.dart';
import 'smart_reveal.dart';

/// Moves a popup surface according to a [SmartAnimation].
class SmartPopupTransition extends StatefulWidget {
  /// Creates a transition.
  const SmartPopupTransition({
    super.key,
    required this.animation,
    required this.spec,
    this.isSheet = false,
    this.allowOvershoot = true,
    required this.child,
  });

  /// The route's animation, from 0 to 1.
  final Animation<double> animation;

  /// The movement.
  final SmartAnimation spec;

  /// Whether the popup slides in from outside the screen.
  final bool isSheet;

  /// Whether a sheet may move past its resting place. Off for sheets attached
  /// to the bottom edge, which would leave a gap.
  final bool allowOvershoot;

  /// The popup.
  final Widget child;

  @override
  State<SmartPopupTransition> createState() => _SmartPopupTransitionState();
}

class _SmartPopupTransitionState extends State<SmartPopupTransition> {
  CurvedAnimation? _movement;
  CurvedAnimation? _fade;

  void _disposeCurves() {
    _movement?.dispose();
    _fade?.dispose();
  }

  void _createCurves() {
    _disposeCurves();
    final defaults = SmartPopupTheme.raw(context).animation;
    _movement = CurvedAnimation(
      parent: widget.animation,
      curve: widget.spec.curve ?? defaults.curve,
      reverseCurve: widget.spec.reverseCurve ?? defaults.reverseCurve,
    );
    _fade = CurvedAnimation(
      parent: widget.animation,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _createCurves();
  }

  @override
  void didUpdateWidget(SmartPopupTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation != widget.animation ||
        oldWidget.spec != widget.spec) {
      _createCurves();
    }
  }

  @override
  void dispose() {
    _disposeCurves();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final movement = _movement!;
    final reduce = SmartPopupTheme.of(context).reduceMotion;
    final type = reduce && widget.spec.type != SmartAnimationType.none
        ? SmartAnimationType.fade
        : widget.spec.type;
    final slides =
        widget.isSheet &&
        type != SmartAnimationType.none &&
        type != SmartAnimationType.fade &&
        type != SmartAnimationType.blur &&
        type != SmartAnimationType.origin;

    // Sheets slide in from outside the screen, so they need no fade.
    final child = SmartReveal(
      animation: slides || type == SmartAnimationType.none ? null : _fade,
      blurContent: type == SmartAnimationType.blur,
      child: widget.child,
    );

    if (slides) {
      final sideways = type == SmartAnimationType.slideEnd;
      final sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
      return AnimatedBuilder(
        animation: movement,
        builder: (context, child) {
          var hidden = 1 - movement.value;
          if (!widget.allowOvershoot && hidden < 0) hidden = 0;
          return FractionalTranslation(
            translation: sideways
                ? Offset(hidden * 1.05 * sign, 0)
                : Offset(0, hidden * 1.05),
            child: child,
          );
        },
        child: child,
      );
    }

    return switch (type) {
      SmartAnimationType.none ||
      SmartAnimationType.fade ||
      SmartAnimationType.blur => child,
      SmartAnimationType.scale => ScaleTransition(
        scale: Tween<double>(begin: 0.86, end: 1).animate(movement),
        child: child,
      ),
      SmartAnimationType.slideUp => SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.14),
          end: Offset.zero,
        ).animate(movement),
        child: child,
      ),
      SmartAnimationType.slideDown => SlideTransition(
        position: Tween(
          begin: const Offset(0, -0.14),
          end: Offset.zero,
        ).animate(movement),
        child: child,
      ),
      SmartAnimationType.slideEnd => SlideTransition(
        textDirection: Directionality.of(context),
        position: Tween(
          begin: const Offset(0.3, 0),
          end: Offset.zero,
        ).animate(movement),
        child: child,
      ),
      SmartAnimationType.origin => _OriginTransition(
        animation: movement,
        origin: widget.spec.origin,
        child: child,
      ),
    };
  }
}

/// Grows from [origin] to the full screen. The popup inside follows along.
class _OriginTransition extends StatelessWidget {
  const _OriginTransition({
    required this.animation,
    required this.origin,
    required this.child,
  });

  final Animation<double> animation;
  final Rect? origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final center = screen.center(Offset.zero);
    final offset = (origin?.center ?? center) - center;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        final scale = 0.2 + 0.8 * t;
        return Transform.translate(
          offset: offset * (1 - t),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: child,
    );
  }
}
