import 'dart:async';
import 'dart:math' as math;

import 'package:dialog_smart/dialog_smart.dart';

import 'catalog.dart';

/// What the fake server answers, for trying out the states.
enum FakeAnswer { success, empty, error, slow }

/// Stands in for a server. Everything happens in memory.
class FakeShop {
  const FakeShop({this.latency = const Duration(milliseconds: 900)});

  final Duration latency;

  Future<void> _wait(FakeAnswer answer) async {
    await Future<void>.delayed(
      answer == FakeAnswer.slow ? latency * 5 : latency,
    );
    if (answer == FakeAnswer.error) throw Exception('The fake server is down');
  }

  Future<Product> product(
    String id, {
    FakeAnswer answer = FakeAnswer.success,
  }) async {
    await _wait(answer);
    return products.firstWhere((product) => product.id == id);
  }

  Future<List<Product>> search(
    String query, {
    FakeAnswer answer = FakeAnswer.success,
  }) async {
    await _wait(answer);
    if (answer == FakeAnswer.empty) return const [];
    final text = query.toLowerCase();
    return [
      for (final product in products)
        if ('${product.title} ${product.maker} ${product.kind}'
            .toLowerCase()
            .contains(text))
          product,
    ];
  }

  /// Pages of a long list made of the catalogue.
  Future<SmartPage<Product>> page(
    SmartPageRequest request, {
    FakeAnswer answer = FakeAnswer.success,
  }) async {
    final found = await search(request.query, answer: answer);
    final number = request.key as int? ?? 0;
    return SmartPage(
      found,
      nextKey: number < 4 && found.isNotEmpty ? number + 1 : null,
    );
  }

  /// Price and stock that change every two seconds.
  Stream<Product> watch(String id) async* {
    final random = math.Random(7);
    var product = products.firstWhere((product) => product.id == id);
    yield product;
    while (true) {
      await Future<void>.delayed(const Duration(seconds: 2));
      product = product.copyWith(
        cents: math.max(500, product.cents + (random.nextInt(9) - 4) * 100),
        stock: math.max(0, product.stock + random.nextInt(5) - 2),
      );
      yield product;
    }
  }

  /// Pretends to pay. The result depends only on the chosen mock method.
  Future<SmartPaymentResult> mockPayment(
    SmartPaymentMethod method,
    num amount,
  ) async {
    await Future<void>.delayed(latency * 1.5);
    return switch (method.id) {
      'success' => SmartPaymentConfirmed(
        reference: 'MOCK-1001',
        amount: amount,
        currencyCode: 'USD',
        paidAt: DateTime.now(),
        methodLabel: method.label,
      ),
      'pending' => const SmartPaymentPending(
        message: 'Mock result: the transfer has not arrived.',
      ),
      _ => const SmartPaymentDeclined(
        message: 'Mock result: the card was declined.',
        code: 'MOCK-DECLINED',
      ),
    };
  }
}
