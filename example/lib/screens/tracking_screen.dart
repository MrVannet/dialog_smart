import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import '../widgets/common.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final delivery = DateTime.now().add(const Duration(days: 4));
    return DemoScaffold(
      title: 'Order tracking',
      body: PageList(
        children: [
          Text('DEMO-1001', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          SmartOrderTimeline(steps: app.order.value),
          SliderRow(
            label: 'Progress',
            value: app.orderProgress.toDouble(),
            min: 0,
            max: 3,
            onChanged: (value) => app.setOrderProgress(value.round()),
          ),
          const SizedBox(height: 16),
          SmartActionButton(
            label: app.useSheets
                ? 'SmartOrderTrackingSheet'
                : 'SmartOrderTrackingDialog',
            expand: true,
            onPressed: () => app.useSheets
                ? SmartOrderTrackingSheet(
                    steps: app.order,
                    orderNumber: 'DEMO-1001',
                    estimatedDelivery: delivery,
                  ).open(context)
                : SmartOrderTrackingDialog(
                    steps: app.order,
                    orderNumber: 'DEMO-1001',
                    estimatedDelivery: delivery,
                  ).open(context),
          ),
          const SizedBox(height: 8),
          SmartActionButton(
            label: context.tr('Cancel order'),
            kind: SmartActionKind.danger,
            expand: true,
            onPressed: app.orderProgress > 1
                ? null
                : () async {
                    final reason = await SmartOrderCancelDialog(
                      reasons: const [
                        'Ordered by mistake',
                        'Found it elsewhere',
                        'Takes too long',
                      ],
                      onCancelOrder: (_) async {
                        await Future<void>.delayed(const Duration(seconds: 1));
                        return true;
                      },
                    ).open(context);
                    if (reason != null && context.mounted) {
                      await SmartDialog.success(
                        context,
                        title: 'Order cancelled',
                        message: 'Reason: $reason',
                      );
                    }
                  },
          ),
        ],
      ),
    );
  }
}
