import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';
import 'cart_screen.dart';

/// Lets the customer choose a variant, adds it and offers the cart.
Future<void> chooseAndAdd(BuildContext context, Product product) async {
  final app = context.readApp;
  final view = app.view(product);
  if (view.stockStatus == SmartStockStatus.outOfStock) {
    await SmartStockStatusDialog(
      product: view,
      onNotify: () => true,
    ).open(context);
    return;
  }
  final selection = app.useSheets
      ? await SmartProductVariantSheet(product: view).open(context)
      : await SmartProductVariantDialog(product: view).open(context);
  if (selection == null || !context.mounted) return;
  await added(context, selection);
}

/// Puts [selection] in the cart and offers the cart.
Future<void> added(
  BuildContext context,
  SmartProductSelection selection,
) async {
  context.readApp.add(selection);
  final next = await SmartAddToCartDialog(
    selection: selection,
    variantLabel: variantLabel(selection),
  ).open(context);
  if (next == SmartAddToCartAction.viewCart && context.mounted) {
    openScreen(context, const CartScreen());
  }
}
