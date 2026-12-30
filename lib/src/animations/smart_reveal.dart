import 'package:flutter/widgets.dart';

/// Tells a popup surface how far it has appeared.
///
/// A [BackdropFilter] below an [Opacity] cannot see the page behind it, so
/// glass would pop in at the end of a fade. The surface therefore fades itself
/// instead of being wrapped in a fade.
class SmartReveal extends InheritedWidget {
  /// Provides [animation] to the surface below.
  const SmartReveal({
    super.key,
    required this.animation,
    this.blurContent = false,
    required super.child,
  });

  /// Progress from 0 (hidden) to 1, or null when nothing has to fade.
  final Animation<double>? animation;

  /// Whether the content also comes into focus.
  final bool blurContent;

  /// The closest reveal, if it still has to be applied.
  static SmartReveal? maybeOf(BuildContext context) {
    final reveal = context.dependOnInheritedWidgetOfExactType<SmartReveal>();
    return reveal?.animation == null ? null : reveal;
  }

  @override
  bool updateShouldNotify(SmartReveal oldWidget) =>
      animation != oldWidget.animation || blurContent != oldWidget.blurContent;
}
