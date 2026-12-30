// Run: flutter test integration_test/app_test.dart -d <device>
import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/app/app_state.dart';
import 'package:example/app/example_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> wait(WidgetTester tester, [int milliseconds = 900]) async {
    for (var i = 0; i < milliseconds ~/ 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(finder.first);
    await wait(tester, 200);
    await tester.tap(finder.first);
    await wait(tester);
  }

  testWidgets('buys a product with a mock payment', (tester) async {
    final app = AppState();
    await tester.pumpWidget(ExampleApp(state: app));
    await wait(tester);

    await tapOn(tester, find.text('Product catalog'));
    await tapOn(tester, find.text('Slow Morning Mug'));
    await tapOn(tester, find.text('Add to cart'));
    expect(find.byType(SmartAddToCartDialog), findsOneWidget);
    await tapOn(tester, find.text('View cart'));
    expect(app.itemCount, 1);

    await tapOn(tester, find.text('Checkout'));
    await tapOn(tester, find.text('Place order'));
    await tapOn(tester, find.text('Place order').last);
    await wait(tester, 3000);
    expect(find.byType(SmartPaymentSuccessDialog), findsOneWidget);
    expect(find.textContaining('MOCK PAYMENT'), findsWidgets);
    await tapOn(tester, find.text('Track order'));
    expect(find.byType(SmartOrderTimeline), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sheet can be dragged away', (tester) async {
    await tester.pumpWidget(ExampleApp(state: AppState()));
    await wait(tester);
    await tapOn(tester, find.byTooltip('Settings'));
    expect(find.text('Appearance'), findsOneWidget);
    await tester.fling(find.text('Settings').last, const Offset(0, 600), 2500);
    await wait(tester);
    expect(find.text('Appearance'), findsNothing);
  });

  testWidgets('changes style, brightness and language', (tester) async {
    final app = AppState();
    await tester.pumpWidget(ExampleApp(state: app));
    await wait(tester);
    await tapOn(tester, find.byTooltip('Settings'));
    await tapOn(tester, find.text('Material 3'));
    await tapOn(tester, find.text('Dark'));
    await tapOn(tester, find.text('ខ្មែរ'));
    expect(app.style, SmartPopupStyle.material3);
    expect(app.brightness, Brightness.dark);
    expect(app.locale, const Locale('km'));
    expect(tester.takeException(), isNull);
  });
}
