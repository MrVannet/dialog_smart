/// Where a dialog is placed on the screen.
enum SmartDialogLayout {
  /// In the middle of the screen, at a constrained width.
  centered,

  /// Against the end edge, at full height.
  sidePanel,

  /// Over the whole screen.
  fullscreen,
}

/// The edge of the screen at which a floating dialog appears.
enum SmartFloatingPosition {
  /// Below the status bar.
  top,

  /// Above the navigation bar and the keyboard.
  bottom,
}

/// Where a bottom sheet is placed on the screen.
enum SmartSheetLayout {
  /// A bottom sheet on phones, a centred panel on tablets and a side panel on
  /// desktop-sized windows.
  adaptive,

  /// Always at the bottom.
  bottom,

  /// Always in the middle of the screen.
  centered,

  /// Always against the end edge.
  sidePanel,
}

/// Visual weight of a button.
enum SmartActionKind {
  /// Filled with the primary colour.
  primary,

  /// Filled with a soft primary tint.
  tonal,

  /// Outlined.
  outlined,

  /// Text only.
  text,

  /// Text only, in the colour of secondary text.
  muted,

  /// Filled with the error colour, for destructive actions.
  danger,

  /// Filled with the success colour, for positive actions.
  success,

  /// A translucent glass button.
  glass,
}

/// Meaning conveyed by a dialog, badge or icon.
enum SmartTone {
  /// No particular meaning. Uses the primary colour.
  neutral,

  /// Information.
  info,

  /// Something succeeded.
  success,

  /// Something needs attention.
  warning,

  /// Something failed or is destructive.
  error,
}

/// Availability of a product.
enum SmartStockStatus {
  /// Available.
  inStock,

  /// Available, but only a few are left.
  lowStock,

  /// Not available.
  outOfStock,

  /// Can be ordered before it is released.
  preorder,
}
