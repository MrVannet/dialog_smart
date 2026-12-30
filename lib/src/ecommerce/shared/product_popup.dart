// Internal: not exported by the package.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/material.dart';

import '../../accessibility/smart_accessibility.dart';
import '../../core/enums/smart_enums.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../localization/smart_format.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import '../product/smart_image.dart';
import '../product/smart_product_controller.dart';
import '../product/smart_product_data.dart';
import '../product/smart_product_widgets.dart';
import 'adaptive_popup_frame.dart';

/// How much of a product is shown.
enum ProductPopupKind { details, quickView, variant }

/// The body of the product dialogs and sheets.
class ProductPopup extends StatefulWidget {
  const ProductPopup({
    super.key,
    required this.isSheet,
    required this.kind,
    required this.product,
    this.updates,
    this.selectedOptions,
    this.quantity = 1,
    this.maxQuantity,
    this.showQuantity = true,
    this.confirmText,
    this.onConfirm,
    this.onWishlistChanged,
    this.details,
  });

  final bool isSheet;
  final ProductPopupKind kind;
  final SmartProductData product;
  final Stream<SmartProductData>? updates;
  final Map<String, String>? selectedOptions;
  final int quantity;
  final int? maxQuantity;
  final bool showQuantity;
  final String? confirmText;
  final FutureOr<bool> Function(SmartProductSelection selection)? onConfirm;
  final ValueChanged<bool>? onWishlistChanged;
  final Widget? details;

  @override
  State<ProductPopup> createState() => _ProductPopupState();
}

class _ProductPopupState extends State<ProductPopup> {
  late final SmartProductController _controller = SmartProductController(
    widget.product,
    selectedOptions: widget.selectedOptions,
    quantity: widget.quantity,
    maxQuantity: widget.maxQuantity,
  );
  StreamSubscription<SmartProductData>? _updates;
  late bool _wishlisted = widget.product.isWishlisted;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    // An interrupted live update is no reason to hide the product.
    _updates = widget.updates?.listen(
      _controller.updateProduct,
      onError: (Object _) {},
    );
  }

  @override
  void didUpdateWidget(ProductPopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product != widget.product) {
      _controller.updateProduct(widget.product);
    }
    if (oldWidget.updates != widget.updates) {
      unawaited(_updates?.cancel());
      _listen();
    }
  }

  @override
  void dispose() {
    unawaited(_updates?.cancel());
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final texts = SmartDialogLocalizations.of(context);
      final product = _controller.product;
      final compact = widget.kind == ProductPopupKind.variant;
      final available = _controller.canPurchase;
      return AdaptivePopupFrame<SmartProductSelection>(
        isSheet: widget.isSheet,
        title: compact ? texts.selectOptions : null,
        semanticLabel: product.name,
        maxWidth: 480,
        actions: [
          if (widget.kind == ProductPopupKind.quickView)
            SmartPopupAction(
              label: texts.viewDetails,
              kind: SmartActionKind.outlined,
              resolve: () =>
                  _controller.toSelection(SmartProductAction.viewDetails),
            ),
          SmartPopupAction(
            label: !available
                ? texts.outOfStock
                : widget.confirmText ??
                      (product.isPreorder ? texts.preorder : texts.addToCart),
            isEnabled: available,
            resolve: _controller.toSelection,
            onPressed: widget.onConfirm == null
                ? null
                : () => widget.onConfirm!(_controller.toSelection()),
          ),
        ],
        child: Builder(
          builder: (context) =>
              compact ? _buildCompact(context) : _buildFull(context),
        ),
      );
    },
  );

  Widget _buildPrice(BuildContext context, {double? size}) => SmartPriceView(
    price: _controller.unitPrice,
    originalPrice: _controller.originalPrice,
    currencyCode: _controller.product.currencyCode,
    showDiscount: true,
    style: size == null ? null : TextStyle(fontSize: size),
  );

  Widget _buildStock() => SmartLiveRegion(
    child: SmartStockBadge(
      status: _controller.stockStatus,
      stock: _controller.stock,
    ),
  );

  List<Widget> _buildChoices(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    return [
      if (_controller.product.optionGroups.isNotEmpty)
        SmartVariantSelector(controller: _controller),
      if (widget.showQuantity)
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: theme.spacing.md,
          children: [
            ExcludeSemantics(child: Text(texts.quantity, style: theme.label)),
            SmartQuantityStepper(
              value: _controller.quantity,
              max: _controller.effectiveMaxQuantity,
              onChanged: _controller.canPurchase
                  ? (value) => _controller.quantity = value
                  : null,
            ),
          ],
        ),
      if (widget.showQuantity && _controller.quantity > 1)
        DetailRow(
          label: texts.total,
          value: SmartFormat.of(context)
              .price(_controller.total, _controller.product.currencyCode),
        ),
    ];
  }

  Widget _buildCompact(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.lg,
      children: [
        Row(
          children: [
            SizedBox.square(
              dimension: 88,
              child: SmartImage(image: _controller.images.firstOrNull),
            ),
            SizedBox(width: theme.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_controller.product.name, style: theme.label),
                  SizedBox(height: theme.spacing.xs),
                  _buildPrice(context),
                  SizedBox(height: theme.spacing.xs),
                  _buildStock(),
                ],
              ),
            ),
          ],
        ),
        ..._buildChoices(context),
      ],
    );
  }

  Widget _buildFull(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final product = _controller.product;
    final full = widget.kind == ProductPopupKind.details;
    final subtitle = [?product.brand, if (full) ?product.category].join(' · ');
    final delivery = [
      ?product.shippingInfo,
      if (product.estimatedDelivery != null)
        '${texts.estimatedDelivery}: '
            '${SmartFormat.of(context).date(product.estimatedDelivery!)}',
    ].join('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Keeps the picture clear of the close button of the dialog.
        if (!widget.isSheet) const SizedBox(height: 28),
        Stack(
          children: [
            SmartProductImageGallery(
              images: _controller.images,
              semanticLabel: product.name,
              aspectRatio: full ? 1.35 : 1.6,
            ),
            if (widget.onWishlistChanged != null)
              PositionedDirectional(
                top: 6,
                end: 6,
                child: SmartWishlistButton(
                  isWishlisted: _wishlisted,
                  onChanged: (value) {
                    setState(() => _wishlisted = value);
                    widget.onWishlistChanged!(value);
                  },
                ),
              ),
          ],
        ),
        SizedBox(height: theme.spacing.md),
        if (subtitle.isNotEmpty) Text(subtitle, style: theme.caption),
        Semantics(header: true, child: Text(product.name, style: theme.title)),
        SizedBox(height: theme.spacing.sm),
        Wrap(
          spacing: theme.spacing.md,
          runSpacing: theme.spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _buildPrice(context, size: 22),
            _buildStock(),
            if (product.rating != null)
              SmartRatingView(
                rating: product.rating!,
                reviewCount: product.reviewCount,
              ),
          ],
        ),
        if (product.description != null)
          Padding(
            padding: EdgeInsets.only(top: theme.spacing.md),
            child: Text(
              product.description!,
              style: theme.body,
              maxLines: full ? null : 3,
              overflow: full ? null : TextOverflow.ellipsis,
            ),
          ),
        for (final choice in _buildChoices(context))
          Padding(
            padding: EdgeInsets.only(top: theme.spacing.lg),
            child: choice,
          ),
        if (full && delivery.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: theme.spacing.lg),
            child: DetailBox(
              child: Row(
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    color: theme.colors.onSurfaceMuted,
                  ),
                  SizedBox(width: theme.spacing.md),
                  Expanded(child: Text(delivery, style: theme.caption)),
                ],
              ),
            ),
          ),
        if (widget.details != null)
          Padding(
            padding: EdgeInsets.only(top: theme.spacing.lg),
            child: widget.details,
          ),
      ],
    );
  }
}
