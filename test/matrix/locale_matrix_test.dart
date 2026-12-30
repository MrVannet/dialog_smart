import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import 'matrix.dart';

void main() {
  matrix(
    'Khmer, floating',
    const Size(390, 844),
    locale: const Locale('km'),
    theme: const SmartPopupTheme(style: SmartPopupStyle.floating),
  );
  matrix(
    'right to left, reduced motion',
    const Size(390, 844),
    locale: const Locale('ar'),
    direction: TextDirection.rtl,
    reduceMotion: true,
  );
}
