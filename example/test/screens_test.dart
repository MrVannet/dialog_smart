import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/app/app_state.dart';
import 'package:example/data/catalog.dart';
import 'package:example/screens/animation_screen.dart';
import 'package:example/screens/cart_screen.dart';
import 'package:example/screens/catalog_screen.dart';
import 'package:example/screens/checkout_screen.dart';
import 'package:example/screens/dynamic_data_screen.dart';
import 'package:example/screens/home_screen.dart';
import 'package:example/screens/payment_screen.dart';
import 'package:example/screens/product_screen.dart';
import 'package:example/screens/theme_screen.dart';
import 'package:example/screens/tracking_screen.dart';
import 'package:example/screens/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

final Map<String, Widget> screens = {
  'home': const HomeScreen(),
  'catalog': const CatalogScreen(),
  'product': ProductScreen(product: products.first),
  'cart': const CartScreen(),
  'checkout': const CheckoutScreen(),
  'payment': const PaymentScreen(),
  'tracking': const TrackingScreen(),
  'wishlist': const WishlistScreen(),
  'theme': const ThemeScreen(),
  'animation': const AnimationScreen(),
  'dynamic data': const DynamicDataScreen(),
};

void main() {
  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final (size, locale, brightness) in const [
      (Size(320, 640), Locale('en'), Brightness.light),
      (Size(820, 1180), Locale('km'), Brightness.dark),
      (Size(1440, 900), Locale('en'), Brightness.dark),
    ]) {
      testWidgets('$name at ${size.width.round()} in $locale', (tester) async {
        await pumpApp(
          tester,
          home: screen,
          size: size,
          setUp: (app) => app
            ..brightness = brightness
            ..add(selectionOf(app, toView(products.first)))
            ..setLocale(locale),
        );
        final list = find.byType(ListView).first;
        for (var i = 0; i < 4; i++) {
          await tester.drag(list, const Offset(0, -500));
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('settings change the app', (tester) async {
    final app = await pumpApp(tester);
    await tapOn(tester, find.byTooltip('Settings'));
    await tapOn(tester, find.text('Dark'));
    expect(app.brightness, Brightness.dark);
    await tapOn(tester, find.text('Material 3'));
    expect(app.style, SmartPopupStyle.material3);
    await tapOn(tester, find.text('ខ្មែរ'));
    expect(app.locale, const Locale('km'));
    expect(find.text('ហាង', skipOffstage: false), findsOneWidget);
    await tapOn(tester, find.text('ថេប្លេត'));
    expect(app.window, PreviewWindow.tablet);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every answer of the server has its state', (tester) async {
    await pumpApp(
      tester,
      home: const DynamicDataScreen(),
      size: const Size(390, 1600),
    );
    expect(find.text('State: SmartDataSuccess'), findsOneWidget);
    await tapOn(tester, find.text('empty'));
    expect(find.byType(SmartEmptyState), findsOneWidget);
    await tapOn(tester, find.text('error'));
    expect(find.text('State: SmartDataFailure'), findsOneWidget);
    await tapOn(tester, find.text('Future'));
    expect(find.byType(SmartErrorState), findsWidgets);
  });

  for (final name in ['Stream', 'Live product', 'Pages and search']) {
    testWidgets('$name opens and stops cleanly', (tester) async {
      await pumpApp(tester, home: const DynamicDataScreen());
      await tapOn(tester, find.text(name));
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    });
  }
}
