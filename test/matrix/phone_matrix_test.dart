import 'package:flutter/widgets.dart';

import 'matrix.dart';

void main() {
  matrix('small phone', const Size(320, 568));
  matrix('landscape with keyboard', const Size(740, 360), keyboard: 200);
  matrix('phone with keyboard', const Size(390, 844), keyboard: 336);
}
