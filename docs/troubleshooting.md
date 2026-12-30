# Troubleshooting

**The popup uses another style than my theme.** Add `SmartPopupTheme` to the
`extensions` of both `theme` and `darkTheme`.

**A provider is not found inside a popup.** A popup is a route of its own. Put the
provider above `MaterialApp`, or pass it on inside the `builder`. See
[State management](state_management.md).

**"Navigator operation requested with a context that does not include a
Navigator".** The `context` is above `MaterialApp`. Use one from a page, for example
from a `Builder`.

**A popup opens again and again.** It is opened in `build`. Open it from a callback
or a listener. An `id` in the options is a second line of defence.

**The dialog stays open after a tap.** `onPressed`, `onConfirm` or `onSubmit`
returned false or threw.

**The content of a sheet does not scroll together with the sheet.** Let the list
use the primary scroll controller: do not give it a `controller` of its own.

**"Vertical viewport was given unbounded height".** The sheet has
`scrollable: true` and contains a list. Remove `scrollable`, or set
`shrinkWrap: true` on a short list.

**Glass looks grey.** There is nothing colourful behind it, or high contrast or
`reduceTransparency` is on.

**`SmartAnimation` is imported from two packages.** `datetime_smart` has a class
with the same name. Hide one of them:

<!-- not compiled: needs the other package -->
```dart
import 'package:datetime_smart/datetime_smart.dart' hide SmartAnimation;
import 'package:dialog_smart/dialog_smart.dart';
```

**Hero does not fly into a popup.** Flutter only animates heroes between page
routes.
