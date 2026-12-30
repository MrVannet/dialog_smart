# Accessibility

What the components do:

- Popups are announced as dialogs, with their title. Alerts, errors and changing
  states are read out.
- Focus moves into a popup, stays there and returns afterwards. Escape closes
  popups that can be dismissed. Enter and Space press buttons.
- Controls are at least 48 × 48 logical pixels, or have a target of that size.
- Text can grow to 200% and beyond. Content scrolls and buttons stack.
- Reduced motion leaves only a fade.
- High contrast makes glass opaque.
- States are never shown by colour alone: sold-out options are struck through, and
  badges have icons and words.

What your app has to do:

- Describe pictures: pass `semanticLabel` to `SmartImage` and
  `SmartProductImageGallery`.
- Give colours a name with the `label` of `SmartOption`.
- Check the contrast of your own colours, tints and custom styles.
- Give popups without a title a `semanticLabel`.
- Pass on the "Reduce transparency" setting. See
  [Liquid Glass](liquid_glass.md#opaque-fallback).

The automated tests check contrast, labels and target sizes against Flutter's
guidelines. They cannot show that an app meets WCAG 2.2 AA. Test with VoiceOver,
TalkBack and a keyboard as well.
