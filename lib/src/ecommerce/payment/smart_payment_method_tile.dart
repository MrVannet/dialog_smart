import 'package:flutter/material.dart';

import '../../widgets/smart_selectable_tile.dart';
import '../checkout/smart_checkout_data.dart';

/// A payment method to choose.
class SmartPaymentMethodTile extends StatelessWidget {
  /// Creates a tile.
  const SmartPaymentMethodTile({
    super.key,
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  /// What to show.
  final SmartPaymentMethod method;

  /// Whether the method is chosen.
  final bool isSelected;

  /// Called on a tap. Ignored for methods that are not enabled.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SmartSelectableTile(
    title: method.label,
    subtitle: method.description == null ? null : Text(method.description!),
    leading: method.icon ?? const Icon(Icons.credit_card_rounded),
    isSelected: isSelected,
    isOutlined: true,
    onTap: method.isEnabled ? onTap : null,
  );
}
