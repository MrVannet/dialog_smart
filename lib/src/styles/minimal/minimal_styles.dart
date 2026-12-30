// Internal: not exported by the package.
// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../../themes/smart_popup_theme.dart';
import '../smart_popup_style.dart';

SmartSurfaceSpec minimalSurface(
  BuildContext context,
  SmartResolvedTheme theme,
) => SmartSurfaceSpec(
  color: theme.theme.colors?.surface ?? Theme.of(context).colorScheme.surface,
  radius: theme.radius.lg,
  border: BorderSide(color: theme.colors.outline),
  shadows: theme.shadows.card,
);

SmartSurfaceSpec premiumDarkSurface(
  BuildContext context,
  SmartResolvedTheme theme,
) => SmartSurfaceSpec(
  color: const Color(0xFF111114),
  gradient: const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1F1F25), Color(0xFF111114)],
  ),
  border: const BorderSide(color: Color(0x1FFFFFFF)),
  shadows: theme.shadows.floating,
);

SmartSurfaceSpec floatingSurface(
  BuildContext context,
  SmartResolvedTheme theme,
) => SmartSurfaceSpec(
  radius: theme.radius.popup + 4,
  shadows: theme.shadows.floating,
  isFloating: true,
);

SmartSurfaceSpec edgeToEdgeSurface(
  BuildContext context,
  SmartResolvedTheme theme,
) => SmartSurfaceSpec(
  radius: 0,
  shadows: theme.shadows.popup,
  isEdgeToEdge: true,
);
