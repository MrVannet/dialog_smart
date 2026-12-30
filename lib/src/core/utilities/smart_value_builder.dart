import 'package:flutter/widgets.dart';

/// Holds one value for a subtree, so that dialogs can stay stateless.
class SmartValueBuilder<T> extends StatefulWidget {
  /// Creates a builder that starts with [initial].
  const SmartValueBuilder({
    super.key,
    required this.initial,
    required this.builder,
  });

  /// The first value.
  final T initial;

  /// Builds with the current value and a function to change it.
  final Widget Function(
    BuildContext context,
    T value,
    SmartValueSetter<T> onChanged,
  )
  builder;

  @override
  State<SmartValueBuilder<T>> createState() => _SmartValueBuilderState<T>();
}

class _SmartValueBuilderState<T> extends State<SmartValueBuilder<T>> {
  late T _value = widget.initial;

  void _set(T value) => setState(() => _value = value);

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, SmartValueSetter._(this));
}

/// Reads and changes the value of a [SmartValueBuilder].
class SmartValueSetter<T> {
  const SmartValueSetter._(this._state);

  final _SmartValueBuilderState<T> _state;

  /// The value right now. It can be newer than the one in the last build, when
  /// two taps arrive within one frame.
  T get current => _state._value;

  /// Sets the value.
  void call(T value) => _state._set(value);
}
