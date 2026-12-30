import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/strings.dart';
import 'common.dart';

/// The settings of the demo, in a sheet of the package.
Future<void> showSettings(BuildContext context) => SmartBottomSheet.show<void>(
  context,
  title: context.readApp.locale.languageCode == 'km' ? 'ការកំណត់' : 'Settings',
  scrollable: true,
  options: const SmartSheetOptions(id: 'settings'),
  builder: (_) => const SettingsPanel(),
);

class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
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
          label: 'Language',
          values: const ['en', 'km'],
          value: app.locale.languageCode,
          text: (value) => value == 'en' ? 'English' : 'ខ្មែរ',
          onChanged: (value) => app.setLocale(Locale(value)),
        ),
        ChoiceRow(
          label: 'Shop popups',
          values: const [true, false],
          value: app.useSheets,
          text: (value) => value ? 'Bottom sheet' : 'Dialog',
          onChanged: (value) => app.update(() => app.useSheets = value),
        ),
        ChoiceRow(
          label: 'Animation',
          values: SmartAnimation.presets.keys,
          value: app.animation,
          text: (value) => value,
          onChanged: (value) => app.update(() => app.animation = value),
        ),
        ChoiceRow(
          label: 'Window',
          values: PreviewWindow.values,
          value: app.window,
          text: (value) => switch (value) {
            PreviewWindow.full => 'Full',
            PreviewWindow.mobile => 'Mobile',
            PreviewWindow.tablet => 'Tablet',
            PreviewWindow.desktop => 'Desktop',
          },
          onChanged: (value) => app.update(() => app.window = value),
        ),
        Text(
          context.tr('Fictional products. Payments are mocked.'),
          style: context.smartTheme.caption,
        ),
      ],
    );
  }
}

String styleLabel(SmartPopupStyle style) => switch (style.name) {
  'material3' => 'Material 3',
  'ios' => 'iOS',
  'material3Expressive' => 'M3 Expressive',
  'liquidGlass' => 'Liquid Glass',
  'glassmorphism' => 'Glassmorphism',
  'premiumDark' => 'Premium dark',
  'edgeToEdge' => 'Edge to edge',
  final name => name[0].toUpperCase() + name.substring(1),
};
