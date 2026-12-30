@Tags(['golden'])
library;

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// Colourful page, so that translucency is visible.
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF818CF8), Color(0xFFF472B6), Color(0xFFFBBF24)],
      ),
    ),
    child: SizedBox.expand(),
  );
}

void main() {
  void golden(
    String file,
    String name, {
    SmartPopupStyle style = SmartPopupStyle.material3,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    TextDirection? direction,
    Size size = const Size(390, 844),
  }) => testWidgets(file, (tester) async {
    setSize(tester, size);
    // Tests replace blurred shadows with solid ones by default.
    debugDisableShadows = false;
    final context = await pumpHost(
      tester,
      theme: SmartPopupTheme(style: style),
      brightness: brightness,
      locale: locale,
      direction: direction,
      child: const _Page(),
    );
    final dialog = allDialogs()[name];
    dialog != null
        ? dialog.present(context)
        : allSheets()[name]!.present(context);
    await settle(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('images/$file.png'),
    );
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  });

  for (final style in SmartPopupStyle.values) {
    // Looks like one of the others.
    if (style == SmartPopupStyle.adaptive) continue;
    for (final brightness in Brightness.values) {
      golden(
        'dialog_${style.name}_${brightness.name}',
        'SmartConfirmDialog',
        style: style,
        brightness: brightness,
        size: const Size(390, 420),
      );
    }
  }
  golden(
    'sheet_glass_dark',
    'SmartCartSheet',
    style: SmartPopupStyle.liquidGlass,
    brightness: Brightness.dark,
  );
  for (final brightness in Brightness.values) {
    for (final name in ['SmartFilterSheet', 'SmartPaymentMethodSheet']) {
      golden(
        'ios_${name}_${brightness.name}',
        name,
        style: SmartPopupStyle.ios,
        brightness: brightness,
      );
    }
  }
  golden('sheet_variant', 'SmartProductVariantSheet');
  golden('sheet_floating', 'SmartActionSheet', style: SmartPopupStyle.floating);
  golden('sheet_filter', 'SmartFilterSheet');
  golden(
    'badge_dialog',
    'SmartBadgeDialog',
    style: SmartPopupStyle.minimal,
    size: const Size(390, 420),
  );
  golden(
    'badge_dialog_dark',
    'SmartBadgeDialog',
    style: SmartPopupStyle.premiumDark,
    size: const Size(390, 420),
  );
  golden(
    'header_dialog',
    'SmartHeaderDialog',
    style: SmartPopupStyle.minimal,
    size: const Size(390, 440),
  );
  golden(
    'header_dialog_glass',
    'SmartHeaderDialog',
    style: SmartPopupStyle.liquidGlass,
    size: const Size(390, 440),
  );
  for (final (name, style) in [
    ('floating_dialog', SmartPopupStyle.ios),
    ('floating_dialog_dark', SmartPopupStyle.premiumDark),
  ]) {
    golden(
      name,
      'SmartFloatingDialog',
      style: style,
      size: const Size(390, 220),
    );
  }
  golden('product_dialog', 'SmartProductDialog');
  golden('checkout_dialog', 'SmartCheckoutDialog');
  golden('payment_success', 'SmartPaymentSuccessDialog');
  golden('order_tracking', 'SmartOrderTrackingDialog');
  golden('khmer_remove', 'SmartRemoveCartDialog', locale: const Locale('km'));
  golden(
    'rtl_address',
    'SmartAddressSheet',
    locale: const Locale('ar'),
    direction: TextDirection.rtl,
  );
  golden(
    'side_panel',
    'SmartAdaptiveSheet',
    size: const Size(1100, 700),
    style: SmartPopupStyle.liquidGlass,
  );
}
