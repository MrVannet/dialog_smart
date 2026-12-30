import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';
import '../widgets/product_grid.dart';
import 'product_screen.dart';

enum _Order {
  popular('Popular'),
  priceUp('Price: low to high'),
  priceDown('Price: high to low');

  const _Order(this.label);

  final String label;
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  _Order _order = _Order.popular;
  SmartFilterSelection _filter = const SmartFilterSelection();

  List<Product> get _visible {
    final makers = _filter.options['maker'] ?? const {};
    final kinds = _filter.options['kind'] ?? const {};
    final range = _filter.priceRange;
    return [
      for (final product in products)
        if ((makers.isEmpty || makers.contains(product.maker)) &&
            (kinds.isEmpty || kinds.contains(product.kind)) &&
            (range == null ||
                (product.cents >= range.start * 100 &&
                    product.cents <= range.end * 100)))
          product,
    ]..sort(
      (a, b) => switch (_order) {
        _Order.popular => b.reviews.compareTo(a.reviews),
        _Order.priceUp => a.cents.compareTo(b.cents),
        _Order.priceDown => b.cents.compareTo(a.cents),
      },
    );
  }

  SmartFilterGroup _group(
    String id,
    String label,
    String Function(Product product) read,
  ) => SmartFilterGroup(
    id: id,
    label: label,
    options: [
      for (final value in {for (final product in products) read(product)})
        SmartFilterOption(
          id: value,
          label: value,
          count: products.where((product) => read(product) == value).length,
        ),
    ],
  );

  Future<void> _openFilter() async {
    final filter = await SmartFilterSheet(
      groups: [
        _group('kind', 'Category', (product) => product.kind),
        _group('maker', 'Maker', (product) => product.maker),
      ],
      selected: _filter,
      priceBounds: const RangeValues(0, 400),
      currencyCode: 'USD',
    ).open(context);
    if (filter != null) setState(() => _filter = filter);
  }

  Future<void> _openSort() async {
    final order = await SmartSortSheet<_Order>(
      items: _Order.values,
      selected: _order,
      itemLabel: (order) => order.label,
    ).open(context);
    if (order != null) setState(() => _order = order);
  }

  Future<void> _search() async {
    final shop = context.readApp.shop;
    final product = await SmartSearchSheet<Product>(
      title: context.readApp.locale.languageCode == 'km'
          ? 'ស្វែងរកផលិតផល'
          : 'Search products',
      onSearch: shop.search,
      itemLabel: (product) => product.title,
      itemSubtitle: (product) => product.maker,
      itemLeading: (_, product) =>
          ProductThumb(productImage(product.id, 'coral'), size: 48),
    ).open(context);
    if (product != null && mounted) {
      openScreen(context, ProductScreen(product: product));
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return DemoScaffold(
      title: 'Product catalog',
      showCart: true,
      body: PageList(
        maxWidth: 1080,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.search_rounded),
                label: Text(context.tr('Search products')),
                onPressed: _search,
              ),
              ActionChip(
                avatar: const Icon(Icons.tune_rounded),
                label: Text(context.tr('Filter')),
                onPressed: _openFilter,
              ),
              ActionChip(
                avatar: const Icon(Icons.swap_vert_rounded),
                label: Text(context.tr('Sort')),
                onPressed: _openSort,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty)
            SmartEmptyState(
              icon: Icons.search_off_rounded,
              title: 'No product fits these filters',
              actionLabel: 'Clear filters',
              onAction: () =>
                  setState(() => _filter = const SmartFilterSelection()),
            )
          else
            ProductGrid(products: visible),
        ],
      ),
    );
  }
}
