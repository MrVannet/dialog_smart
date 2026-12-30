// Renders the frames of ../screenshots/demo.gif.
// Run: flutter test tool/demo_frames_test.dart
// Then, on macOS: swift tool/make_gif.swift build/demo_frames ../screenshots/demo.gif
import 'dart:io';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/data/samples.dart';
import 'package:example/screens/catalog_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_support.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('demo', (tester) async {
    final folder = Directory('build/demo_frames');
    if (folder.existsSync()) folder.deleteSync(recursive: true);
    await pumpForScreenshot(tester, home: const CatalogScreen(), pixelRatio: 1);
    var frame = 0;
    Future<void> record(int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        final name = '${frame++}'.padLeft(4, '0');
        await savePng(tester, '${folder.path}/$name.png');
      }
    }

    BuildContext page() => tester.element(find.byType(CatalogScreen));
    await record(8);
    final sheet = SmartProductVariantSheet(product: product).present(page());
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await record(22);
    await tester.tap(find.bySemanticsLabel('Ocean').first);
    await record(16);
    sheet.close();
    await record(10);
    final success = const SmartSuccessDialog(
      title: 'Added to cart',
      message: 'Halo Table Lamp, Ocean, S',
      confirmText: 'OK',
    ).present(page());
    await record(26);
    success.close();
    await record(8);
    final remove =
        const SmartConfirmDialog(
          icon: Icon(Icons.delete_outline_rounded),
          title: 'Remove from cart?',
          isDestructive: true,
        ).present(
          page(),
          const SmartDialogOptions(
            style: SmartPopupStyle.premiumDark,
            animation: SmartAnimation.spring,
          ),
        );
    await record(24);
    remove.close();
    await record(8);
    await finish(tester);
  });
}
