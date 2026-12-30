import 'dart:async';

import 'package:flutter/material.dart';

import '../../animations/smart_animation.dart';
import '../../animations/smart_popup_transition.dart';
import '../../animations/smart_reveal.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/presentation/smart_popup.dart';
import '../../design_tokens/smart_tokens.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../styles/smart_popup_style.dart';
import '../../styles/smart_surface.dart';
import '../../themes/smart_popup_theme.dart';
import '../general/smart_dialog_options.dart';
import '../general/smart_dialog_widget.dart';

/// A message that floats over the page, with a coloured icon and glow.
///
/// It does not block the page or take the focus, and closes itself after
/// [duration]. People can also swipe it away. Up to three show at a time; the
/// oldest makes room for a new one.
///
/// ```dart
/// SmartDialog.floating(
///   context,
///   tone: SmartTone.success,
///   title: 'Saved',
///   message: 'Your changes are online',
/// );
/// ```
///
/// The result is true when it was tapped, which needs [onTap], and null
/// otherwise. Of the [SmartDialogOptions], `backdrop`, `barrierDismissible`,
/// `layout` and `routeSettings` have no effect, because it is not a route.
class SmartFloatingDialog extends SmartDialogWidget<bool> {
  /// Creates a dialog.
  const SmartFloatingDialog({
    super.key,
    this.tone = SmartTone.info,
    this.title,
    this.message,
    this.icon,
    this.color,
    this.duration = defaultDuration,
    this.position = SmartFloatingPosition.top,
    this.showClose = true,
    this.onTap,
  });

  /// Time after which it closes itself, unless told otherwise.
  static const Duration defaultDuration = Duration(seconds: 4);

  /// The meaning, which decides the colour, icon and general title.
  final SmartTone tone;

  /// Title. A general text by default.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Replaces the icon of [tone].
  final Widget? icon;

  /// Colour of the icon's tile and the glow, if it should not follow [tone].
  final Color? color;

  /// Time after which it closes itself, or null to wait for a person.
  ///
  /// The time stops while it is hovered, touched or focused. It does not run
  /// at all while a screen reader is on.
  final Duration? duration;

  /// Edge of the screen at which it appears.
  final SmartFloatingPosition position;

  /// Whether to show the close button.
  final bool showClose;

  /// Called by a tap on the message, which also closes it.
  final VoidCallback? onTap;

  @override
  SmartPopupController<bool> present(
    BuildContext context, [
    SmartDialogOptions? options,
  ]) {
    final merged = (options ?? const SmartDialogOptions()).merge(
      defaultOptions,
    );
    final navigator = Navigator.of(
      context,
      rootNavigator: merged.useRootNavigator,
    );
    final item = _Item(
      dialog: this,
      animation: merged.animation,
      theme: merged.theme ?? SmartPopupTheme.raw(context),
      style:
          merged.style ??
          (merged.theme == null
              ? SmartPopupScope.maybeOf(context)?.style
              : null),
      themes: InheritedTheme.capture(from: context, to: navigator.context),
    );
    final id = merged.id;
    if (id == null ||
        registerSmartPopup(navigator, id, item.handle, item.closed)) {
      _Stack.of(navigator.overlay!, position).add(item);
    } else {
      item.close();
    }
    return SmartPopupController.fromHandle(item.handle, item.closed);
  }

  @override
  Widget build(BuildContext context) {
    final raw = SmartPopupTheme.raw(context);
    final style =
        SmartPopupScope.maybeOf(context)?.style ??
        raw.dialog.style ??
        raw.style;
    // The tile and the glow are decoration: the title says the same.
    final tint =
        color ??
        switch (tone) {
          SmartTone.neutral => Theme.of(context).colorScheme.primary,
          SmartTone.info => const Color(0xFF93AEFA),
          SmartTone.success => const Color(0xFF6FD6AC),
          SmartTone.warning => const Color(0xFFFDBC6E),
          SmartTone.error => const Color(0xFFFA8F8F),
        };
    final radius = raw.dialog.radius ?? 22;
    return Semantics(
      container: true,
      liveRegion: true,
      explicitChildNodes: true,
      onDismiss: SmartPopup.contains(context)
          ? () => SmartPopup.close(context)
          : null,
      child: _Glow(
        color: tint,
        radius: style.resolve(context).isEdgeToEdge ? 0 : radius,
        // The grey shadows of the style would muddy the glow.
        child: SmartPopupScope(
          theme: raw.copyWith(shadows: SmartShadowTokens.none),
          child: SmartSurface(
            style: style,
            radius: radius,
            child: Builder(builder: (context) => _buildContent(context, tint)),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Color tint) {
    final theme = SmartPopupTheme.of(context);
    final texts = SmartDialogLocalizations.of(context);
    final onTint = tone == SmartTone.neutral && color == null
        ? Theme.of(context).colorScheme.onPrimary
        : Colors.white;
    final text = Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: onTint, size: 28),
              child: Center(child: icon ?? Icon(_icon)),
            ),
          ),
        ),
        SizedBox(width: theme.spacing.lg),
        Expanded(
          child: MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? texts.ofTone(tone),
                  style: theme.label.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.colors.onSurface,
                  ),
                ),
                if (message != null)
                  Text(message!, style: theme.body.copyWith(fontSize: 14)),
              ],
            ),
          ),
        ),
      ],
    );
    final padded = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(14, 14, showClose ? 4 : 14, 14),
      child: text,
    );
    return Row(
      children: [
        Expanded(
          child: onTap == null
              ? padded
              : InkWell(
                  onTap: () {
                    SmartPopup.close(context, true);
                    onTap!();
                  },
                  child: padded,
                ),
        ),
        if (showClose)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: texts.close,
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) =>
                      states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)
                      ? theme.colors.onSurface
                      : theme.colors.onSurfaceMuted,
                ),
                overlayColor: WidgetStatePropertyAll(theme.colors.fill),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              onPressed: () => SmartPopup.close(context),
            ),
          ),
      ],
    );
  }

  IconData get _icon => switch (tone) {
    SmartTone.neutral => Icons.notifications_none_rounded,
    SmartTone.info => Icons.info_outline_rounded,
    SmartTone.success => Icons.done_all_rounded,
    SmartTone.warning => Icons.warning_amber_rounded,
    SmartTone.error => Icons.error_outline_rounded,
  };
}

/// Coloured light around the card. Painted outside it only, so that it does
/// not tint glass.
class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.radius, required this.child});

  final Color color;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _GlowPainter(
      color,
      radius,
      SmartReveal.maybeOf(context)?.animation,
    ),
    child: child,
  );
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.color, this.radius, this.fade) : super(repaint: fade);

  final Color color;
  final double radius;
  final Animation<double>? fade;

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = fade?.value ?? 1;
    if (opacity == 0) return;
    final card = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(card.outerRect.inflate(80))
          ..addRRect(card),
      );
    for (final shadow in [
      BoxShadow(
        color: color.withValues(alpha: 0.55),
        offset: const Offset(0, 10),
        blurRadius: 24,
        spreadRadius: -4,
      ),
      BoxShadow(color: color.withValues(alpha: 0.2), blurRadius: 20),
    ]) {
      canvas.drawRRect(
        card.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint()
          ..color = shadow.color.withValues(alpha: shadow.color.a * opacity),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GlowPainter old) =>
      color != old.color || radius != old.radius || fade != old.fade;
}

/// A floating dialog that is showing or closing.
class _Item extends ChangeNotifier {
  _Item({
    required this.dialog,
    required this.animation,
    required this.theme,
    required this.style,
    required this.themes,
  });

  final SmartFloatingDialog dialog;
  final SmartAnimation? animation;
  final SmartPopupTheme theme;
  final SmartPopupStyle? style;
  final CapturedThemes themes;
  final Completer<bool?> _closed = Completer();

  Future<bool?> get closed => _closed.future;
  bool get isClosed => _closed.isCompleted;

  late final SmartPopupHandle handle = (
    isShowing: () => !isClosed,
    close: close,
  );

  void close([Object? result]) {
    if (isClosed) return;
    _closed.complete(result as bool?);
    notifyListeners();
  }
}

/// The floating dialogs at one edge of an overlay, newest first.
class _Stack extends ChangeNotifier {
  _Stack(this.overlay, this.position);

  factory _Stack.of(OverlayState overlay, SmartFloatingPosition position) =>
      (_all[overlay] ??= {})[position] ??= _Stack(overlay, position);

  static const int _limit = 3;
  static final Expando<Map<SmartFloatingPosition, _Stack>> _all = Expando();

  final OverlayState overlay;
  final SmartFloatingPosition position;
  final List<_Item> items = [];
  OverlayEntry? _entry;

  void add(_Item item) {
    items.insert(0, item);
    items
        .where((item) => !item.isClosed)
        .skip(_limit)
        .toList()
        .forEach((item) => item.close());
    if (_entry == null) {
      overlay.insert(
        _entry = OverlayEntry(builder: (context) => _StackView(stack: this)),
      );
    }
    notifyListeners();
  }

  void remove(_Item item) {
    items.remove(item);
    if (items.isEmpty) {
      _entry
        ?..remove()
        ..dispose();
      _entry = null;
    }
    notifyListeners();
  }
}

class _StackView extends StatelessWidget {
  const _StackView({required this.stack});

  final _Stack stack;

  @override
  Widget build(BuildContext context) {
    final isTop = stack.position == SmartFloatingPosition.top;
    // Nothing here takes touches except the cards, so the page stays usable.
    return DisplayFeatureSubScreen(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: isTop ? 0 : MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          minimum: const EdgeInsets.all(12),
          child: Align(
            alignment: isTop ? Alignment.topCenter : Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              // Cuts off what does not fit on a low screen, without scrolling.
              child: SingleChildScrollView(
                reverse: !isTop,
                primary: false,
                physics: const NeverScrollableScrollPhysics(),
                hitTestBehavior: HitTestBehavior.deferToChild,
                clipBehavior: Clip.none,
                child: ListenableBuilder(
                  listenable: stack,
                  builder: (context, _) => Column(
                    mainAxisSize: MainAxisSize.min,
                    verticalDirection: isTop
                        ? VerticalDirection.down
                        : VerticalDirection.up,
                    children: [
                      for (final item in stack.items)
                        KeyedSubtree(
                          key: ObjectKey(item),
                          child: item.themes.wrap(
                            SmartPopupScope(
                              theme: item.theme,
                              style: item.style,
                              child: _ItemView(stack: stack, item: item),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemView extends StatefulWidget {
  const _ItemView({required this.stack, required this.item});

  final _Stack stack;
  final _Item item;

  @override
  State<_ItemView> createState() => _ItemViewState();
}

class _ItemViewState extends State<_ItemView> with TickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(vsync: this);

  /// How much of [_drag] is left while the card moves back.
  late final AnimationController _held = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );
  late final CurvedAnimation _movement = CurvedAnimation(
    parent: _shown,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  Offset _drag = Offset.zero;

  /// Where a swipe throws the card, from where it was let go.
  Offset? _thrown;
  Timer? _timer;
  bool _started = false;
  bool _hovered = false;
  bool _touched = false;
  bool _focused = false;

  _Item get _item => widget.item;
  bool get _isTop => widget.stack.position == SmartFloatingPosition.top;

  @override
  void initState() {
    super.initState();
    _item.addListener(_leave);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = SmartPopupTheme.of(context);
    _shown
      ..duration = theme.motion(
        _item.animation?.duration ?? const Duration(milliseconds: 380),
      )
      ..reverseDuration = theme.motion(
        _item.animation?.reverseDuration ?? const Duration(milliseconds: 240),
      );
    if (!_started) {
      _started = true;
      if (_item.isClosed) {
        // Closed before the first frame.
        WidgetsBinding.instance.addPostFrameCallback((_) => _leave());
      } else {
        unawaited(_shown.forward());
      }
    }
    _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _item.removeListener(_leave);
    // The overlay is gone, so nobody can close it any more.
    _item.close();
    _movement.dispose();
    _shown.dispose();
    _held.dispose();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (!mounted) return;
    final duration = _item.dialog.duration;
    if (duration == null ||
        _item.isClosed ||
        _hovered ||
        _touched ||
        _focused ||
        MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    _timer = Timer(duration, _item.close);
  }

  Future<void> _leave() async {
    _timer?.cancel();
    if (!mounted) return;
    await _shown.reverse().orCancel.catchError((Object _) {});
    if (mounted) widget.stack.remove(_item);
  }

  void _dragStart(DragStartDetails details) {
    _drag *= _held.value;
    _held.value = 1;
  }

  void _dragUpdate(DragUpdateDetails details) {
    final moved = _drag + details.delta;
    setState(() {
      // Up and down, only towards the edge that it came from.
      _drag = Offset(
        moved.dx,
        _isTop ? moved.dy.clamp(-200, 0) : moved.dy.clamp(0, 200),
      );
    });
  }

  void _dragEnd(DragEndDetails details) {
    final speed = details.velocity.pixelsPerSecond;
    final width = context.size?.width ?? 400;
    final sideways =
        _drag.dx.abs() > width * 0.3 ||
        (speed.dx.abs() > 600 && speed.dx.sign == _drag.dx.sign);
    final away = _isTop ? -1.0 : 1.0;
    final toEdge = _drag.dy.abs() > 32 || speed.dy * away > 600;
    if (sideways || toEdge) {
      _thrown = sideways
          ? Offset(_drag.dx.sign * width, 0)
          : Offset(0, away * 120);
      _item.close();
    } else {
      unawaited(_held.animateTo(0, curve: Curves.easeOutCubic));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduce = SmartPopupTheme.of(context).reduceMotion;
    final animation = _item.animation;
    final slides = animation == null && !reduce;
    final card = SmartPopupTransition(
      animation: _shown,
      spec: animation ?? SmartAnimation.fade,
      child: SmartPopupHost(
        onClose: _item.close,
        child: SizedBox(width: double.infinity, child: _item.dialog),
      ),
    );
    return AnimatedBuilder(
      animation: Listenable.merge([_shown, _held]),
      builder: (context, child) {
        final hidden = 1 - _movement.value;
        final thrown = _thrown;
        var offset = _drag * _held.value;
        if (thrown != null) {
          offset += thrown * hidden;
        } else if (slides) {
          offset += Offset(0, (_isTop ? -110 : 110) * hidden);
        }
        final width = MediaQuery.sizeOf(context).width;
        return Align(
          // Makes room for the others while it comes and goes.
          heightFactor: _movement.value.clamp(0, 1),
          alignment: _isTop ? Alignment.topCenter : Alignment.bottomCenter,
          child: Transform.translate(
            offset: offset,
            child: Transform.rotate(
              angle: reduce ? 0 : (offset.dx / width * 0.3).clamp(-0.3, 0.3),
              child: child,
            ),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.only(top: _isTop ? 0 : 16, bottom: _isTop ? 16 : 0),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (value) {
            _focused = value;
            _restartTimer();
          },
          child: MouseRegion(
            onEnter: (_) {
              _hovered = true;
              _restartTimer();
            },
            onExit: (_) {
              _hovered = false;
              _restartTimer();
            },
            child: Listener(
              onPointerDown: (_) {
                _touched = true;
                _restartTimer();
              },
              onPointerUp: (_) {
                _touched = false;
                _restartTimer();
              },
              onPointerCancel: (_) {
                _touched = false;
                _restartTimer();
              },
              child: GestureDetector(
                onPanStart: _dragStart,
                onPanUpdate: _dragUpdate,
                onPanEnd: _dragEnd,
                child: card,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
