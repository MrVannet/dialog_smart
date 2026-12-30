import 'package:flutter/material.dart';

import '../app/strings.dart';
import '../data/component_demos.dart';
import '../data/dialog_demos.dart';
import '../data/sheet_demos.dart';
import '../widgets/common.dart';
import 'animation_screen.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'checkout_screen.dart';
import 'dynamic_data_screen.dart';
import 'gallery_screen.dart';
import 'payment_screen.dart';
import 'theme_screen.dart';
import 'tracking_screen.dart';
import 'wishlist_screen.dart';

typedef _Entry = (String title, IconData icon, WidgetBuilder screen);

/// Start of the demo.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final Map<String, List<_Entry>> _sections = {
    'Explore': [
      (
        'Dialog gallery',
        Icons.web_asset_rounded,
        (_) => GalleryScreen(title: 'Dialog gallery', demos: dialogDemos),
      ),
      (
        'Bottom sheet gallery',
        Icons.call_to_action_outlined,
        (_) => GalleryScreen(title: 'Bottom sheet gallery', demos: sheetDemos),
      ),
      (
        'Components',
        Icons.widgets_outlined,
        (_) => GalleryScreen(title: 'Components', demos: componentDemos),
      ),
    ],
    'Shop': [
      (
        'Product catalog',
        Icons.storefront_outlined,
        (_) => const CatalogScreen(),
      ),
      ('Wishlist', Icons.favorite_border, (_) => const WishlistScreen()),
      ('Shopping cart', Icons.shopping_bag_outlined, (_) => const CartScreen()),
      ('Checkout', Icons.receipt_long, (_) => const CheckoutScreen()),
      ('Payment demo', Icons.science_outlined, (_) => const PaymentScreen()),
      (
        'Order tracking',
        Icons.local_shipping_outlined,
        (_) => const TrackingScreen(),
      ),
    ],
    'Playgrounds': [
      ('Theme playground', Icons.palette_outlined, (_) => const ThemeScreen()),
      (
        'Animation playground',
        Icons.animation_rounded,
        (_) => const AnimationScreen(),
      ),
      ('Dynamic data', Icons.sync_rounded, (_) => const DynamicDataScreen()),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DemoScaffold(
      title: 'Dialog Smart',
      showCart: true,
      body: PageList(
        maxWidth: 960,
        children: [
          Text(
            context.tr(
              'Modern, adaptive and data-driven dialog experiences for '
              'Flutter.',
            ),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('Fictional products. Payments are mocked.'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          for (final MapEntry(key: title, value: entries)
              in _sections.entries) ...[
            SectionTitle(title),
            LayoutBuilder(
              builder: (context, box) {
                final columns = (box.maxWidth / 260).floor().clamp(1, 3);
                final width = (box.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final (title, icon, screen) in entries)
                      SizedBox(
                        width: width,
                        child: Card.outlined(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: Icon(
                              icon,
                              color: theme.colorScheme.primary,
                            ),
                            title: Text(context.tr(title)),
                            onTap: () => openScreen(context, screen(context)),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
