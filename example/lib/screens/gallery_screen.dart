import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import '../data/demo.dart';
import '../widgets/common.dart';
import '../widgets/settings_sheet.dart';

/// Lists [demos] by group.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, required this.title, required this.demos});

  final String title;
  final List<Demo> demos;

  @override
  Widget build(BuildContext context) {
    final groups = {for (final demo in demos) demo.group};
    return DemoScaffold(
      title: title,
      body: PageList(
        children: [
          for (final group in groups) ...[
            SectionTitle(group),
            Card.outlined(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final demo in demos.where((d) => d.group == group))
                    ListTile(
                      title: Text(demo.name),
                      subtitle: Text(demo.about),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          openScreen(context, ShowcaseScreen(demo: demo)),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Preview, source code and options of one component.
class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key, required this.demo});

  final Demo demo;

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  late final Map<String, bool> _flags = {...widget.demo.flags};
  SmartPopupStyle? _style;
  String? _animation;
  Object? _result;
  bool _hasResult = false;

  void _showResult(Object? result) {
    if (!mounted) return;
    setState(() {
      _result = result;
      _hasResult = true;
    });
  }

  Future<void> _open(Widget popup) async {
    final animation = SmartAnimation.presets[_animation];
    final Future<Object?> result;
    if (popup is SmartDialogWidget) {
      result = popup.open(
        context,
        SmartDialogOptions(style: _style, animation: animation),
      );
    } else {
      result = (popup as SmartSheetWidget).open(
        context,
        SmartSheetOptions(style: _style, animation: animation),
      );
    }
    _showResult(await result);
  }

  @override
  Widget build(BuildContext context) {
    final demo = widget.demo;
    final flags = DemoFlags(_flags);
    final widgetToShow = demo.build(flags);
    final isPopup =
        widgetToShow is SmartDialogWidget || widgetToShow is SmartSheetWidget;
    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Preview'),
        Backdrop(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 420,
              maxHeight: isPopup ? 560 : double.infinity,
            ),
            child: SmartPopupHost(
              onClose: _showResult,
              child: SmartPopupScope(
                style: _style,
                child: isPopup
                    ? widgetToShow
                    : SmartSurface(
                        style: _style ?? context.app.style,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: widgetToShow,
                        ),
                      ),
              ),
            ),
          ),
        ),
        if (isPopup) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _open(widgetToShow),
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(context.tr('Open')),
          ),
          if (_hasResult)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Result: ${_describe(_result)}',
                key: const ValueKey('result'),
              ),
            ),
        ],
      ],
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Customize'),
        ChoiceRow<SmartPopupStyle?>(
          label: 'Style',
          values: [null, ...SmartPopupStyle.values],
          value: _style,
          text: (value) => value == null ? 'Theme' : styleLabel(value),
          onChanged: (value) => setState(() => _style = value),
        ),
        if (isPopup)
          ChoiceRow<String?>(
            label: 'Animation',
            values: [null, ...SmartAnimation.presets.keys],
            value: _animation,
            text: (value) => value ?? 'Theme',
            onChanged: (value) => setState(() => _animation = value),
          ),
        for (final name in _flags.keys)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            value: _flags[name]!,
            onChanged: (value) => setState(() => _flags[name] = value),
          ),
        const SectionTitle('Source code'),
        CodeBlock(
          demo.source(
            flags,
            style: _style,
            animation: SmartAnimation.presets[_animation],
            animationName: _animation,
          ),
        ),
      ],
    );
    final isWide = SmartWindowSize.of(context) == SmartWindowSize.expanded;
    return DemoScaffold(
      title: demo.name,
      body: PageList(
        maxWidth: isWide ? 1080 : 640,
        children: [
          Text(demo.about),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: preview),
                const SizedBox(width: 32),
                Expanded(child: details),
              ],
            )
          else ...[
            preview,
            details,
          ],
        ],
      ),
    );
  }

  String _describe(Object? result) => switch (result) {
    null => 'null (dismissed)',
    SmartProductSelection(:final variant, :final quantity) =>
      '$quantity × ${variant?.id}',
    SmartPaymentMethod(:final id) ||
    SmartShippingMethod(:final id) ||
    SmartAddress(:final id) => id,
    SmartCoupon(:final code) => code,
    SmartReviewDraft(:final rating, :final text) => '$rating stars, "$text"',
    SmartFilterSelection(:final options, :final priceRange) =>
      '$options, $priceRange',
    _ => '$result',
  };
}
