import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';
import '../widgets/product_grid.dart';
import 'catalog_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlist = context.app.wishlist;
    final wished = [
      for (final product in products)
        if (wishlist.contains(product.id)) product,
    ];
    return DemoScaffold(
      title: 'Wishlist',
      showCart: true,
      body: PageList(
        maxWidth: 1080,
        children: [
          if (wished.isEmpty)
            SmartEmptyState(
              icon: Icons.favorite_border_rounded,
              title: context.tr('Your wishlist is empty'),
              actionLabel: context.tr('Browse products'),
              onAction: () => openScreen(context, const CatalogScreen()),
            )
          else
            ProductGrid(products: wished),
        ],
      ),
    );
  }
}
