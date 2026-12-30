import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';

import '../../animations/smart_reveal.dart';
import '../../core/enums/smart_enums.dart';
import '../../core/presentation/smart_popup.dart';
import '../../styles/ios/ios_styles.dart';
import '../../styles/smart_popup_style.dart';
import '../../styles/smart_surface.dart';
import '../../themes/smart_popup_theme.dart';
import '../../widgets/smart_action_bar.dart';
import 'smart_dialog_widget.dart';

/// The standard layout of a dialog: icon, title, message, content, actions.
///
/// The content scrolls when there is not enough room; the actions stay
/// visible.
class SmartDialogFrame<T extends Object?> extends StatelessWidget {
  /// Creates a frame.
  const SmartDialogFrame({
    super.key,
    this.badge,
    this.badgeSize = 88,
    this.header,
    this.icon,
    this.title,
    this.message,
    this.child,
    this.actions = const [],
    this.showClose = false,
    this.scrollable = true,
    this.textAlign,
    this.padding,
    this.maxWidth,
    this.style,
    this.semanticLabel,
    this.isAlert = false,
    this.actionErrorText,
  });

  /// A round widget that sits on the top edge of the dialog, half outside.
  ///
  /// The frame draws a ring in the colour of the dialog around it. In a side
  /// panel or on the full screen, it is shown above the title instead.
  final Widget? badge;

  /// Diameter of [badge], including the ring.
  final double badgeSize;

  /// Shown at the top, from edge to edge. Scrolls with the content.
  final Widget? header;

  /// Shown above the title.
  final Widget? icon;

  /// Title.
  final String? title;

  /// Text below the title.
  final String? message;

  /// Content below the text.
  final Widget? child;

  /// Buttons, with the main one last.
  final List<SmartPopupAction<T>> actions;

  /// Whether a close button is shown in the corner.
  final bool showClose;

  /// Whether the frame scrolls [child]. Turn it off if [child] scrolls itself.
  final bool scrollable;

  /// Alignment of the title and message. Centred by default, except for iOS
  /// controls without an icon, where the text starts at the edge.
  final TextAlign? textAlign;

  /// Padding around everything.
  final EdgeInsets? padding;

  /// Widest the dialog gets.
  final double? maxWidth;

  /// Style of this dialog, if it should not follow the options and the theme.
  final SmartPopupStyle? style;

  /// Name of the dialog for screen readers. The title by default.
  final String? semanticLabel;

  /// Whether the dialog interrupts, such as an error.
  final bool isAlert;

  /// Turns an error from an action into a message.
  final String Function(Object error)? actionErrorText;

  @override
  Widget build(BuildContext context) {
    final raw = SmartPopupTheme.raw(context);
    final style =
        this.style ??
        SmartPopupScope.maybeOf(context)?.style ??
        raw.dialog.style ??
        raw.style;
    final spec = style.resolve(context);
    final layout = SmartDialogPlacement.of(context);
    final isRoute = SmartPopup.contains(context);
    final basePadding =
        this.padding ?? raw.dialog.padding ?? EdgeInsets.all(raw.spacing.xl);
    final overlaps = badge != null && layout == SmartDialogLayout.centered;
    final padding = overlaps
        ? basePadding.copyWith(top: badgeSize / 2 + raw.spacing.md)
        : basePadding;

    final surface = SmartSurface(
      style: style,
      radius: raw.dialog.radius,
      borderRadius: switch (layout) {
        SmartDialogLayout.centered => null,
        SmartDialogLayout.fullscreen => (_) => BorderRadius.zero,
        SmartDialogLayout.sidePanel => (radius) => BorderRadiusDirectional.only(
          topStart: radius,
          bottomStart: radius,
        ).resolve(Directionality.of(context)),
      },
      child: Builder(
        builder: (context) => layout == SmartDialogLayout.centered
            ? _buildContent(context, padding)
            : Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: SafeArea(child: _buildContent(context, padding)),
              ),
      ),
    );

    final sized = switch (layout) {
      SmartDialogLayout.fullscreen => SizedBox.expand(child: surface),
      SmartDialogLayout.sidePanel => SizedBox(
        width: raw.bottomSheet.panelWidth,
        height: double.infinity,
        child: surface,
      ),
      SmartDialogLayout.centered => Padding(
        padding: !isRoute || spec.isEdgeToEdge
            ? EdgeInsets.zero
            : raw.dialog.insetPadding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: spec.isEdgeToEdge
                ? double.infinity
                : maxWidth ?? raw.dialog.maxWidth,
          ),
          child: SizedBox(
            width: double.infinity,
            child: overlaps
                ? Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: badgeSize / 2),
                        child: surface,
                      ),
                      _buildBadge(context, style),
                    ],
                  )
                : surface,
          ),
        ),
      ),
    };
    if (!isRoute) return sized;
    return Semantics(
      role: isAlert ? SemanticsRole.alertDialog : SemanticsRole.dialog,
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label:
          semanticLabel ??
          title ??
          MaterialLocalizations.of(context).dialogLabel,
      child: sized,
    );
  }

  Widget _buildBadge(BuildContext context, SmartPopupStyle style) {
    final fade = SmartReveal.maybeOf(context)?.animation;
    final ringed = SmartBrightness(
      style: style,
      child: Builder(
        builder: (context) => Container(
          width: badgeSize,
          height: badgeSize,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color:
                style.resolve(context).color ??
                SmartPopupTheme.of(context).colors.surface,
            shape: BoxShape.circle,
          ),
          child: badge,
        ),
      ),
    );
    // The surface fades itself, so the badge has to as well.
    return fade == null ? ringed : FadeTransition(opacity: fade, child: ringed);
  }

  Widget _buildContent(BuildContext context, EdgeInsets padding) {
    final theme = SmartPopupTheme.of(context);
    final gap = theme.spacing;
    final fills =
        SmartDialogPlacement.of(context) != SmartDialogLayout.centered;
    final icon = fills && badge != null
        ? SizedBox.square(dimension: badgeSize, child: badge)
        : this.icon;
    final textAlign =
        this.textAlign ??
        (theme.usesIosControls &&
                icon == null &&
                badge == null &&
                header == null
            ? TextAlign.start
            : TextAlign.center);
    final centered = textAlign == TextAlign.center;
    final hasHeading = icon != null || title != null || message != null;
    final heading = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[icon, SizedBox(height: gap.lg)],
        if (title != null)
          Padding(
            // Leaves room for the close button.
            padding: showClose
                ? centered && icon == null
                      ? const EdgeInsets.symmetric(horizontal: 32)
                      : const EdgeInsetsDirectional.only(end: 32)
                : EdgeInsets.zero,
            child: Semantics(
              header: true,
              child: Text(title!, style: theme.title, textAlign: textAlign),
            ),
          ),
        if (message != null)
          Padding(
            padding: EdgeInsets.only(top: title == null ? 0 : gap.sm),
            child: Text(message!, style: theme.body, textAlign: textAlign),
          ),
      ],
    );
    final body = [
      if (hasHeading)
        SizedBox(
          width: double.infinity,
          child: Align(
            alignment: centered
                ? Alignment.topCenter
                : AlignmentDirectional.topStart,
            heightFactor: 1,
            child: heading,
          ),
        ),
      if (hasHeading && child != null) SizedBox(height: gap.lg),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // On very low windows, such as a phone in landscape with a keyboard,
        // the actions scroll along instead of covering everything.
        final low = constraints.maxHeight < 300;
        final bar = actions.isEmpty
            ? null
            : Padding(
                padding: EdgeInsets.fromLTRB(
                  low ? 0 : padding.left,
                  gap.lg + 4,
                  low ? 0 : padding.right,
                  low ? 0 : padding.bottom,
                ),
                child: SmartActionBar<T>(
                  actions: actions,
                  errorText: actionErrorText,
                ),
              );
        final insets = bar == null || low
            ? padding
            : padding.copyWith(bottom: 0);
        final padded = Padding(
          padding: insets,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...body,
              if (child != null) scrollable ? child! : Flexible(child: child!),
              if (low) ?bar,
            ],
          ),
        );
        final inner = header == null
            ? padded
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header!,
                  scrollable ? padded : Flexible(child: padded),
                ],
              );
        final content = scrollable
            ? SingleChildScrollView(child: inner)
            : inner;
        return Stack(
          children: [
            Column(
              mainAxisSize: fills ? MainAxisSize.max : MainAxisSize.min,
              children: [
                if (fills)
                  Expanded(child: content)
                else
                  Flexible(child: content),
                if (!low) ?bar,
              ],
            ),
            if (showClose)
              PositionedDirectional(
                top: math.max(4, padding.top - 16),
                end: math.max(4, padding.right - 16),
                child: SmartCloseButton(
                  onPressed: () => SmartPopup.close<Object?>(context),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A round, tinted icon for the top of a popup.
class SmartToneIcon extends StatelessWidget {
  /// Creates an icon.
  const SmartToneIcon({
    super.key,
    required this.icon,
    this.tone = SmartTone.neutral,
    this.size = 64,
  });

  /// The icon.
  final IconData icon;

  /// The meaning, which decides the colour.
  final SmartTone tone;

  /// Diameter.
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = SmartPopupTheme.of(context).colors.forTone(tone);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: size * 0.48),
      ),
    );
  }
}
