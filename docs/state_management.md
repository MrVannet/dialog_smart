# State management

The package does not depend on a state management library. Any of them works in
two ways.

**Map your state** to a `SmartDataState` and let `SmartStateView` show it.

**Put the provider above the content** of the popup. A popup is a new route, so
it does not see providers that are inside the page which opened it.

## Cubit

<!-- compiled with flutter_bloc -->
```dart
class ProductCubit extends Cubit<SmartDataState<Product>> {
  ProductCubit(this._repository) : super(const SmartDataInitial());

  final ProductRepository _repository;

  Future<void> load(String id) async {
    emit(const SmartDataLoading());
    try {
      final product = await _repository.getProduct(id);
      if (!isClosed) emit(SmartDataSuccess(product));
    } on Exception catch (error, stackTrace) {
      if (!isClosed) emit(SmartDataFailure(error, stackTrace: stackTrace));
    }
  }
}

Future<void> showProduct(BuildContext context, String id) =>
    SmartBottomSheet.show<void>(
      context,
      builder: (_) => BlocProvider(
        create: (context) =>
            ProductCubit(context.read<ProductRepository>())..load(id),
        child: BlocBuilder<ProductCubit, SmartDataState<Product>>(
          builder: (context, state) => SmartStateView<Product>(
            state: state,
            onRetry: () => context.read<ProductCubit>().load(id),
            builder: (context, product) => Text(product.name),
          ),
        ),
      ),
    );
```

`context.read<ProductRepository>()` works here when the repository is provided
above `MaterialApp`.

## BLoC

For a bloc that exists already, pass it on with `BlocProvider.value`. Open popups
from a `BlocListener`, never from `build`:

<!-- compiled with flutter_bloc -->
```dart
sealed class CartEvent {}

final class CartCleared extends CartEvent {}

class CartBloc extends Bloc<CartEvent, int> {
  CartBloc() : super(3) {
    on<CartCleared>((event, emit) => emit(0));
  }
}

class CartListener extends StatelessWidget {
  const CartListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<CartBloc, int>(
    listenWhen: (before, now) => before > 0 && now == 0,
    listener: (context, _) =>
        SmartDialog.success(context, title: 'Your cart is empty'),
    child: child,
  );
}

Future<void> askToClear(BuildContext context) async {
  final bloc = context.read<CartBloc>();
  final clear = await SmartDialog.confirm(context, title: 'Empty the cart?');
  if (clear) bloc.add(CartCleared());
}
```

## ChangeNotifier and ValueNotifier

```dart
SmartBottomSheet.listenable<ValueNotifier<int>>(
  context,
  listenable: counter,
  title: 'Counter',
  builder: (context, counter) => Text('${counter.value}'),
);
```

The cart, checkout and tracking popups take a `ValueListenable`, so that they stay
up to date while they are open.

## Other libraries

With Riverpod, GetX, MobX or signals, use their consumer widget inside the
`builder`. There is nothing to configure.
