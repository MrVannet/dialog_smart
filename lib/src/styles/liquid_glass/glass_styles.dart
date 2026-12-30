// Internal: not exported by the package.
// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../../themes/smart_popup_theme.dart';
import '../material/material_styles.dart';
import '../smart_popup_style.dart';

SmartSurfaceSpec adaptiveSurface(
  BuildContext context,
  SmartResolvedTheme theme,
) => switch (Theme.of(context).platform) {
  TargetPlatform.iOS ||
  TargetPlatform.macOS => liquidGlassSurface(context, theme),
  _ => material3Surface(context, theme),
};

SmartSurfaceSpec liquidGlassSurface(
  BuildContext context,
  SmartResolvedTheme theme,
) =>
    SmartSurfaceSpec(glass: theme.theme.glass, shadows: theme.shadows.floating);

SmartSurfaceSpec frostedSurface(
  BuildContext context,
  SmartResolvedTheme theme,
) {
  final glass = theme.theme.glass;
  return SmartSurfaceSpec(
    glass: glass.copyWith(
      blur: glass.blur * 1.4,
      tintOpacity: (glass.effectiveTintOpacity + 0.1).clamp(0, 1).toDouble(),
      borderOpacity: glass.borderOpacity * 0.4,
      reflection: 0,
    ),
    shadows: theme.shadows.popup,
  );
}
