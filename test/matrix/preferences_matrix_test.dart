import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import 'matrix.dart';

void main() {
  for (final brightness in Brightness.values) {
    matrix(
      'iOS style, ${brightness.name}',
      const Size(390, 844),
      theme: const SmartPopupTheme(),
      brightness: brightness,
    );
  }
  matrix(
    'iOS style, large text',
    const Size(360, 740),
    theme: const SmartPopupTheme(),
    textScale: 2,
  );
  matrix('large text', const Size(360, 740), textScale: 2);
  matrix(
    'desktop, high contrast',
    const Size(1440, 900),
    theme: const SmartPopupTheme(style: SmartPopupStyle.liquidGlass),
    highContrast: true,
  );
}
