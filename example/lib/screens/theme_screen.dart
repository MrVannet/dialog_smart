import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../data/samples.dart';
import '../widgets/common.dart';
import '../widgets/settings_sheet.dart';

class ThemeScreen extends StatelessWidget {
  const ThemeScreen({super.key});

  static const _seeds = {
    'Indigo': Color(0xFF4F46E5),
    'Teal': Color(0xFF0D9488),
    'Rose': Color(0xFFE11D48),
    'Amber': Color(0xFFD97706),
  };

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return DemoScaffold(
      title: 'Theme playground',
      body: PageList(
        children: [
          Backdrop(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: SmartPopupHost(
                onClose: (_) {},
                child: const SmartConfirmDialog(
                  icon: Icon(Icons.palette_outlined),
                  title: 'Your theme',
                  message: 'Every popup of the app follows these settings.',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () =>
                    SmartProductDialog(product: product).open(context),
                child: const Text('Dialog'),
              ),
              FilledButton.tonal(
                onPressed: () => SmartCartSheet(cart: cart).open(context),
                child: const Text('Bottom sheet'),
              ),
            ],
          ),
          const SectionTitle('Customize'),
          ChoiceRow(
            label: 'Style',
            values: SmartPopupStyle.values,
            value: app.style,
            text: styleLabel,
            onChanged: (value) => app.update(() => app.style = value),
          ),
          ChoiceRow(
            label: 'Appearance',
            values: Brightness.values.reversed,
            value: app.brightness,
            text: (value) => value == Brightness.light ? 'Light' : 'Dark',
            onChanged: (value) => app.update(() => app.brightness = value),
          ),
          ChoiceRow(
            label: 'Colour',
            values: _seeds.keys,
            value: _seeds.keys.firstWhere((key) => _seeds[key] == app.seed),
            text: (value) => value,
            onChanged: (value) => app.update(() => app.seed = _seeds[value]!),
          ),
          SliderRow(
            label: 'Corner radius',
            value: app.radius,
            min: 0,
            max: 40,
            onChanged: (value) => app.update(() => app.radius = value),
          ),
          SliderRow(
            label: 'Backdrop blur',
            value: app.backdropBlur,
            min: 0,
            max: 12,
            onChanged: (value) => app.update(() => app.backdropBlur = value),
          ),
          const SectionTitle('Liquid Glass'),
          SliderRow(
            label: 'Intensity',
            value: app.glassIntensity,
            min: 0,
            max: 1,
            onChanged: (value) => app.update(() => app.glassIntensity = value),
          ),
          SliderRow(
            label: 'Blur',
            value: app.glassBlur,
            min: 0,
            max: 40,
            onChanged: (value) => app.update(() => app.glassBlur = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Reduce transparency'),
            value: app.reduceTransparency,
            onChanged: (value) =>
                app.update(() => app.reduceTransparency = value),
          ),
          const SectionTitle('Source code'),
          CodeBlock('''
MaterialApp(
  theme: ThemeData(
    colorSchemeSeed: ${_seeds.entries.firstWhere((e) => e.value == app.seed).value.toCode()},
    extensions: const [
      SmartPopupTheme(
        style: SmartPopupStyle.${app.style.name},
        radius: SmartRadiusTokens(popup: ${app.radius.round()}),
        backdrop: SmartBackdrop(blur: ${app.backdropBlur.round()}),
        glass: SmartGlassTheme(
          intensity: ${app.glassIntensity.toStringAsFixed(2)},
          blur: ${app.glassBlur.round()},
          reduceTransparency: ${app.reduceTransparency},
        ),
      ),
    ],
  ),
)'''),
        ],
      ),
    );
  }
}

extension on Color {
  String toCode() =>
      'Color(0x${toARGB32().toRadixString(16).toUpperCase().padLeft(8, '0')})';
}
