// Draws the bell of ../assets/animations/bell.gif, and the picture of a dialog
// that shows it.
// Run on macOS:
//   flutter test tool/badge_gif_test.dart --name bell
//   swift tool/make_gif.swift build/bell_frames assets/animations/bell.gif
//   flutter test tool/badge_gif_test.dart --name dialog
//   swift tool/make_gif.swift build/badge_frames ../screenshots/badge/gif.gif
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_support.dart';

const _frames = 40;

Directory _clean(String path) {
  final folder = Directory(path);
  if (folder.existsSync()) folder.deleteSync(recursive: true);
  return folder..createSync(recursive: true);
}

String _name(int frame) => '${'$frame'.padLeft(4, '0')}.png';

void _paintBell(Canvas canvas, double t) {
  // Swings out within the first two thirds, then rests. The first frame is
  // upright: it is what people see who prefer less motion.
  final swing = math.min(1, t * 1.5);
  final angle = 0.42 * math.sin(swing * math.pi * 6) * (1 - swing);
  final white = Paint()..color = Colors.white;
  canvas
    ..drawColor(const Color(0xFFFBAF1C), BlendMode.src)
    ..save()
    ..translate(120, 62)
    ..rotate(angle)
    ..drawCircle(Offset.zero, 9, white)
    // The clapper lags behind.
    ..drawCircle(Offset(-angle * 40, 112), 13, white)
    ..drawPath(
      Path()
        ..moveTo(0, 2)
        ..cubicTo(36, 2, 44, 30, 44, 58)
        ..cubicTo(44, 78, 50, 86, 58, 96)
        ..lineTo(-58, 96)
        ..cubicTo(-50, 86, -44, 78, -44, 58)
        ..cubicTo(-44, 30, -36, 2, 0, 2)
        ..close(),
      white,
    )
    ..drawRRect(
      RRect.fromLTRBR(-60, 92, 60, 102, const Radius.circular(5)),
      white,
    )
    ..restore();
}

void main() {
  test('bell', () async {
    final folder = _clean('build/bell_frames');
    for (var i = 0; i < _frames; i++) {
      final recorder = ui.PictureRecorder();
      _paintBell(Canvas(recorder), i / _frames);
      final image = await recorder.endRecording().toImage(240, 240);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('${folder.path}/${_name(i)}')
          .writeAsBytesSync(data!.buffer.asUint8List());
    }
  });

  testWidgets('dialog', (tester) async {
    await loadScreenshotFonts();
    final folder = _clean('build/badge_frames');
    await pumpForScreenshot(
      tester,
      home: const ColourfulPage(),
      size: const Size(390, 420),
      pixelRatio: 1,
    );
    SmartBadgeDialog(
      icon: ClipOval(child: Image.asset('assets/animations/bell.gif')),
      title: 'New message',
      message: 'Do you want to read it now?',
      confirmText: 'Read',
      cancelText: 'Later',
    ).present(tester.element(find.byType(ColourfulPage)));
    await settleFrames(tester);
    for (var i = 0; i < _frames; i++) {
      // Frames are decoded in real time and shown in the time of the test.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 40));
      await savePng(tester, '${folder.path}/${_name(i)}');
    }
    await finish(tester);
  });
}
