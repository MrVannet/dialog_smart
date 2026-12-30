/// Default values shared by the components.
abstract final class SmartDefaults {
  /// Smallest width and height of anything that can be tapped.
  static const double minTouchTarget = 48;

  /// Default time to wait after typing before a search runs.
  static const Duration searchDebounce = Duration(milliseconds: 300);

  /// Fonts tried for Khmer text after the app's own font.
  static const List<String> khmerFontFallback = [
    'NotoSansKhmer',
    'Noto Sans Khmer',
    'Khmer Sangam MN',
    'Khmer UI',
    'Leelawadee UI',
  ];
}
