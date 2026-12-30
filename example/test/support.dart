import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/app/app_state.dart';
import 'package:example/app/example_app.dart';
import 'package:example/data/fake_shop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps the app and returns its state.
Future<AppState> pumpApp(
  WidgetTester tester, {
  Widget? home,
  Size size = const Size(390, 844),
  void Function(AppState app)? setUp,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
  final app = AppState(
    shop: const FakeShop(latency: Duration(milliseconds: 100)),
  );
  setUp?.call(app);
  await tester.pumpWidget(ExampleApp(state: app, home: home));
  await settle(tester);
  return app;
}

/// Pumps for a second. Some animations, such as skeletons, never end.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Scrolls to [finder] and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await settle(tester);
}

SmartProductSelection selectionOf(AppState app, SmartProductData product) =>
    SmartProductSelection(product: product, variant: product.variants.first);
