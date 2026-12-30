import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../data/samples.dart';
import '../widgets/common.dart';

class AnimationScreen extends StatefulWidget {
  const AnimationScreen({super.key});

  @override
  State<AnimationScreen> createState() => _AnimationScreenState();
}

class _AnimationScreenState extends State<AnimationScreen> {
  int _run = 0;

  void _dialog(SmartAnimation animation) => SmartDialog.success(
    context,
    title: 'Changes saved',
    message: 'The animation of this dialog is the one you chose.',
    confirmText: 'OK',
    animation: animation,
  );

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return DemoScaffold(
      title: 'Animation playground',
      body: PageList(
        children: [
          ChoiceRow(
            label: 'Animation',
            values: SmartAnimation.presets.keys,
            value: app.animation,
            text: (value) => value,
            onChanged: (value) {
              app.update(() => app.animation = value);
              _dialog(SmartAnimation.presets[value]!);
            },
          ),
          SliderRow(
            label: 'Duration',
            value: app.durationMs.toDouble(),
            min: 150,
            max: 700,
            text: '${app.durationMs} ms',
            onChanged: (value) =>
                app.update(() => app.durationMs = value.round()),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () =>
                    _dialog(SmartAnimation.presets[app.animation]!),
                child: const Text('Dialog'),
              ),
              FilledButton.tonal(
                onPressed: () => SmartCartSheet(cart: cart).open(
                  context,
                  SmartSheetOptions(
                    animation: SmartAnimation.presets[app.animation],
                  ),
                ),
                child: const Text('Bottom sheet'),
              ),
              Builder(
                builder: (context) => OutlinedButton(
                  onPressed: () => _dialog(SmartAnimation.fromWidget(context)),
                  child: const Text('Grow from this button'),
                ),
              ),
            ],
          ),
          const SectionTitle('Effects'),
          Row(
            key: ValueKey(_run),
            children: [
              const SmartCheckmark(),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    for (var i = 0; i < 3; i++)
                      SmartEntrance(
                        index: i,
                        child: ListTile(
                          dense: true,
                          leading: const Icon(Icons.auto_awesome),
                          title: Text('Staggered row ${i + 1}'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SmartSkeleton(lines: 2),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _run++),
              icon: const Icon(Icons.replay_rounded),
              label: const Text('Replay'),
            ),
          ),
          const Text(
            'With "Reduce motion" in the settings of the system, popups only '
            'fade.',
          ),
          const SectionTitle('Source code'),
          CodeBlock('''
SmartDialog.success(
  context,
  title: 'Changes saved',
  animation: SmartAnimation.${app.animation}.copyWith(
    duration: const Duration(milliseconds: ${app.durationMs}),
  ),
);'''),
        ],
      ),
    );
  }
}
