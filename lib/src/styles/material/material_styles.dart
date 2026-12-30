// Internal: not exported by the package.
// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../../themes/smart_popup_theme.dart';
import '../smart_popup_style.dart';

SmartSurfaceSpec material3Surface(
  BuildContext context,
  SmartResolvedTheme theme,
) => SmartSurfaceSpec(shadows: theme.shadows.popup);

SmartSurfaceSpec expressiveSurface(
  BuildContext context,
  SmartResolvedTheme theme,
) => SmartSurfaceSpec(
  color: Color.alphaBlend(
    theme.colors.primary.withValues(alpha: 0.08),
    theme.colors.surface,
  ),
  radius: theme.radius.popup + 8,
  shadows: theme.shadows.popup,
);
