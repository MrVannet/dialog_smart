import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import '../screens/cart_screen.dart';
import 'settings_sheet.dart';

void openScreen(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// A scaffold with the settings and the cart.
class DemoScaffold extends StatelessWidget {
  const DemoScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
    this.showCart = false,
  });

  final String title;
  final Widget body;
  final Widget? bottom;
  final bool showCart;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr(title)),
      actions: [
        if (showCart)
          IconButton(
            tooltip: context.tr('Shopping cart'),
            onPressed: () => openScreen(context, const CartScreen()),
            icon: Badge(
              isLabelVisible: context.app.itemCount > 0,
              label: Text('${context.app.itemCount}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
          ),
        IconButton(
          tooltip: context.tr('Settings'),
          onPressed: () => showSettings(context),
          icon: const Icon(Icons.tune_rounded),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(top: false, child: body),
    bottomNavigationBar: bottom,
  );
}

/// Scrolling content with a readable width.
class PageList extends StatelessWidget {
  const PageList({super.key, required this.children, this.maxWidth = 760});

  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = ((box.maxWidth - maxWidth) / 2).clamp(20.0, double.infinity);
      return ListView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 32),
        children: children,
      );
    },
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 24, 0, 12),
    child: Semantics(
      header: true,
      child: Text(
        context.tr(text),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
  );
}

/// One choice out of a few.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.values,
    required this.value,
    required this.text,
    required this.onChanged,
  });

  final String label;
  final Iterable<T> values;
  final T value;
  final String Function(T value) text;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr(label), style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final option in values)
              ChoiceChip(
                label: Text(context.tr(text(option))),
                selected: option == value,
                showCheckmark: false,
                onSelected: (_) => onChanged(option),
              ),
          ],
        ),
      ],
    ),
  );
}

class SliderRow extends StatelessWidget {
  const SliderRow({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.text,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String? text;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        flex: 2,
        child: Text(
          context.tr(label),
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
      Expanded(
        flex: 4,
        child: Slider(
          value: value,
          min: min,
          max: max,
          semanticFormatterCallback: (value) =>
              '$label ${value.toStringAsFixed(max > 2 ? 0 : 2)}',
          onChanged: onChanged,
        ),
      ),
      SizedBox(
        width: 56,
        child: Text(
          text ?? value.toStringAsFixed(max > 2 ? 0 : 2),
          textAlign: TextAlign.end,
        ),
      ),
    ],
  );
}

/// Dart code that can be copied.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: const Color(0xFF17171F),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFC7D2FE),
            ),
            onPressed: () async {
              final copied = context.tr('Copied');
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: code));
              messenger.showSnackBar(SnackBar(content: Text(copied)));
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(context.tr('Copy')),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            code,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontFamilyFallback: ['Menlo', 'Consolas', 'Courier'],
              fontSize: 12.5,
              height: 1.5,
              color: Color(0xFFE4E4E7),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Colourful area behind previews, so that glass has something to show.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.primaryContainer,
              colors.tertiaryContainer,
              colors.secondaryContainer,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Reminds that nothing is paid.
class MockNotice extends StatelessWidget {
  const MockNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.science_outlined, color: colors.onTertiaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'MOCK PAYMENT. No provider is contacted and no money is moved.',
              style: TextStyle(color: colors.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// A [SmartImage] of a product for lists of the app.
class ProductThumb extends StatelessWidget {
  const ProductThumb(this.image, {super.key, this.size = 72});

  final ImageProvider image;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: SmartImage(image: image),
  );
}
