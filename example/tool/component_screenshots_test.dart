// Renders every dialog and sheet for ../README.md and the galleries in ../docs.
// Run: flutter test tool/component_screenshots_test.dart
import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/data/demo.dart';
import 'package:example/data/dialog_demos.dart';
import 'package:example/data/sheet_demos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_support.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  void render(String folder, Demo demo) =>
      testWidgets(demo.name, (tester) async {
        await pumpForScreenshot(
          tester,
          home: const ColourfulPage(),
          size: const Size(390, 760),
          pixelRatio: 1.5,
          setUp: (app) => app.style = SmartPopupStyle.liquidGlass,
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
        await savePng(tester, '../screenshots/$folder/${demo.name}.png');
        await finish(tester);
      });

  for (final demo in dialogDemos) {
    render('dialogs', demo);
  }
  for (final demo in sheetDemos) {
    render('sheets', demo);
  }

  for (final tone in SmartTone.values) {
    testWidgets('badge ${tone.name}', (tester) async {
      await pumpForScreenshot(
        tester,
        home: const ColourfulPage(),
        size: const Size(390, 420),
        pixelRatio: 1.5,
        setUp: (app) => app.style = SmartPopupStyle.minimal,
      );
      SmartBadgeDialog(
        tone: tone,
        message: 'Dialog description here',
        cancelText: 'Cancel',
      ).present(tester.element(find.byType(ColourfulPage)));
      await settleFrames(tester);
      expect(tester.takeException(), isNull);
      await savePng(tester, '../screenshots/badge/${tone.name}.png');
      await finish(tester);
    });
  }
}
