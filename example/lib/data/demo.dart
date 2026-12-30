import 'package:dialog_smart/dialog_smart.dart';
import 'package:flutter/widgets.dart';

/// Chosen values of the switches of a [Demo].
class DemoFlags {
  const DemoFlags(this._values);

  final Map<String, bool> _values;

  bool operator [](String name) => _values[name]!;

  /// [code] when the switch is on, for source code.
  String when(String name, String code) => this[name] ? '\n  $code' : '';
}

/// A component with its preview, its source code and its options.
class Demo {
  const Demo({
    required this.name,
    required this.about,
    required this.group,
    this.flags = const {},
    required this.build,
    required this.code,
  });

  final String name;
  final String about;
  final String group;

  /// Switches and their first values.
  final Map<String, bool> flags;

  /// A [SmartDialogWidget], a [SmartSheetWidget] or an ordinary widget.
  final Widget Function(DemoFlags flags) build;

  /// Dart code that creates the widget.
  final String Function(DemoFlags flags) code;

  /// The code including how it is opened.
  String source(
    DemoFlags flags, {
    SmartPopupStyle? style,
    SmartAnimation? animation,
    String? animationName,
  }) {
    final widget = build(flags);
    final options = [
      if (style != null) 'style: SmartPopupStyle.${style.name},',
      if (animation != null) 'animation: SmartAnimation.$animationName,',
    ].join('\n    ');
    if (widget is SmartDialogWidget || widget is SmartSheetWidget) {
      final type = widget is SmartDialogWidget
          ? 'SmartDialogOptions'
          : 'SmartSheetOptions';
      final arguments = options.isEmpty
          ? 'context'
          : '\n  context,\n  const $type(\n    $options\n  ),\n';
      return 'final result = await ${code(flags)}.open($arguments);';
    }
    if (style == null) return code(flags);
    return 'SmartPopupScope(\n  style: SmartPopupStyle.${style.name},\n'
        '  child: ${code(flags).replaceAll('\n', '\n  ')},\n)';
  }
}
