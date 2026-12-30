# Dynamic data

## Sources

| Data | Dialog | Bottom sheet |
| --- | --- | --- |
| An object | `SmartDialog.showData` | `SmartBottomSheet.showData` |
| A `Future` | `SmartDialog.async` | `SmartBottomSheet.async` |
| A `Stream` | `SmartDialog.stream` | `SmartBottomSheet.stream` |
| A `Listenable` | `SmartDialog.listenable` | `SmartBottomSheet.listenable` |

```dart
SmartDialog.async<Product>(
  context,
  fetch: () => repository.getProduct(productId),
  style: SmartPopupStyle.liquidGlass,
  builder: (context, product) => ProductDetailsWidget(product: product),
  loadingBuilder: (context) => const SmartSkeleton(),
  errorBuilder: (context, error, retry) => SmartErrorState(
    message: 'Unable to load product',
    onRetry: retry,
  ),
);
```

`fetch` is a function, not a future, so that retry can call it again. For a
stream, pass `resubscribe` to offer a retry:

```dart
SmartDialog.stream<Product>(
  context,
  stream: repository.watchProduct(productId),
  resubscribe: () => repository.watchProduct(productId),
  builder: (context, product) => ProductDetailsWidget(product: product),
);
```

The builders are optional. Without them you get a skeleton, an empty state and
an error with a retry button. The error text is general; the exception is not
shown to people.

## States

`SmartDataState` is sealed. Every state has a class:

| State | Meaning |
| --- | --- |
| `SmartDataInitial` | Nothing has been asked for |
| `SmartDataLoading` | First load |
| `SmartDataSuccess` | Data is there |
| `SmartDataEmpty` | Loaded, but nothing to show |
| `SmartDataFailure` | Failed. The error is shown; older data is in `previous` |
| `SmartDataRefreshing` | Loads again while older data stays visible |
| `SmartDataLoadingMore` | Loads another page |
| `SmartDataSubmitting` | Sends a change |
| `SmartDataSubmitSuccess` | The change was accepted |
| `SmartDataSubmitFailure` | The change failed. The data is kept |

`SmartStateView` shows any of them, whichever state management they come from.

## Controllers

`SmartDataController` loads, refreshes and submits:

```dart
final controller = SmartDataController(
  fetch: () => repository.getProduct(productId),
);
unawaited(controller.load());

SmartDataBuilder<Product>(
  controller: controller,
  builder: (context, product) => ProductDetailsWidget(product: product),
);
```

- An answer that arrives after a newer request is ignored.
- A second `submit` while one is running is refused and returns false.
- Nothing happens after `dispose`, and subscriptions are cancelled.

## Pages

```dart
final pages = SmartPaginationController<Product>(
  fetchPage: (request) async {
    final page = request.key as int? ?? 0;
    final items = await repository.getPage(page, query: request.query);
    return SmartPage(items, nextKey: items.isEmpty ? null : page + 1);
  },
);
unawaited(pages.refresh());

SmartBottomSheet.show<void>(
  context,
  title: 'Products',
  snapPoints: SmartSnapPoints.expandable,
  builder: (context) => SmartPagedListView<Product>(
    controller: pages,
    itemBuilder: (context, product, index) =>
        ListTile(title: Text(product.name)),
  ),
);
```

`nextKey` can be a number, a cursor or a document. Null ends the list. The next
page loads shortly before the end is reached.

## Search

`SmartSearchController.local` filters a list. `SmartSearchController.remote` asks
a server after typing has paused, and ignores late answers. In a sheet:

```dart
final product = await SmartSearchSheet<Product>(
  title: 'Search products',
  onSearch: repository.search,
  itemLabel: (product) => product.name,
).open(context);
```
