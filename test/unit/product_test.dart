import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  test('discount', () {
    expect(product.discount, closeTo(0.2, 1e-9));
    expect(smartDiscount(10, null), isNull);
    expect(smartDiscount(10, 10), isNull);
    expect(smartDiscount(12, 10), isNull);
    expect(smartDiscount(0, 0), isNull);
  });

  test('stock status', () {
    expect(smartStockStatus(null), SmartStockStatus.inStock);
    expect(smartStockStatus(0), SmartStockStatus.outOfStock);
    expect(smartStockStatus(5), SmartStockStatus.lowStock);
    expect(smartStockStatus(6), SmartStockStatus.inStock);
    expect(smartStockStatus(0, isPreorder: true), SmartStockStatus.preorder);
  });

  group('SmartProductController', () {
    test('starts with the first variant in stock', () {
      const soldOutFirst = SmartProductData(
        id: 'x',
        name: 'x',
        price: 1,
        variants: [
          SmartVariantData(id: 'a', options: {'size': 's'}, stock: 0),
          SmartVariantData(id: 'b', options: {'size': 'm'}, stock: 1),
        ],
      );
      expect(SmartProductController(soldOutFirst).variant!.id, 'b');
    });

    test('price and stock follow the variant', () {
      final controller = SmartProductController(product, quantity: 3);
      expect(controller.unitPrice, 40);
      expect(controller.originalPrice, 50);
      expect(controller.total, 120);
      controller.selectOption('color', 'blue');
      expect(controller.unitPrice, 42);
      expect(controller.originalPrice, isNull);
      expect(controller.stock, 20);
    });

    test('limits the quantity to the stock', () {
      final controller = SmartProductController(product);
      controller.quantity = 99;
      expect(controller.quantity, 3);
      controller.quantity = -4;
      expect(controller.quantity, 1);
      controller
        ..selectOption('color', 'blue')
        ..quantity = 10
        ..selectOption('color', 'red');
      expect(controller.quantity, 3);
    });

    test('knows which options can be combined', () {
      final controller = SmartProductController(product);
      expect(controller.isOptionAvailable('color', 'blue'), isTrue);
      expect(controller.isOptionAvailable('size', 'l'), isFalse);
      controller
        ..selectOption('color', 'blue')
        ..selectOption('size', 'l');
      expect(controller.variant, isNull);
      expect(controller.canPurchase, isFalse);
    });

    test('follows new product data', () {
      const plain = SmartProductData(id: 'x', name: 'x', price: 5, stock: 9);
      final controller = SmartProductController(plain, quantity: 8);
      controller.updateProduct(
        const SmartProductData(id: 'x', name: 'x', price: 4, stock: 2),
      );
      expect(controller.quantity, 2);
      expect(controller.total, 8);
      controller.updateProduct(
        const SmartProductData(id: 'x', name: 'x', price: 4, stock: 0),
      );
      expect(controller.canPurchase, isFalse);
    });
  });

  test('filter selection', () {
    const multiple = SmartFilterGroup(id: 'a', label: 'A', options: []);
    const single = SmartFilterGroup(
      id: 'b',
      label: 'B',
      options: [],
      isMultiple: false,
    );
    final selection = const SmartFilterSelection()
        .toggle(multiple, '1')
        .toggle(multiple, '2')
        .toggle(single, 'x')
        .toggle(single, 'y')
        .withPriceRange(const RangeValues(1, 2));
    expect(selection.options, {
      'a': {'1', '2'},
      'b': {'y'},
    });
    expect(selection.count, 4);
    expect(selection.toggle(single, 'y').options.containsKey('b'), isFalse);
  });
}
