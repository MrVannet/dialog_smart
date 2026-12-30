import 'package:flutter/material.dart';

import '../localization/smart_dialog_localizations.dart';
import '../themes/smart_popup_theme.dart';

/// Placeholder bars for content that is loading, with a shimmer.
///
/// With reduced motion the bars stand still.
class SmartSkeleton extends StatefulWidget {
  /// A picture and a few lines of text.
  const SmartSkeleton({super.key, this.lines = 3, this.showImage = true})
    : child = null,
      _isList = false;

  /// Rows with a small picture, for lists.
  const SmartSkeleton.list({super.key, int items = 4})
    : lines = items,
      showImage = false,
      child = null,
      _isList = true;

  /// Shimmers over your own placeholder, usually made of [SmartBone]s.
  const SmartSkeleton.custom({super.key, required Widget this.child})
    : lines = 0,
      showImage = false,
      _isList = false;

  /// Number of lines or rows.
  final int lines;

  /// Whether a large picture is shown first.
  final bool showImage;

  /// Your own placeholder.
  final Widget? child;

  final bool _isList;

  @override
  State<SmartSkeleton> createState() => _SmartSkeletonState();
}

class _SmartSkeletonState extends State<SmartSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SmartPopupTheme.of(context).reduceMotion) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildDefault(double gap) {
    if (widget._isList) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.lines; i++)
            Padding(
              padding: EdgeInsets.symmetric(vertical: gap),
              child: Row(
                children: [
                  const SmartBone(width: 52, height: 52),
                  SizedBox(width: gap * 1.5),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SmartBone(height: 14),
                        SizedBox(height: gap),
                        const FractionallySizedBox(
                          widthFactor: 0.5,
                          child: SmartBone(height: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showImage) ...[
          const SmartBone(height: 140),
          SizedBox(height: gap * 2),
        ],
        for (var i = 0; i < widget.lines; i++)
          Padding(
            padding: EdgeInsets.only(bottom: gap * 1.25),
            child: FractionallySizedBox(
              widthFactor: i == widget.lines - 1 ? 0.6 : 1,
              child: const SmartBone(height: 14),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final content = widget.child ?? _buildDefault(theme.spacing.sm);
    final light = theme.brightness == Brightness.dark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.65);
    return Semantics(
      container: true,
      liveRegion: true,
      label: SmartDialogLocalizations.of(context).loading,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: theme.reduceMotion
              ? content
              : AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) => ShaderMask(
                    blendMode: BlendMode.srcATop,
                    shaderCallback: (bounds) => LinearGradient(
                      colors: [
                        light.withValues(alpha: 0),
                        light,
                        light.withValues(alpha: 0),
                      ],
                      stops: const [0.35, 0.5, 0.65],
                      transform: _Sweep(_controller.value),
                    ).createShader(bounds),
                    child: child,
                  ),
                  child: content,
                ),
        ),
      ),
    );
  }
}

class _Sweep extends GradientTransform {
  const _Sweep(this.t);

  final double t;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2 - 1), 0, 0);
}

/// One placeholder shape of a [SmartSkeleton].
class SmartBone extends StatelessWidget {
  /// Creates a shape.
  const SmartBone({super.key, this.width, this.height = 14, this.radius});

  /// Width. All available width by default.
  final double? width;

  /// Height.
  final double height;

  /// Corner radius.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: theme.colors.onSurface.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(
          radius ?? (height > 40 ? theme.radius.md : theme.radius.sm / 2),
        ),
      ),
    );
  }
}
