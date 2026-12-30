// The calls of the documented API, used the way an app uses them.
// ignore_for_file: close_sinks, unnecessary_lambdas
import 'dart:async';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

class Product {
  const Product(this.id, this.name);

  final String id;
  final String name;
}

class ProductVariant {
  const ProductVariant(this.name);

  final String name;
}

class Repository {
  final StreamController<Product> live = StreamController();

  Future<Product> getProduct(String id) async => Product(id, 'Lamp');

  Future<List<Product>> getProducts() async => products;

  Stream<Product> watchProduct(String id) => live.stream;
}

class CustomContentWidget extends StatelessWidget {
  const CustomContentWidget({super.key});

  @override
  Widget build(BuildContext context) => const Text('Custom content');
}

class ProductDetailsWidget extends StatelessWidget {
  const ProductDetailsWidget({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => Text('Details of ${product.name}');
}

class ProductListWidget extends StatelessWidget {
  const ProductListWidget({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) => ListView(
    shrinkWrap: true,
    children: [for (final product in products) Text(product.name)],
  );
}

const products = [Product('1', 'Lamp'), Product('2', 'Chair')];
const variants = [ProductVariant('Small'), ProductVariant('Large')];

void main() {
  final repository = Repository();
  tearDownAll(() => unawaited(repository.live.close()));

  void opens(String name, void Function(BuildContext) open, String text) =>
      testWidgets(name, (tester) async {
        final context = await pumpHost(tester);
        open(context);
        await settle(tester);
        expect(find.text(text), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });

  opens(
    'show',
    (context) => SmartDialog.show(
      context,
      title: 'Add to cart',
      message: 'Would you like to add this product?',
      style: SmartPopupStyle.liquidGlass,
      animation: SmartAnimation.spring,
    ),
    'Would you like to add this product?',
  );
  opens(
    'success',
    (context) => SmartDialog.success(
      context,
      title: 'Successfully added',
      message: 'Your product has been added to the cart.',
      confirmText: 'Continue shopping',
    ),
    'Continue shopping',
  );
  opens(
    'custom',
    (context) => SmartDialog.custom(
      context,
      style: SmartPopupStyle.liquidGlass,
      builder: (context) {
        return const CustomContentWidget();
      },
    ),
    'Custom content',
  );
  opens(
    'showData',
    (context) => SmartDialog.showData<Product>(
      context,
      data: products.first,
      builder: (context, product) {
        return ProductDetailsWidget(product: product);
      },
    ),
    'Details of Lamp',
  );
  opens(
    'async',
    (context) => SmartDialog.async<Product>(
      context,
      fetch: () => repository.getProduct('1'),
      style: SmartPopupStyle.liquidGlass,
      builder: (context, product) {
        return ProductDetailsWidget(product: product);
      },
      loadingBuilder: (context) => const SmartSkeleton(),
      errorBuilder: (context, error, retry) {
        return SmartErrorState(
          message: 'Unable to load product',
          onRetry: retry,
        );
      },
    ),
    'Details of Lamp',
  );
  opens(
    'async sheet',
    (context) => SmartBottomSheet.async<List<Product>>(
      context,
      fetch: () => repository.getProducts(),
      isDraggable: true,
      isFloating: true,
      builder: (context, products) {
        return ProductListWidget(products: products);
      },
    ),
    'Chair',
  );
  opens('stream', (context) {
    unawaited(
      SmartDialog.stream<Product>(
        context,
        stream: repository.watchProduct('1'),
        builder: (context, product) {
          return ProductDetailsWidget(product: product);
        },
      ),
    );
    repository.live.add(products.last);
  }, 'Details of Chair');
  opens(
    'floating sheet',
    (context) => SmartBottomSheet.show(
      context,
      style: SmartPopupStyle.liquidGlass,
      isFloating: true,
      isDraggable: true,
      showHandle: true,
      builder: (context) {
        return const CustomContentWidget();
      },
    ),
    'Custom content',
  );

  testWidgets('selections return typed values', (tester) async {
    final context = await pumpHost(tester);

    Product? product;
    unawaited(
      SmartBottomSheet.select<Product>(
        context,
        items: products,
        searchable: true,
        itemLabel: (product) => product.name,
      ).then((value) => product = value),
    );
    await settle(tester);
    await tester.tap(find.text('Chair'));
    await settle(tester);
    expect(product, products.last);

    ProductVariant? variant;
    unawaited(
      SmartBottomSheet.select<ProductVariant>(
        context,
        items: variants,
        itemLabel: (variant) => variant.name,
      ).then((value) => variant = value),
    );
    await settle(tester);
    await tester.tap(find.text('Large'));
    await settle(tester);
    expect(variant, variants.last);

    List<Product>? selectedProducts;
    unawaited(
      SmartBottomSheet.multiSelect<Product>(
        context,
        items: products,
        searchable: true,
        itemLabel: (product) => product.name,
      ).then((value) => selectedProducts = value),
    );
    await settle(tester);
    await tester.tap(find.text('Lamp'));
    await tester.tap(find.text('Chair'));
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(selectedProducts, products);
  });
}
