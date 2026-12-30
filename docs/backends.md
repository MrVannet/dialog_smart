# Firebase and Supabase

The package has no backend code. These examples show where yours goes. Table and
field names are examples: use your own.

## Cloud Firestore

A document as a live dialog:

<!-- compiled with cloud_firestore -->
```dart
Stream<SmartProductData> watchProduct(String id) => FirebaseFirestore.instance
    .collection('products')
    .doc(id)
    .snapshots()
    .where((document) => document.exists)
    .map((document) {
      final data = document.data()!;
      return SmartProductData(
        id: document.id,
        name: data['name'] as String,
        price: data['price'] as num,
        currencyCode: data['currency'] as String?,
        stock: data['stock'] as int?,
      );
    });

Future<void> showLiveProduct(BuildContext context, String id) =>
    SmartDialog.stream<SmartProductData>(
      context,
      stream: watchProduct(id),
      resubscribe: () => watchProduct(id),
      builder: (context, product) => SmartProductCard(product: product),
    );
```

Pages, with the last document as the key:

<!-- compiled with cloud_firestore -->
```dart
SmartPaginationController<String> productNames() {
  const pageSize = 20;
  return SmartPaginationController(
    fetchPage: (request) async {
      var query = FirebaseFirestore.instance
          .collection('products')
          .orderBy('name')
          .limit(pageSize);
      final last = request.key as DocumentSnapshot?;
      if (last != null) query = query.startAfterDocument(last);
      final documents = (await query.get()).docs;
      return SmartPage(
        [for (final document in documents) document['name'] as String],
        nextKey: documents.length < pageSize ? null : documents.last,
      );
    },
  );
}
```

## Supabase

<!-- compiled with supabase_flutter -->
```dart
Future<List<Map<String, dynamic>>> searchProducts(String text) => Supabase
    .instance
    .client
    .from('products')
    .select('id, name, price')
    .ilike('name', '%$text%')
    .limit(20);

Future<Map<String, dynamic>?> pickProduct(BuildContext context) =>
    SmartSearchSheet<Map<String, dynamic>>(
      title: 'Search products',
      onSearch: searchProducts,
      itemLabel: (row) => row['name'] as String,
    ).open(context);
```

## REST

`fetch` takes any function that returns a future. Throw an exception for a failed
request, so that the error state appears:

```dart
SmartBottomSheet.async<List<Product>>(
  context,
  title: 'Products',
  fetch: () => repository.getProducts(),
  builder: (context, products) => ProductListWidget(products: products),
);
```

## Rules

- Check prices, stock, coupons and permissions on the server. What a popup returns
  is a wish of the user, not a fact.
- Show a payment as successful only after your server has confirmed it.
