import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/utils/app_spring_curve.dart';

void main() {
  const curve = AppSpringCurve();

  test('starts at 0 and ends at 1', () {
    expect(curve.transform(0), 0);
    expect(curve.transform(1), closeTo(1, 0.01));
  });

  test('moves forward at the start and settles near 1', () {
    expect(curve.transform(0.1), greaterThan(0));
    expect(curve.transform(0.9), closeTo(1, 0.05));
  });

  test('overshoots 1 only a little', () {
    var peak = 0.0;
    for (var i = 0; i <= 100; i++) {
      final value = curve.transform(i / 100);
      if (value > peak) peak = value;
    }
    expect(peak, lessThan(1.15));
  });
}
