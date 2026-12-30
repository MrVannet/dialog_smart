// Measures frames while popups open and close.
// Run: flutter drive --profile -d <device> \
//   --driver=test_driver/performance_driver.dart \
//   --target=integration_test/performance_test.dart
import 'dart:ui' show FrameTiming;

import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/app/app_state.dart';
import 'package:example/app/example_app.dart';
import 'package:example/data/samples.dart';
import 'package:example/screens/catalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Milliseconds at the [percentile] of [values].
double _at(List<Duration> values, double percentile) {
  final sorted = [...values]..sort();
  final index = ((sorted.length - 1) * percentile).round();
  return sorted[index].inMicroseconds / 1000;
}

Map<String, Object> _summary(List<FrameTiming> frames) {
  final build = [for (final frame in frames) frame.buildDuration];
  final raster = [for (final frame in frames) frame.rasterDuration];
  int over(double milliseconds) => frames
      .where(
        (frame) =>
            frame.buildDuration.inMicroseconds > milliseconds * 1000 ||
            frame.rasterDuration.inMicroseconds > milliseconds * 1000,
      )
      .length;
  return {
    'frames': frames.length,
    for (final (name, values) in [('build', build), ('raster', raster)]) ...{
      '${name}_median_ms': _at(values, 0.5),
      '${name}_p90_ms': _at(values, 0.9),
      '${name}_p99_ms': _at(values, 0.99),
      '${name}_worst_ms': _at(values, 1),
    },
    'over_60hz_budget': over(1000 / 60),
    'over_120hz_budget': over(1000 / 120),
  };
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final report = binding.reportData = <String, dynamic>{};

  for (final style in [
    SmartPopupStyle.material3,
    SmartPopupStyle.liquidGlass,
  ]) {
    testWidgets('popups with ${style.name}', (tester) async {
      await tester.pumpWidget(
        ExampleApp(
          state: AppState()..style = style,
          home: const CatalogScreen(),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      final context = tester.element(find.byType(CatalogScreen));

      Future<void> openAndClose() async {
        final sheet = SmartProductVariantSheet(product: product)
            .present(context);
        await Future<void>.delayed(const Duration(milliseconds: 700));
        sheet.close();
        await Future<void>.delayed(const Duration(milliseconds: 400));
        final dialog = const SmartConfirmDialog(title: 'Delete this list?')
            .present(context);
        await Future<void>.delayed(const Duration(milliseconds: 600));
        dialog.close();
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }

      // The first run warms up caches and is not measured.
      await openAndClose();
      final frames = <FrameTiming>[];
      binding.addTimingsCallback(frames.addAll);
      for (var i = 0; i < 6; i++) {
        await openAndClose();
      }
      // The engine reports timings about once a second.
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      binding.removeTimingsCallback(frames.addAll);
      expect(frames, isNotEmpty);
      report[style.name] = _summary(frames);
    });
  }
}
