import 'package:flutter/foundation.dart';

/// A review that has been written but not sent.
@immutable
class SmartReviewDraft {
  /// Creates a draft.
  const SmartReviewDraft({required this.rating, this.text = ''});

  /// Rating from 1 to 5.
  final double rating;

  /// The text, without spaces around it.
  final String text;
}
