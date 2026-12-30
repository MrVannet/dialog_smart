import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../accessibility/smart_accessibility.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/presentation/smart_popup.dart';
import '../../responsive/smart_window_size.dart';
import '../../themes/smart_popup_theme.dart';
import 'smart_sheet_controller.dart';
import 'smart_sheet_options.dart';

/// Resolves [SmartSheetLayout.adaptive] for the current window.
SmartSheetLayout resolveSheetLayout(
  BuildContext context,
  SmartSheetLayout? layout,
) => switch (layout) {
  null => SmartSheetLayout.bottom,
  SmartSheetLayout.adaptive => switch (SmartWindowSize.of(context)) {
    SmartWindowSize.compact => SmartSheetLayout.bottom,
    SmartWindowSize.medium => SmartSheetLayout.centered,
    SmartWindowSize.expanded => SmartSheetLayout.sidePanel,
  },
  _ => layout,
};

/// Gives the content of a sheet access to the sheet around it.
class SmartSheetScope extends InheritedWidget {
  /// Creates a scope.
  const SmartSheetScope({
    super.key,
    required this.layout,
    required this.isFloating,
    required this.fills,
    required this.showHandle,
    required this.snapIndex,
    required this.scrollController,
    required this.state,
    required super.child,
  });

  /// Where the sheet is placed.
  final SmartSheetLayout layout;

  /// Whether the sheet is detached from the edges.
  final bool isFloating;

  /// Whether the content has to fill a given height.
  final bool fills;

  /// Whether a drag handle is shown.
  final bool showHandle;

  /// The snap point the sheet rests at.
  final int snapIndex;

  /// Hands drags over between the sheet and a scroll view.
  ///
  /// Vertical scroll views without a controller of their own use it
  /// automatically.
  final ScrollController scrollController;

  /// The sheet.
  final SmartSheetHostState state;

  /// The closest scope, or null outside of a sheet.
  static SmartSheetScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SmartSheetScope>();

  @override
  bool updateShouldNotify(SmartSheetScope oldWidget) =>
      layout != oldWidget.layout ||
      isFloating != oldWidget.isFloating ||
      fills != oldWidget.fills ||
      showHandle != oldWidget.showHandle ||
      snapIndex != oldWidget.snapIndex;
}

/// Places a sheet on the screen and moves it with the finger.
class SmartSheetHost extends StatefulWidget {
  /// Creates a host.
  const SmartSheetHost({
    super.key,
    required this.options,
    required this.isFloating,
    required this.isEdgeToEdge,
    required this.child,
  });

  /// The merged options.
  final SmartSheetOptions options;

  /// Whether the sheet is detached from the edges.
  final bool isFloating;

  /// Whether the sheet ignores the maximum width.
  final bool isEdgeToEdge;

  /// The sheet.
  final Widget child;

  @override
  State<SmartSheetHost> createState() => SmartSheetHostState();
}

/// Drag and snap behaviour of a sheet.
///
/// With snap points, [_size] is the visible share of the available height. It
/// may drop below the smallest snap point while the sheet is dragged away; the
/// sheet is then moved down instead of being squeezed.
///
/// Without snap points the sheet is as tall as its content and [_offset] is
/// the distance it was dragged down.
class SmartSheetHostState extends State<SmartSheetHost>
    with TickerProviderStateMixin
    implements SmartSheetDelegate {
  static const double _flingVelocity = 700;

  late final AnimationController _size;
  late final AnimationController _offset;
  late final SmartSheetScrollController _scroll = SmartSheetScrollController(
    this,
  );
  final GlobalKey _sheetKey = GlobalKey();
  double _available = 1;
  int _snapIndex = 0;
  bool _dragging = false;

  SmartSnapPoints? get _snap => widget.options.snapPoints;

  bool get _snaps =>
      _snap != null &&
      resolveSheetLayout(context, widget.options.layout) ==
          SmartSheetLayout.bottom;

  bool get _dismissible => widget.options.isDismissible ?? true;

  /// Whether the sheet can be dragged in its current layout.
  bool get canDrag =>
      (widget.options.isDraggable ?? true) &&
      resolveSheetLayout(context, widget.options.layout) ==
          SmartSheetLayout.bottom;

  bool get _contentDrags => widget.options.dragFromContent ?? true;

  @override
  int get snapCount => _snap?.sizes.length ?? 1;

  @override
  int get snapIndex => _snapIndex;

  @override
  void initState() {
    super.initState();
    assert(
      _snap?.isValid ?? true,
      'Snap points must be ascending shares between 0 and 1.',
    );
    _snapIndex = _snap?.initialIndex ?? 0;
    _size = AnimationController.unbounded(
      vsync: this,
      value: _snap?.sizes[_snapIndex] ?? 1,
    );
    _offset = AnimationController.unbounded(vsync: this);
    widget.options.controller?.attach(this);
  }

  @override
  void didUpdateWidget(SmartSheetHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.options.controller != widget.options.controller) {
      oldWidget.options.controller?.detach(this);
      widget.options.controller?.attach(this);
    }
  }

  @override
  void dispose() {
    widget.options.controller?.detach(this);
    _size.dispose();
    _offset.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Whether a drag in a scroll view should move the sheet instead.
  bool takesScroll(double delta, {required bool atTop}) {
    if (!canDrag || !_contentDrags) return false;
    if (delta > 0) return atTop && (_dismissible || _canShrink);
    if (_snaps) return _size.value < _snap!.sizes.last - 0.001;
    return _offset.value > 0;
  }

  bool get _canShrink => _snaps && _size.value > _snap!.sizes.first + 0.001;

  /// Whether the sheet was moved and has not settled yet.
  bool get isDragging => _dragging;

  /// Moves the sheet by [dy] pixels, downwards when positive.
  void dragBy(double dy) {
    _dragging = true;
    if (_snaps) {
      final lowest = _dismissible ? 0.0 : _snap!.sizes.first;
      _size.value = (_size.value - dy / _available)
          .clamp(lowest, _snap!.sizes.last)
          .toDouble();
    } else {
      // Resists when the sheet cannot be dismissed.
      final step = _dismissible ? dy : dy * 0.25;
      _offset.value = math.max(0, _offset.value + step);
    }
  }

  /// Lets go of the sheet with a [velocity] in pixels per second, downwards
  /// when positive.
  void settle(double velocity) {
    if (!_dragging) return;
    _dragging = false;
    if (!_snaps) {
      final height = _sheetKey.currentContext?.size?.height ?? 1;
      final leaves =
          velocity > _flingVelocity ||
          (velocity > -_flingVelocity && _offset.value > height * 0.35);
      if (_dismissible && leaves && _dismiss()) return;
      _animate(_offset, 0);
      return;
    }
    final sizes = _snap!.sizes;
    final value = _size.value;
    if (_dismissible) {
      final flungAway = velocity > _flingVelocity && value <= sizes.first;
      if ((flungAway || value < sizes.first * 0.6) && _dismiss()) return;
    }
    var target = 0;
    if (velocity > _flingVelocity) {
      target = math.max(0, sizes.lastIndexWhere((size) => size < value));
    } else if (velocity < -_flingVelocity) {
      target = sizes.indexWhere((size) => size > value);
      if (target < 0) target = sizes.length - 1;
    } else {
      for (var i = 1; i < sizes.length; i++) {
        if ((sizes[i] - value).abs() < (sizes[target] - value).abs()) {
          target = i;
        }
      }
    }
    snapTo(target);
  }

  /// Closes the sheet as the person asked for. Returns false when something
  /// inside, such as a running action, prevents it.
  bool _dismiss() {
    final route = ModalRoute.of(context);
    if (route?.popDisposition == RoutePopDisposition.doNotPop) return false;
    close();
    return true;
  }

  @override
  void close([Object? result]) => SmartPopup.close<Object?>(context, result);

  @override
  Future<void> snapTo(int index) async {
    if (!mounted || !_snaps) return;
    final target = index.clamp(0, snapCount - 1);
    final changed = target != _snapIndex;
    _snapIndex = target;
    if (changed) SmartAccessibility.selectionClick(context);
    await _animate(_size, _snap!.sizes[target]);
    if (changed && mounted) {
      setState(() {});
      widget.options.controller?.notifySettled();
    }
  }

  Future<void> _animate(AnimationController controller, double target) async {
    if (SmartAccessibility.reduceMotion(context)) {
      controller.value = target;
      return;
    }
    await controller
        .animateTo(
          target,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        )
        .orCancel
        .catchError((Object _) {}, test: (error) => error is TickerCanceled);
  }

  /// Adds vertical dragging to [child].
  Widget dragArea({required Widget child}) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onVerticalDragStart: (_) {
      _size.stop();
      _offset.stop();
    },
    onVerticalDragUpdate: (details) => dragBy(details.primaryDelta!),
    onVerticalDragEnd: (details) => settle(details.primaryVelocity!),
    onVerticalDragCancel: () => settle(0),
    // The handle offers the same actions to screen readers.
    excludeFromSemantics: true,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final sheet = theme.theme.bottomSheet;
    final options = widget.options;
    final media = MediaQuery.of(context);
    final layout = resolveSheetLayout(context, options.layout);
    final atBottom = layout == SmartSheetLayout.bottom;
    final panel = layout == SmartSheetLayout.sidePanel;
    final floating = widget.isFloating;
    final margin = floating ? sheet.floatingMargin : 0.0;
    final keyboard = media.viewInsets.bottom;

    Widget content = SmartSheetScope(
      layout: layout,
      isFloating: floating,
      fills: _snaps || panel,
      showHandle: atBottom && (options.showHandle ?? canDrag),
      snapIndex: _snapIndex,
      scrollController: _scroll,
      state: this,
      child: PrimaryScrollController(
        controller: _scroll,
        automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
        child: KeyedSubtree(key: _sheetKey, child: widget.child),
      ),
    );
    if (canDrag && _contentDrags) content = dragArea(child: content);
    final sheetContent = content;

    final positioned = LayoutBuilder(
      builder: (context, constraints) {
        _available = math.max(1, constraints.maxHeight);
        final maxWidth = widget.isEdgeToEdge && atBottom
            ? double.infinity
            : options.maxWidth ??
                  (atBottom ? sheet.maxWidth : sheet.panelWidth);
        final maxHeight = math.min(
          options.maxHeight ?? double.infinity,
          panel
              ? _available
              : _available * (_snaps ? 1 : sheet.maxHeightFactor),
        );
        final minHeight = math.min(options.minHeight ?? 0.0, maxHeight);
        return AnimatedBuilder(
          animation: Listenable.merge([_size, _offset]),
          builder: (context, child) {
            var offset = _offset.value;
            var low = minHeight;
            var high = maxHeight;
            if (_snaps) {
              final visible = _size.value * _available;
              final smallest = _snap!.sizes.first * _available;
              low = high = math
                  .max(visible, smallest)
                  .clamp(minHeight, maxHeight)
                  .toDouble();
              offset = math.max(0, smallest - visible);
            } else if (panel) {
              low = high;
            }
            return Align(
              alignment: switch (layout) {
                SmartSheetLayout.sidePanel => AlignmentDirectional.centerEnd,
                SmartSheetLayout.centered => Alignment.center,
                _ => Alignment.bottomCenter,
              },
              child: Transform.translate(
                offset: Offset(0, offset),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: maxWidth,
                    minHeight: low,
                    maxHeight: high,
                  ),
                  child: SizedBox(width: double.infinity, child: child),
                ),
              ),
            );
          },
          child: sheetContent,
        );
      },
    );

    final safe = media.viewPadding;
    return DisplayFeatureSubScreen(
      child: AnimatedPadding(
        duration: theme.motion(const Duration(milliseconds: 150)),
        curve: Curves.easeOut,
        padding: EdgeInsets.fromLTRB(
          margin + (panel && !floating ? 0 : safe.left),
          panel && !floating ? 0 : math.max(safe.top, margin),
          margin + (panel && !floating ? 0 : safe.right),
          // Above the keyboard, or above the home indicator when floating.
          keyboard > 0
              ? keyboard + margin
              : floating || layout == SmartSheetLayout.centered
              ? math.max(safe.bottom, margin)
              : 0,
        ),
        child: MediaQuery(
          data: media.copyWith(
            viewInsets: media.viewInsets.copyWith(bottom: 0),
            // An attached sheet pads its own content at the bottom, so its
            // background reaches the edge of the screen.
            padding: EdgeInsets.only(
              top: panel && !floating ? safe.top : 0,
              right: panel && !floating ? safe.right : 0,
              bottom:
                  atBottom && !floating && keyboard == 0 ||
                      panel && !floating && keyboard == 0
                  ? safe.bottom
                  : 0,
            ),
          ),
          child: positioned,
        ),
      ),
    );
  }
}

/// Scroll controller that passes drags on to a sheet when the content cannot
/// scroll any further.
class SmartSheetScrollController extends ScrollController {
  /// Creates a controller for the sheet of [host].
  SmartSheetScrollController(this.host);

  /// The sheet.
  final SmartSheetHostState host;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SheetScrollPosition(
    host: host,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({
    required this.host,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final SmartSheetHostState host;

  @override
  void applyUserOffset(double delta) {
    if (host.takesScroll(delta, atTop: pixels <= minScrollExtent)) {
      updateUserScrollDirection(
        delta > 0 ? ScrollDirection.forward : ScrollDirection.reverse,
      );
      host.dragBy(delta);
    } else {
      super.applyUserOffset(delta);
    }
  }

  @override
  void goBallistic(double velocity) {
    if (host.isDragging) {
      host.settle(-velocity);
      super.goBallistic(0);
    } else {
      super.goBallistic(velocity);
    }
  }
}
