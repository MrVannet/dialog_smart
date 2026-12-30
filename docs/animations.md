# Animations

```dart
SmartDialog.success(
  context,
  title: 'Changes saved',
  animation: SmartAnimation.spring,
);
```

Presets: `fade`, `scale`, `slideUp`, `slideDown`, `slideEnd`, `blur`, `spring`,
`bounce`, `elastic` and `none`. `SmartAnimation.presets` has them by name.

Change a preset, or grow a dialog from a button:

```dart
final slow = SmartAnimation.fade.copyWith(
  duration: const Duration(milliseconds: 350),
);

Builder(
  builder: (context) => FilledButton(
    onPressed: () => SmartDialog.show(
      context,
      title: 'Hello',
      animation: SmartAnimation.fromWidget(context),
    ),
    child: const Text('Open'),
  ),
);
```

Defaults for the app:

```dart
const SmartPopupTheme(
  animation: SmartAnimationTheme(
    animation: SmartAnimation.slideUp,
    duration: Duration(milliseconds: 220),
    reverseDuration: Duration(milliseconds: 160),
    haptics: true,
  ),
);
```

Haptics are off by default.

## Effects

- `SmartEntrance` lets rows appear one after another.
- `SmartExpandable` opens and closes a section.
- `SmartAnimatedValue` counts to a new price.
- `SmartCheckmark` draws a check mark.
- `SmartSkeleton` shimmers while something loads.

## Reduced motion

When the system asks for less motion, popups only fade and the other effects are
skipped. `SmartAnimationTheme(respectReducedMotion: false)` turns this off, which
is rarely right.
