// Renders a dialog and a sheet in every style for ../README.md.
// Run: flutter test tool/style_screenshots_test.dart
import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/data/demo.dart';
import 'package:example/data/dialog_demos.dart';
import 'package:example/data/sheet_demos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_support.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  // Adaptive is left out: it looks like one of the others.
  for (final style in SmartPopupStyle.values) {
    if (style == SmartPopupStyle.adaptive) continue;
    for (final (kind, demo) in [
      ('dialog', dialogDemos.firstWhere((d) => d.name == 'SmartProductDialog')),
      (
        'sheet',
        sheetDemos.firstWhere((d) => d.name == 'SmartProductVariantSheet'),
      ),
    ]) {
      testWidgets('${style.name} $kind', (tester) async {
        await pumpForScreenshot(
          tester,
          home: const ColourfulPage(),
          size: const Size(390, 760),
          pixelRatio: 1.5,
          setUp: (app) => app.style = style,
        );
        final popup = demo.build(DemoFlags(demo.flags));
        final context = tester.element(find.byType(ColourfulPage));
        if (popup is SmartDialogWidget) {
          popup.present(context);
        } else if (popup is SmartSheetWidget) {
          popup.present(context);
        }
        await settleFrames(tester);
        expect(tester.takeException(), isNull);
        await savePng(tester, '../screenshots/styles/${style.name}_$kind.png');
        await finish(tester);
      });
    }
  }
}
