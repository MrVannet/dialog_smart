import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

/// Every result a payment can have, without a payment.
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) => DemoScaffold(
    title: 'Payment demo',
    body: PageList(
      children: [
        const MockNotice(),
        const SectionTitle('Choose what the mock answers'),
        for (final method in paymentMethods)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SmartActionButton(
              label: method.label,
              kind: SmartActionKind.tonal,
              expand: true,
              onPressed: () async {
                final result = await SmartDialog.whileLoading(
                  context,
                  () => context.readApp.shop.mockPayment(method, 122.4),
                  message: 'Mock payment',
                );
                if (context.mounted) await showMockResult(context, result);
              },
            ),
          ),
        const SectionTitle('Source code'),
        const CodeBlock('''
// Your server decides about the result. The package only shows it.
final SmartPaymentResult result = await SmartDialog.whileLoading(
  context,
  () => payments.charge(order),
);
if (!context.mounted) return;
final next = await SmartDialog.paymentResult(context, result);'''),
      ],
    ),
  );
}
