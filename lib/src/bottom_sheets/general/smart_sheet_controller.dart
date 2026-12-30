import 'package:flutter/foundation.dart';

/// What a [SmartSheetController] can do with the sheet it is attached to.
abstract interface class SmartSheetDelegate {
  /// Number of snap points; 1 for sheets that are as tall as their content.
  int get snapCount;

  /// The snap point the sheet rests at or moves to.
  int get snapIndex;

  /// Moves to a snap point.
  Future<void> snapTo(int index);

  /// Closes the sheet.
  void close([Object? result]);
}

/// Moves and closes a sheet from code.
///
/// Notifies its listeners when the sheet settles at another snap point.
/// Dispose it when it is no longer needed.
class SmartSheetController extends ChangeNotifier {
  SmartSheetDelegate? _delegate;

  /// Whether a sheet is using this controller.
  bool get isAttached => _delegate != null;

  /// The current snap point, or null when no sheet is attached.
  int? get snapIndex => _delegate?.snapIndex;

  /// Whether the sheet is at its largest snap point.
  bool get isExpanded =>
      _delegate != null && _delegate!.snapIndex == _delegate!.snapCount - 1;

  /// Moves to the snap point at [index].
  Future<void> snapTo(int index) async => _delegate?.snapTo(index);

  /// Moves to the largest snap point.
  Future<void> expand() async => _delegate?.snapTo(_delegate!.snapCount - 1);

  /// Moves to the smallest snap point.
  Future<void> collapse() async => _delegate?.snapTo(0);

  /// Closes the sheet with [result].
  void close([Object? result]) => _delegate?.close(result);

  /// Called by the sheet when it appears.
  @internal
  void attach(SmartSheetDelegate delegate) => _delegate = delegate;

  /// Called by the sheet when it is gone.
  @internal
  void detach(SmartSheetDelegate delegate) {
    if (_delegate == delegate) _delegate = null;
  }

  /// Called by the sheet when it settles.
  @internal
  void notifySettled() => notifyListeners();
}
