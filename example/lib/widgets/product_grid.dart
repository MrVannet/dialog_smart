import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../data/catalog.dart';
import '../screens/product_screen.dart';
import '../screens/shop_actions.dart';
import 'common.dart';

/// Products in as many columns as fit. Rows are as high as their cards, so
/// that long names and large text have room.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = (box.maxWidth / (165 * scale)).floor().clamp(1, 4);
      return Column(
        children: [
          for (var start = 0; start < products.length; start += columns)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = start; i < start + columns; i++) ...[
                      if (i > start) const SizedBox(width: 12),
                      Expanded(
                        child: i < products.length
                            ? _card(context, products[i])
                            : const SizedBox(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _card(BuildContext context, Product product) {
    final app = context.app;
    return SmartProductCard(
      product: app.view(product),
      onTap: () => openScreen(context, ProductScreen(product: product)),
      onAddToCart: () => chooseAndAdd(context, product),
      onWishlistChanged: (value) => app.setWishlisted(product.id, value),
    );
  }
}
