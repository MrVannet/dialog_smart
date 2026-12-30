import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import 'matrix.dart';

void main() {
  matrix('large text', const Size(360, 740), textScale: 2);
  matrix(
    'desktop, high contrast',
    const Size(1440, 900),
    theme: const SmartPopupTheme(style: SmartPopupStyle.liquidGlass),
    highContrast: true,
  );
}
