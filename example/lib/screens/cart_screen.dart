import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import '../widgets/common.dart';
import 'catalog_screen.dart';
import 'checkout_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _remove(BuildContext context, SmartCartItemData item) async {
    final app = context.readApp;
    final action = await SmartRemoveCartDialog(
      productName: item.name,
      showMoveToWishlist: true,
    ).open(context);
    if (action == null) return;
    if (action == SmartRemoveCartAction.moveToWishlist) {
      app.setWishlisted(item.id.split('-').first, true);
    }
    app.remove(item);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final cart = app.cart.value;
    return DemoScaffold(
      title: 'Shopping cart',
      body: PageList(
        children: [
          if (cart.items.isEmpty)
            SmartEmptyState(
              icon: Icons.shopping_bag_outlined,
              title: context.tr('Your cart is empty'),
              actionLabel: context.tr('Browse products'),
              onAction: () => openScreen(context, const CatalogScreen()),
            )
          else ...[
            for (final item in cart.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SmartCartItem(
                  item: item,
                  onQuantityChanged: (value) => app.setQuantity(item, value),
                  onRemove: () => _remove(context, item),
                ),
              ),
            SmartCouponInput(
              hint: 'WELCOME10',
              appliedCode: cart.couponCode,
              onApply: app.applyCoupon,
              onRemove: app.removeCoupon,
            ),
            const SizedBox(height: 16),
            SmartPriceBreakdown(lines: cart.lines, currencyCode: 'USD'),
            const SizedBox(height: 20),
            SmartActionButton(
              label: context.smartTexts.checkout,
              expand: true,
              onPressed: () => openScreen(context, const CheckoutScreen()),
            ),
            const SizedBox(height: 8),
            SmartActionButton(
              label: 'SmartCartSheet',
              kind: SmartActionKind.outlined,
              expand: true,
              onPressed: () async {
                final checkout = await SmartCartSheet(
                  cart: app.cart,
                  onQuantityChanged: app.setQuantity,
                  onRemove: app.remove,
                  onApplyCoupon: app.applyCoupon,
                  onRemoveCoupon: app.removeCoupon,
                ).open(context);
                if (checkout == true && context.mounted) {
                  openScreen(context, const CheckoutScreen());
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
