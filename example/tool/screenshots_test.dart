// Renders the screenshots of the example app.
// Run: flutter test tool/screenshots_test.dart
import 'package:dialog_smart/dialog_smart.dart';
import 'package:example/app/app_state.dart';
import 'package:example/data/catalog.dart';
import 'package:example/data/dialog_demos.dart';
import 'package:example/data/samples.dart' as samples;
import 'package:example/screens/animation_screen.dart';
import 'package:example/screens/cart_screen.dart';
import 'package:example/screens/catalog_screen.dart';
import 'package:example/screens/checkout_screen.dart';
import 'package:example/screens/dynamic_data_screen.dart';
import 'package:example/screens/gallery_screen.dart';
import 'package:example/screens/payment_screen.dart';
import 'package:example/screens/product_screen.dart';
import 'package:example/screens/theme_screen.dart';
import 'package:example/screens/tracking_screen.dart';
import 'package:example/screens/wishlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'screenshot_support.dart';

void fill(AppState app) {
  app
    ..add(samples.selection)
    ..add(
      SmartProductSelection(
        product: toView(products[4]),
        variant: toView(products[4]).variants[1],
      ),
    );
}

void main() {
  setUpAll(loadScreenshotFonts);

  void shot(
    String name, {
    Widget? home,
    Size size = const Size(390, 844),
    void Function(AppState app)? setUp,
    void Function(BuildContext context)? open,
  }) => testWidgets(name, (tester) async {
    await pumpForScreenshot(tester, home: home, size: size, setUp: setUp);
    if (open != null) {
      open(tester.element(find.byType(Scaffold).first));
      await settleFrames(tester);
    }
    expect(tester.takeException(), isNull);
    await savePng(tester, '../screenshots/$name.png');
    await finish(tester);
  });

  const catalog = CatalogScreen();
  shot('home');
  shot(
    'home_desktop_dark',
    size: const Size(1280, 800),
    setUp: (app) => app.brightness = Brightness.dark,
  );
  shot('catalog', home: catalog);
  shot('catalog_tablet', home: catalog, size: const Size(820, 1180));
  shot('product', home: ProductScreen(product: products.first));
  shot('cart', home: const CartScreen(), setUp: fill);
  shot('checkout', home: const CheckoutScreen(), setUp: fill);
  shot('payment', home: const PaymentScreen());
  shot(
    'tracking',
    home: const TrackingScreen(),
    setUp: (app) => app.setOrderProgress(2),
  );
  shot('wishlist', home: const WishlistScreen());
  shot('theme_playground', home: const ThemeScreen());
  shot('animation_playground', home: const AnimationScreen());
  shot('dynamic_data', home: const DynamicDataScreen());
  shot('showcase', home: ShowcaseScreen(demo: dialogDemos.first));
  shot(
    'showcase_desktop',
    home: ShowcaseScreen(demo: dialogDemos[1]),
    size: const Size(1280, 860),
  );
  for (final (name, style) in [
    ('ios', SmartPopupStyle.ios),
    ('glass', SmartPopupStyle.liquidGlass),
  ]) {
    shot(
      '${name}_product_sheet',
      home: catalog,
      setUp: (app) => app.style = style,
      open: (context) =>
          SmartProductVariantSheet(product: samples.product).open(context),
    );
    shot(
      '${name}_cart_dark',
      home: catalog,
      setUp: (app) => app
        ..style = style
        ..brightness = Brightness.dark,
      open: (context) => SmartCartSheet(
        cart: samples.cart,
        onQuantityChanged: (_, _) {},
        onRemove: (_) {},
        onApplyCoupon: (_) => null,
      ).open(context),
    );
  }
  shot(
    'material_product_dialog',
    home: catalog,
    setUp: (app) => app.style = SmartPopupStyle.material3,
    open: (context) => SmartProductDialog(
      product: samples.product,
      onWishlistChanged: (_) {},
    ).open(context),
  );
  shot(
    'payment_success_mock',
    home: catalog,
    setUp: (app) => app.style = SmartPopupStyle.material3Expressive,
    open: (context) => SmartPaymentSuccessDialog(
      confirmation: samples.confirmation,
      notice: const Text('Mock payment. No money was moved.'),
    ).open(context),
  );
  shot(
    'khmer',
    home: catalog,
    setUp: (app) => app.setLocale(const Locale('km')),
    open: (context) => const SmartRemoveCartDialog(
      productName: 'Halo Table Lamp',
      showMoveToWishlist: true,
    ).open(context),
  );
  shot(
    'side_panel_desktop',
    home: catalog,
    size: const Size(1280, 800),
    open: (context) => SmartCartSheet(
      cart: samples.cart,
      onQuantityChanged: (_, _) {},
      onRemove: (_) {},
    ).open(context, const SmartSheetOptions(layout: SmartSheetLayout.adaptive)),
  );
}
