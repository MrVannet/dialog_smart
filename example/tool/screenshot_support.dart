import 'dart:io';
import 'dart:ui' as ui;

import 'package:example/app/app_state.dart';
import 'package:example/app/example_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A colourful page, so that glass has something to show.
class ColourfulPage extends StatelessWidget {
  const ColourfulPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF818CF8), Color(0xFFF472B6), Color(0xFFFBBF24)],
        ),
      ),
      child: SizedBox.expand(),
    ),
  );
}

/// Loads the fonts in ../test/fonts, so images do not depend on the machine.
Future<void> loadScreenshotFonts() async {
  final files = [
    for (final file in Directory('../test/fonts').listSync())
      if (RegExp(r'\.(ttf|otf)$').hasMatch(file.path)) file as File,
  ];
  for (final (family, prefix) in [
    ('Roboto', 'Roboto'),
    ('monospace', 'Roboto'),
    ('NotoSansKhmer', 'NotoSansKhmer'),
    ('MaterialIcons', 'MaterialIcons'),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      if (file.uri.pathSegments.last.startsWith(prefix)) {
        loader.addFont(
          Future.value(ByteData.sublistView(file.readAsBytesSync())),
        );
      }
    }
    await loader.load();
  }
}

/// Pumps [home] with product pictures that are ready to be painted.
Future<AppState> pumpForScreenshot(
  WidgetTester tester, {
  Widget? home,
  Size size = const Size(390, 844),
  double pixelRatio = 2,
  void Function(AppState app)? setUp,
}) async {
  debugDisableShadows = false;
  tester.view
    ..devicePixelRatio = pixelRatio
    ..physicalSize = size * pixelRatio;
  addTearDown(tester.view.reset);
  final app = AppState();
  setUp?.call(app);
  await tester.pumpWidget(
    ExampleApp(state: app, home: home, fontFamily: 'Roboto'),
  );
  await settleFrames(tester);
  return app;
}

/// Finishes the animations and loads the pictures.
Future<void> settleFrames(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 20; i++) {
    // Pictures are decoded in real time, not in the time of the test.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 8)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Writes what is on the screen to [path].
Future<void> savePng(WidgetTester tester, String path) async {
  await tester.runAsync(() async {
    final image = await captureImage(tester.element(find.byType(ExampleApp)));
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}

/// Ends the test without pending timers.
Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
  debugDisableShadows = true;
}
