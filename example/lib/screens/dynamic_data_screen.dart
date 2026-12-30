import 'dart:async';

import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../data/catalog.dart';
import '../data/fake_shop.dart';
import '../widgets/common.dart';

/// The same components with every answer a server can give.
class DynamicDataScreen extends StatefulWidget {
  const DynamicDataScreen({super.key});

  @override
  State<DynamicDataScreen> createState() => _DynamicDataScreenState();
}

class _DynamicDataScreenState extends State<DynamicDataScreen> {
  FakeAnswer _answer = FakeAnswer.success;
  late final FakeShop _shop = context.readApp.shop;
  late final SmartDataController<List<Product>> _list = SmartDataController(
    fetch: () => _shop.search('', answer: _answer),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_list.load());
  }

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  Widget _rows(List<Product> items) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final product in items.take(4))
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: ProductThumb(productImage(product.id, 'ocean'), size: 48),
          title: Text(product.title),
          subtitle: Text(product.maker),
        ),
    ],
  );

  void _future() => context.readApp.useSheets
      ? SmartBottomSheet.async<List<Product>>(
          context,
          title: 'From a Future',
          fetch: () => _shop.search('', answer: _answer),
          builder: (_, items) => SingleChildScrollView(child: _rows(items)),
        )
      : SmartDialog.async<List<Product>>(
          context,
          title: 'From a Future',
          fetch: () => _shop.search('', answer: _answer),
          builder: (_, items) => _rows(items),
        );

  void _stream() => SmartDialog.stream<Product>(
    context,
    title: 'From a Stream',
    stream: _shop.watch('lamp'),
    resubscribe: () => _shop.watch('lamp'),
    builder: (_, product) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ProductThumb(productImage(product.id, 'coral'), size: 56),
      title: Text(product.title),
      subtitle: Text('Changes every two seconds · ${product.stock} left'),
      trailing: SmartPriceView(price: product.cents / 100, currencyCode: 'USD'),
    ),
  );

  void _livePopup() => SmartProductSheet(
    product: toView(products.first),
    updates: _shop.watch('lamp').map(toView),
  ).open(context);

  void _paged() => SmartBottomSheet.show<void>(
    context,
    title: 'Pages and search',
    snapPoints: const SmartSnapPoints([0.6, 0.95]),
    builder: (_) => _PagedProducts(shop: _shop, answer: () => _answer),
  );

  Future<void> _submit() async {
    final ok = await SmartConfirmDialog(
      title: 'Save the list?',
      message: 'The dialog stays open until the fake server has answered.',
      onConfirm: () async {
        await _shop.search('', answer: _answer);
        return true;
      },
    ).open(context);
    if (ok == true && mounted) {
      await SmartDialog.success(context, title: 'Saved');
    }
  }

  @override
  Widget build(BuildContext context) => DemoScaffold(
    title: 'Dynamic data',
    body: PageList(
      children: [
        ChoiceRow(
          label: 'The fake server answers with',
          values: FakeAnswer.values,
          value: _answer,
          text: (value) => value.name,
          onChanged: (value) {
            setState(() => _answer = value);
            unawaited(_list.refresh());
          },
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(onPressed: _future, child: const Text('Future')),
            FilledButton(onPressed: _stream, child: const Text('Stream')),
            FilledButton(
              onPressed: _livePopup,
              child: const Text('Live product'),
            ),
            FilledButton(
              onPressed: _paged,
              child: const Text('Pages and search'),
            ),
            FilledButton(onPressed: _submit, child: const Text('Submit')),
          ],
        ),
        const SectionTitle('SmartDataBuilder'),
        ValueListenableBuilder(
          valueListenable: _list,
          builder: (_, state, _) => Text(
            'State: ${state.runtimeType.toString().split('<').first}',
            key: const ValueKey('state'),
          ),
        ),
        const SizedBox(height: 8),
        SmartDataBuilder<List<Product>>(
          controller: _list,
          builder: (_, items) => _rows(items),
        ),
        const SectionTitle('Source code'),
        const CodeBlock('''
SmartBottomSheet.async<List<Product>>(
  context,
  title: 'Products',
  fetch: () => repository.products(),
  builder: (context, products) => ProductList(products),
);'''),
      ],
    ),
  );
}

class _PagedProducts extends StatefulWidget {
  const _PagedProducts({required this.shop, required this.answer});

  final FakeShop shop;
  final FakeAnswer Function() answer;

  @override
  State<_PagedProducts> createState() => _PagedProductsState();
}

class _PagedProductsState extends State<_PagedProducts> {
  late final SmartPaginationController<Product> _pages =
      SmartPaginationController(
        fetchPage: (request) =>
            widget.shop.page(request, answer: widget.answer()),
      );

  @override
  void initState() {
    super.initState();
    unawaited(_pages.refresh());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SmartSearchField(onChanged: _pages.search, hint: 'Try "lamp"'),
      const SizedBox(height: 8),
      Expanded(
        child: SmartPagedListView<Product>(
          controller: _pages,
          itemBuilder: (_, product, index) => ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ProductThumb(productImage(product.id, 'forest'), size: 48),
            title: Text('${index + 1}. ${product.title}'),
            subtitle: Text(product.maker),
          ),
        ),
      ),
    ],
  );
}
