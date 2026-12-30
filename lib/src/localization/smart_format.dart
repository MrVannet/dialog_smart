import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../themes/smart_popup_theme.dart';

/// Formats numbers, prices and dates for the current locale.
class SmartFormat {
  SmartFormat._(this._context, this._locale);

  /// The formats for [context].
  factory SmartFormat.of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context)?.toString();
    return SmartFormat._(
      context,
      intl.Intl.verifiedLocale(
            locale,
            intl.NumberFormat.localeExists,
            onFailure: (_) => 'en',
          ) ??
          'en',
    );
  }

  final BuildContext _context;
  final String _locale;

  /// A number, with at most [decimals] decimal places.
  String number(num value, {int decimals = 1}) =>
      (intl.NumberFormat.decimalPattern(
        _locale,
      )..maximumFractionDigits = decimals).format(value);

  /// A fraction as a percentage: 0.25 becomes 25%.
  String percent(double fraction) =>
      intl.NumberFormat.percentPattern(_locale).format(fraction);

  /// A price. Without a [currencyCode] no symbol is added.
  String price(num amount, String? currencyCode) {
    final custom = SmartPopupTheme.raw(_context).priceFormatter;
    if (custom != null) return custom(_context, amount, currencyCode);
    return currencyCode == null
        ? number(amount, decimals: 2)
        : intl.NumberFormat.simpleCurrency(
            locale: _locale,
            name: currencyCode,
          ).format(amount);
  }

  /// A date, such as Jan 15, 2026.
  String date(DateTime value) =>
      MaterialLocalizations.of(_context).formatMediumDate(value);

  /// A date with its time.
  String dateTime(DateTime value) =>
      '${date(value)}, ${MaterialLocalizations.of(_context).formatTimeOfDay(TimeOfDay.fromDateTime(value))}';
}
