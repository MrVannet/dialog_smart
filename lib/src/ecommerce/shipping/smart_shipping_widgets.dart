import 'package:flutter/material.dart';

import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_selectable_tile.dart';
import '../checkout/smart_checkout_data.dart';

/// A shipping method to choose.
class SmartShippingMethodTile extends StatelessWidget {
  /// Creates a tile.
  const SmartShippingMethodTile({
    super.key,
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  /// What to show.
  final SmartShippingMethod method;

  /// Whether the method is chosen.
  final bool isSelected;

  /// Called on a tap. Ignored for methods that are not enabled.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texts = SmartDialogLocalizations.of(context);
    final format = SmartFormat.of(context);
    final date = method.estimatedDelivery;
    final details = [
      ?method.description,
      if (date != null) '${texts.estimatedDelivery}: ${format.date(date)}',
    ];
    return SmartSelectableTile(
      title: method.label,
      subtitle: details.isEmpty ? null : Text(details.join('\n')),
      leading: method.icon ?? const Icon(Icons.local_shipping_outlined),
      trailing: Text(
        method.price == 0
            ? texts.free
            : format.price(method.price, method.currencyCode),
      ),
      isSelected: isSelected,
      isOutlined: true,
      onTap: method.isEnabled ? onTap : null,
    );
  }
}

/// An address, to show or to choose.
class SmartAddressCard extends StatelessWidget {
  /// Creates a card.
  const SmartAddressCard({
    super.key,
    required this.address,
    this.isSelected = false,
    this.onTap,
    this.onEdit,
  });

  /// What to show.
  final SmartAddress address;

  /// Whether the address is chosen.
  final bool isSelected;

  /// Called on a tap. Without it the card only shows the address.
  final VoidCallback? onTap;

  /// Called by the edit button, which is hidden without it.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final title = [
      ?address.label,
      if (address.isDefault) texts.defaultLabel,
    ].join(' · ');
    final details = [
      if (title.isNotEmpty) address.name,
      address.address,
      ?address.phone,
    ].join('\n');
    final edit = onEdit == null
        ? null
        : IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            tooltip: texts.edit,
            onPressed: onEdit,
          );
    if (onTap != null) {
      final tile = SmartSelectableTile(
        title: title.isEmpty ? address.name : title,
        subtitle: Text(details),
        leading: const Icon(Icons.location_on_outlined),
        isSelected: isSelected,
        isOutlined: true,
        onTap: onTap,
      );
      // Beside the tile, so that it stays a button of its own.
      return edit == null
          ? tile
          : Row(
              children: [
                Expanded(child: tile),
                Material(type: MaterialType.transparency, child: edit),
              ],
            );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.location_on_outlined, color: theme.colors.onSurfaceMuted),
        SizedBox(width: theme.spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.isEmpty ? address.name : title, style: theme.label),
              Text(details, style: theme.caption),
            ],
          ),
        ),
        if (edit != null)
          Material(type: MaterialType.transparency, child: edit),
      ],
    );
  }
}
