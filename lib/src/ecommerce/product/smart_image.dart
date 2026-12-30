import 'package:flutter/material.dart';

import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_skeleton.dart';

/// A picture that is decoded at the size it is shown, with a skeleton while it
/// loads and an icon when it fails.
class SmartImage extends StatelessWidget {
  /// Creates a picture. Without an [image], the icon is shown.
  const SmartImage({
    super.key,
    required this.image,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    this.radius,
  });

  /// The picture.
  final ImageProvider? image;

  /// Description. Decorative pictures need none.
  final String? semanticLabel;

  /// How the picture fills its box.
  final BoxFit fit;

  /// Corner radius.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final fallback = ColoredBox(
      color: theme.colors.fill,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: theme.colors.onSurfaceMuted,
          semanticLabel: semanticLabel,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? theme.radius.md),
      child: image == null
          ? fallback
          : LayoutBuilder(
              builder: (context, constraints) {
                final ratio = MediaQuery.devicePixelRatioOf(context);
                final width = constraints.hasBoundedWidth
                    ? (constraints.maxWidth * ratio).round()
                    : null;
                return Image(
                  image: ResizeImage.resizeIfNeeded(
                    width == 0 ? null : width,
                    null,
                    image!,
                  ),
                  fit: fit,
                  width: double.infinity,
                  height: double.infinity,
                  gaplessPlayback: true,
                  semanticLabel: semanticLabel,
                  excludeFromSemantics: semanticLabel == null,
                  frameBuilder: (context, child, frame, isSynchronous) =>
                      frame != null || isSynchronous
                      ? child
                      : const SmartSkeleton.custom(
                          child: SmartBone(height: double.infinity, radius: 0),
                        ),
                  errorBuilder: (context, error, stackTrace) => fallback,
                );
              },
            ),
    );
  }
}
