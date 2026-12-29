import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sensors_plus/sensors_plus.dart';

part 'device_force.g.dart';

/// How hard the phone is moved: the acceleration `force` in m/s² without
/// gravity, and the time `at` which the sensor measured it, since any fixed
/// start.
typedef DeviceForce = ({double force, Duration at});

/// The motion of the phone about every 20 ms. The sensor runs only while
/// something listens.
@riverpod
Raw<Stream<DeviceForce>> deviceForce(Ref ref) {
  return userAccelerometerEventStream(
    samplingPeriod: SensorInterval.gameInterval,
  ).map(
    (event) => (
      force: math.sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      ),
      at: Duration(microseconds: event.timestamp.microsecondsSinceEpoch),
    ),
  );
}
