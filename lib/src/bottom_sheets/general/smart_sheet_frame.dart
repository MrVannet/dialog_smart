import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';

import '../../core/constants/smart_defaults.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/presentation/smart_popup.dart';
import '../../localization/smart_dialog_localizations.dart';
import '../../styles/smart_popup_style.dart';
import '../../styles/smart_surface.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import 'smart_sheet_host.dart';

/// The standard layout of a sheet: handle, header, content, footer.
///
/// The header and footer stay in place while the content scrolls.
class SmartSheetFrame<T extends Object?> extends StatelessWidget {
  /// Creates a frame.
  const SmartSheetFrame({
    super.key,
    this.title,
    this.subtitle,
    this.header,
    this.trailing,
    required this.child,
    this.footer,
    this.actions = const [],
    this.scrollable = false,
    this.showClose = false,
    this.padding,
    this.style,
    this.semanticLabel,
    this.actionErrorText,
  });

  /// Title.
  final String? title;

  /// Text below the title.
  final String? subtitle;

  /// Shown below the title, above the scrolling content.
  final Widget? header;

  /// Shown at the end of the title row.
  final Widget? trailing;

  /// The content. It may be a scroll view; see [scrollable] otherwise.
  final Widget child;

  /// Shown below the scrolling content, above [actions].
  final Widget? footer;

  /// Buttons, with the main one last.
  final List<SmartPopupAction<T>> actions;

  /// Whether the frame makes [child] scroll. Turn it on for content that is
  /// not a scroll view but may be taller than the screen.
  final bool scrollable;

  /// Whether a close button is shown. Always shown in side panels, which
  /// cannot be dragged away.
  final bool showClose;

  /// Padding around the content.
  final EdgeInsets? padding;

  /// Style of this sheet, if it should not follow the options and the theme.
  final SmartPopupStyle? style;

  /// Name of the sheet for screen readers. The title by default.
  final String? semanticLabel;

  /// Turns an error from an action into a message.
  final String Function(Object error)? actionErrorText;

  @override
  Widget build(BuildContext context) {
    final raw = SmartPopupTheme.raw(context);
    final style =
        this.style ??
        SmartPopupScope.maybeOf(context)?.style ??
        raw.bottomSheet.style ??
        raw.style;
    final scope = SmartSheetScope.maybeOf(context);
    final attached = scope != null && !scope.isFloating;
    final surface = SmartSurface(
      style: style,
      radius: raw.bottomSheet.radius,
      borderRadius: switch (scope?.layout) {
        SmartSheetLayout.bottom when attached => (
          radius,
        ) => BorderRadius.vertical(top: radius),
        SmartSheetLayout.sidePanel when attached =>
          (radius) =>
              BorderRadiusDirectional.horizontal(start: radius)
                  .resolve(Directionality.of(context)),
        _ => null,
      },
      child: Builder(builder: (context) => _buildContent(context, scope)),
    );
    if (!SmartPopup.contains(context)) return surface;
    return Semantics(
      role: SemanticsRole.dialog,
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label:
          semanticLabel ??
          title ??
          MaterialLocalizations.of(context).dialogLabel,
      child: surface,
    );
  }

  Widget _buildContent(BuildContext context, SmartSheetScope? scope) {
    final theme = SmartPopupTheme.of(context);
    final gap = theme.spacing;
    final fills = scope?.fills ?? false;
    final side = gap.xl - 4;
    final closable = showClose || scope?.layout == SmartSheetLayout.sidePanel;
    final hasTitle =
        title != null || subtitle != null || closable || trailing != null;

    Widget top = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scope?.showHandle ?? false)
          SmartDragHandle(scope: scope)
        else
          SizedBox(height: gap.lg),
        if (hasTitle)
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              side,
              0,
              closable ? side - 12 : side,
              gap.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        Semantics(
                          header: true,
                          child: Text(title!, style: theme.title),
                        ),
                      if (subtitle != null)
                        Text(subtitle!, style: theme.caption),
                    ],
                  ),
                ),
                ?trailing,
                if (closable)
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    color: theme.colors.onSurfaceMuted,
                    tooltip: SmartDialogLocalizations.of(context).close,
                    onPressed: () => SmartPopup.close<Object?>(context),
                  ),
              ],
            ),
          ),
        if (header != null)
          Padding(
            padding: EdgeInsets.fromLTRB(side, 0, side, gap.md),
            child: header,
          ),
      ],
    );
    // The top always moves the sheet, even if the content does not.
    if (scope != null && scope.state.canDrag) {
      top = scope.state.dragArea(child: top);
    }

    final hasFooter = footer != null || actions.isNotEmpty;
    final inner =
        padding ??
        EdgeInsets.fromLTRB(side, 0, side, hasFooter ? gap.sm : side);
    final Widget body = scrollable
        ? SingleChildScrollView(padding: inner, child: child)
        : Padding(padding: inner, child: child);

    final column = Column(
      mainAxisSize: fills ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        top,
        if (fills)
          Expanded(child: body)
        else
          Flexible(
            child: theme.reduceMotion
                ? body
                : AnimatedSize(
                    duration: theme.motion(const Duration(milliseconds: 200)),
                    curve: theme.animation.curve,
                    alignment: Alignment.topCenter,
                    child: body,
                  ),
          ),
        if (hasFooter)
          Container(
            padding: EdgeInsets.fromLTRB(side, gap.md, side, gap.lg),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: theme.colors.outline)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?footer,
                if (footer != null && actions.isNotEmpty)
                  SizedBox(height: gap.md),
                if (actions.isNotEmpty)
                  SmartActionBar<T>(
                    actions: actions,
                    errorText: actionErrorText,
                  ),
              ],
            ),
          ),
      ],
    );
    // On very low windows, such as a phone in landscape with a keyboard, the
    // header and footer leave no room for the content. The whole sheet then
    // scrolls at a height that is still usable. The widgets are the same in
    // both cases, so a focused search field keeps its focus.
    final usable = 360 * math.min(2, MediaQuery.textScalerOf(context).scale(1));
    return SafeArea(
      top: scope?.layout == SmartSheetLayout.sidePanel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = math.max(constraints.maxHeight, usable).toDouble();
          return SingleChildScrollView(
            primary: false,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: fills ? height : 0,
                maxHeight: height,
              ),
              child: column,
            ),
          );
        },
      ),
    );
  }
}

/// The small bar at the top of a sheet.
///
/// It is also a button: a tap moves the sheet to the next snap point, so the
/// sheet can be resized with a keyboard or a screen reader.
class SmartDragHandle extends StatelessWidget {
  /// Creates a handle for the sheet of [scope].
  const SmartDragHandle({super.key, required this.scope});

  /// The sheet, or null for a purely visual handle.
  final SmartSheetScope? scope;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final sheet = theme.theme.bottomSheet;
    final texts = SmartDialogLocalizations.of(context);
    final bar = Center(
      child: Container(
        width: sheet.handleSize.width,
        height: sheet.handleSize.height,
        decoration: BoxDecoration(
          color:
              sheet.handleColor ??
              theme.colors.onSurfaceMuted.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(sheet.handleSize.height),
        ),
      ),
    );
    final state = scope?.state;
    if (state == null || state.snapCount < 2) {
      return ExcludeSemantics(child: SizedBox(height: 28, child: bar));
    }
    final index = scope!.snapIndex;
    final expanded = index == state.snapCount - 1;
    void toggle() => state.snapTo(expanded ? 0 : index + 1);
    return Semantics(
      container: true,
      button: true,
      label: texts.dragHandle,
      expanded: expanded,
      onTapHint: expanded ? texts.collapse : texts.expand,
      onIncrease: expanded ? null : () => state.snapTo(index + 1),
      onDecrease: index == 0 ? null : () => state.snapTo(index - 1),
      child: InkResponse(
        onTap: toggle,
        containedInkWell: true,
        child: SizedBox(
          // The visible bar is small, the target is not.
          height: SmartDefaults.minTouchTarget,
          child: bar,
        ),
      ),
    );
  }
}
