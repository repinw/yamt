import 'package:flutter/painting.dart';

/// Non-linear text scaling as on Android 14 and later: small font sizes grow
/// more than large ones (2.0 up to 12 sp, 1.2 from 24 sp, in between
/// linear).
class NonLinearTextScaler extends TextScaler {
  /// Creates the scaler.
  const new();

  static double _factor(double fontSize) {
    if (fontSize <= 12) return 2;
    if (fontSize >= 24) return 1.2;
    return 2 + (fontSize - 12) * (1.2 - 2) / 12;
  }

  @override
  double scale(double fontSize) => fontSize * _factor(fontSize);

  @override
  double get textScaleFactor => _factor(14);

  @override
  bool operator ==(Object other) => other is NonLinearTextScaler;

  @override
  int get hashCode => 7;
}
