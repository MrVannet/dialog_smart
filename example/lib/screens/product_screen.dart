import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import '../data/catalog.dart';
import '../widgets/common.dart';
import 'shop_actions.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  late final SmartProductController _controller = SmartProductController(
    toView(widget.product),
  );
  final List<SmartReviewDraft> _reviews = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _quickLook() async {
    final app = context.readApp;
    final product = app.view(widget.product);
    void wish(bool value) => app.setWishlisted(product.id, value);
    final selection = app.useSheets
        ? await SmartProductSheet(
            product: product,
            onWishlistChanged: wish,
          ).open(context)
        : await SmartProductDialog(
            product: product,
            onWishlistChanged: wish,
          ).open(context);
    if (selection != null && mounted) await added(context, selection);
  }

  Future<void> _review() async {
    final app = context.readApp;
    final name = widget.product.title;
    final review = app.useSheets
        ? await SmartReviewSheet(productName: name).open(context)
        : await SmartReviewDialog(productName: name).open(context);
    if (review != null && mounted) {
      setState(() => _reviews.insert(0, review));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final product = app.view(widget.product);
    final theme = context.smartTheme;
    final isWide = SmartWindowSize.of(context) == SmartWindowSize.expanded;
    final gallery = ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => SmartProductImageGallery(
        images: _controller.images,
        semanticLabel: product.name,
        aspectRatio: 1,
      ),
    );
    final info = ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${product.brand} · ${product.category}', style: theme.caption),
          Row(
            children: [
              Expanded(child: Text(product.name, style: theme.title)),
              SmartWishlistButton(
                isWishlisted: product.isWishlisted,
                onChanged: (value) => app.setWishlisted(product.id, value),
              ),
            ],
          ),
          SmartPriceView(
            price: _controller.unitPrice,
            originalPrice: _controller.originalPrice,
            currencyCode: 'USD',
            showDiscount: true,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SmartRatingView(
                rating: product.rating!,
                reviewCount: product.reviewCount,
              ),
              SmartStockBadge(
                status: _controller.stockStatus,
                stock: _controller.stock,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(product.description!, style: theme.body),
          const SizedBox(height: 16),
          SmartVariantSelector(controller: _controller),
          const SizedBox(height: 16),
          SmartActionBar<void>(
            actions: [
              SmartPopupAction(
                label: context.tr('Choose options'),
                kind: SmartActionKind.outlined,
                closes: false,
                onPressed: () async {
                  await _quickLook();
                  return true;
                },
              ),
              SmartPopupAction(
                label: context.smartTexts.addToCart,
                isEnabled: _controller.canPurchase,
                closes: false,
                onPressed: () async {
                  await added(context, _controller.toSelection());
                  return true;
                },
              ),
            ],
          ),
          SectionTitle(context.tr('Reviews')),
          for (final review in _reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SmartReviewCard(
                author: 'You',
                rating: review.rating,
                text: review.text,
                date: DateTime.now(),
              ),
            ),
          SmartReviewCard(
            author: 'Sample reviewer',
            rating: product.rating!,
            text: 'Written for this demo. Not a real review.',
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _review,
            icon: const Icon(Icons.rate_review_outlined),
            label: Text(context.tr('Write a review')),
          ),
        ],
      ),
    );
    return DemoScaffold(
      title: product.name,
      showCart: true,
      body: PageList(
        maxWidth: isWide ? 1080 : 560,
        children: [
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: gallery),
                const SizedBox(width: 40),
                Expanded(child: info),
              ],
            )
          else ...[
            gallery,
            const SizedBox(height: 20),
            info,
          ],
        ],
      ),
    );
  }
}
