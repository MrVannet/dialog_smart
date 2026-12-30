// Paints the pictures of the fictional products.
// Run: flutter test tool/product_art_test.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

typedef Art = void Function(Canvas canvas, Color color, Color dark);

Paint fill(Color color) => Paint()..color = color;
Paint line(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
RRect box(double l, double t, double r, double b, double radius) =>
    RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));

const white = Color(0xFFFFFFFF);
const wood = Color(0xFFC08A5B);
const metal = Color(0xFF52525B);

final Map<String, Art> arts = {
  'lamp': (c, color, dark) {
    c.drawOval(const Rect.fromLTRB(210, 460, 390, 500), fill(metal));
    c.drawLine(const Offset(300, 475), const Offset(300, 270), line(metal, 12));
    c.drawPath(
      Path()
        ..moveTo(240, 110)
        ..lineTo(360, 110)
        ..lineTo(430, 290)
        ..lineTo(170, 290)
        ..close(),
      fill(color),
    );
    c.drawOval(const Rect.fromLTRB(170, 272, 430, 308), fill(dark));
    c.drawOval(
      const Rect.fromLTRB(215, 278, 385, 302),
      fill(const Color(0xFFFFF3C4)),
    );
  },
  'mug': (c, color, dark) {
    c.drawArc(
      const Rect.fromLTRB(350, 240, 480, 390),
      -math.pi / 2,
      math.pi,
      false,
      line(dark, 30),
    );
    c.drawRRect(box(150, 190, 410, 460, 46), fill(color));
    c.drawRect(const Rect.fromLTRB(150, 190, 410, 260), fill(color));
    c.drawOval(const Rect.fromLTRB(150, 165, 410, 225), fill(dark));
    c.drawOval(
      const Rect.fromLTRB(168, 175, 392, 217),
      fill(const Color(0xFF6B4226)),
    );
    c.drawRRect(
      box(180, 260, 200, 400, 10),
      fill(white.withValues(alpha: 0.35)),
    );
  },
  'headphones': (c, color, dark) {
    c.drawArc(
      const Rect.fromLTRB(150, 120, 450, 480),
      math.pi,
      math.pi,
      false,
      line(dark, 34),
    );
    c.drawRRect(box(115, 280, 205, 450, 42), fill(color));
    c.drawRRect(box(395, 280, 485, 450, 42), fill(color));
    c.drawRRect(box(185, 300, 225, 430, 20), fill(metal));
    c.drawRRect(box(375, 300, 415, 430, 20), fill(metal));
  },
  'backpack': (c, color, dark) {
    c.drawArc(
      const Rect.fromLTRB(245, 85, 355, 200),
      math.pi,
      math.pi,
      false,
      line(dark, 18),
    );
    c.drawRRect(box(160, 140, 440, 490, 90), fill(color));
    c.drawRRect(box(195, 330, 405, 465, 28), fill(dark));
    c.drawLine(
      const Offset(215, 365),
      const Offset(385, 365),
      line(white.withValues(alpha: 0.6), 6),
    );
    c.drawPath(
      Path()
        ..moveTo(190, 240)
        ..quadraticBezierTo(300, 170, 410, 240),
      line(dark, 8),
    );
    c.drawRRect(box(285, 355, 315, 400, 8), fill(wood));
  },
  'watch': (c, color, dark) {
    c.drawRRect(box(235, 70, 365, 530, 36), fill(dark));
    c.drawCircle(const Offset(300, 300), 130, fill(metal));
    c.drawCircle(const Offset(300, 300), 112, fill(color));
    c.drawCircle(const Offset(300, 300), 98, fill(white));
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      c.drawCircle(
        Offset(300 + math.cos(a) * 80, 300 + math.sin(a) * 80),
        i % 3 == 0 ? 6 : 3,
        fill(metal),
      );
    }
    c.drawLine(const Offset(300, 300), const Offset(255, 265), line(metal, 10));
    c.drawLine(const Offset(300, 300), const Offset(345, 245), line(metal, 7));
    c.drawCircle(const Offset(300, 300), 9, fill(color));
  },
  'chair': (c, color, dark) {
    for (final x in [215.0, 385.0]) {
      c.drawLine(
        Offset(x, 380),
        Offset(x + (x < 300 ? -30 : 30), 510),
        line(wood, 18),
      );
    }
    c.drawLine(const Offset(300, 380), const Offset(300, 495), line(wood, 16));
    c.drawRRect(box(185, 100, 415, 370, 80), fill(dark));
    c.drawRRect(box(205, 120, 395, 360, 66), fill(color));
    c.drawRRect(box(155, 325, 445, 395, 34), fill(color));
    c.drawRRect(box(155, 365, 445, 395, 15), fill(dark));
  },
  'speaker': (c, color, dark) {
    c.drawRRect(box(180, 90, 420, 510, 60), fill(color));
    c.drawCircle(const Offset(300, 370), 92, fill(dark));
    c.drawCircle(const Offset(300, 370), 62, fill(metal));
    c.drawCircle(const Offset(300, 370), 24, fill(color));
    c.drawCircle(const Offset(300, 195), 46, fill(dark));
    c.drawCircle(const Offset(300, 195), 24, fill(metal));
  },
  'bottle': (c, color, dark) {
    c.drawRRect(box(258, 70, 342, 150, 16), fill(metal));
    c.drawRRect(box(215, 135, 385, 520, 62), fill(color));
    c.drawRect(const Rect.fromLTRB(215, 330, 385, 420), fill(dark));
    c.drawRRect(box(238, 190, 256, 310, 9), fill(white.withValues(alpha: 0.4)));
    c.drawCircle(const Offset(300, 375), 20, fill(white));
  },
};

const Map<String, (Color, Color)> palette = {
  'coral': (Color(0xFFFB7185), Color(0xFFBE123C)),
  'ocean': (Color(0xFF60A5FA), Color(0xFF1D4ED8)),
  'forest': (Color(0xFF4ADE80), Color(0xFF15803D)),
};

void main() {
  test('paint the product pictures', () async {
    for (final MapEntry(key: name, value: art) in arts.entries) {
      for (final MapEntry(key: tone, value: (color, dark)) in palette.entries) {
        final recorder = PictureRecorder();
        final canvas = Canvas(recorder)..scale(0.8);
        const area = Rect.fromLTWH(0, 0, 600, 600);
        canvas.drawRect(
          area,
          Paint()
            ..shader = Gradient.linear(Offset.zero, const Offset(600, 600), [
              Color.lerp(color, white, 0.86)!,
              Color.lerp(color, white, 0.62)!,
            ]),
        );
        canvas.drawCircle(
          const Offset(300, 300),
          225,
          fill(white.withValues(alpha: 0.45)),
        );
        canvas.drawOval(
          const Rect.fromLTRB(150, 480, 450, 540),
          Paint()
            ..color = dark.withValues(alpha: 0.25)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
        );
        art(canvas, color, dark);
        final image = await recorder.endRecording().toImage(480, 480);
        final data = await image.toByteData(format: ImageByteFormat.png);
        File('assets/products/${name}_$tone.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      }
    }
  });
}
