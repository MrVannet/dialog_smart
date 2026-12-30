import 'package:flutter/material.dart';

import '../accessibility/smart_accessibility.dart';
import '../core/constants/smart_defaults.dart';
import '../themes/smart_popup_theme.dart';

/// A row that can be chosen, with a radio mark or a checkbox.
class SmartSelectableTile extends StatelessWidget {
  /// Creates a tile.
  const SmartSelectableTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    required this.isSelected,
    required this.onTap,
    this.isMultiple = false,
    this.isOutlined = false,
    this.showMark = true,
  });

  /// Main text.
  final String title;

  /// Text or widget below the title.
  final Widget? subtitle;

  /// Shown before the text.
  final Widget? leading;

  /// Shown after the text, before the mark.
  final Widget? trailing;

  /// Whether the tile is chosen.
  final bool isSelected;

  /// Called on a tap. Null disables the tile.
  final VoidCallback? onTap;

  /// Whether several tiles can be chosen at once.
  final bool isMultiple;

  /// Whether the tile has a border, for cards such as payment methods.
  final bool isOutlined;

  /// Whether the radio mark or checkbox is shown.
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final theme = SmartPopupTheme.of(context);
    final colors = theme.colors;
    final enabled = onTap != null;
    final ios = theme.usesIosControls;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(theme.radius.md),
      side: isOutlined
          ? BorderSide(
              color: isSelected
                  ? colors.primary
                  : ios
                  ? Colors.transparent
                  : colors.outline,
              width: isSelected ? 2 : 1,
            )
          : BorderSide.none,
    );
    return MergeSemantics(
      child: Semantics(
        enabled: enabled,
        button: true,
        checked: isMultiple ? isSelected : null,
        selected: isMultiple ? null : isSelected,
        inMutuallyExclusiveGroup: !isMultiple,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Material(
            type: MaterialType.transparency,
            child: AnimatedContainer(
              duration: theme.motion(const Duration(milliseconds: 160)),
              decoration: ShapeDecoration(
                shape: shape,
                color: ios
                    ? (isOutlined ? colors.fill : Colors.transparent)
                    : isSelected
                    ? colors.primary.withValues(alpha: 0.10)
                    : Colors.transparent,
              ),
              child: InkWell(
                customBorder: shape,
                onTap: enabled
                    ? () {
                        SmartAccessibility.selectionClick(context);
                        onTap!();
                      }
                    : null,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: SmartDefaults.minTouchTarget + 4,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        if (leading != null) ...[
                          IconTheme.merge(
                            data: IconThemeData(color: colors.onSurface),
                            child: leading!,
                          ),
                          SizedBox(width: theme.spacing.md),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: ios
                                    ? theme.label.copyWith(
                                        fontSize: 17,
                                        fontWeight: isOutlined
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      )
                                    : theme.label,
                              ),
                              if (subtitle != null)
                                DefaultTextStyle.merge(
                                  style: theme.caption,
                                  child: subtitle!,
                                ),
                            ],
                          ),
                        ),
                        if (trailing != null) ...[
                          SizedBox(width: theme.spacing.sm),
                          DefaultTextStyle.merge(
                            style: theme.label,
                            child: trailing!,
                          ),
                        ],
                        if (showMark) ...[
                          SizedBox(width: theme.spacing.md),
                          Icon(
                            ios
                                ? (isMultiple
                                      ? (isSelected
                                            ? Icons.check_circle_rounded
                                            : Icons.circle_outlined)
                                      : Icons.check_rounded)
                                : isMultiple
                                ? (isSelected
                                      ? Icons.check_box_rounded
                                      : Icons.check_box_outline_blank_rounded)
                                : (isSelected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded),
                            size: ios ? 24 : 22,
                            color: isSelected
                                ? colors.primary
                                // iOS only marks the chosen row.
                                : ios && !isMultiple
                                ? Colors.transparent
                                : colors.onSurfaceMuted,
                          ),
                        ],
                      ],
                    ),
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
