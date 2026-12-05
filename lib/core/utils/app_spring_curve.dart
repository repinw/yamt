import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';

/// A curve that follows a soft spring from 0 to 1 over [AppDurations.spring]:
/// it moves fast, overshoots a little and settles. Use it with an implicit
/// animation whose duration is [AppDurations.spring]. Its value can pass 1,
/// so clamp it where a value must stay within 0 and 1, such as an opacity.
class AppSpringCurve extends Curve {
  /// Creates the curve.
  const new();

  @override
  double transformInternal(double t) => SpringSimulation(
    Springs.expressiveSlowSpatial,
    0,
    1,
    0,
  ).x(t * AppDurations.spring.inMicroseconds / Duration.microsecondsPerSecond);
}
