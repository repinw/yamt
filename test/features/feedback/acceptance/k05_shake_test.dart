import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/feedback/domain/shake_detector.dart';

const _push = 16.0;

/// Whether pushes at [times] (ms) count as shaking at any of them.
bool _shakes(List<int> times) {
  return _hits(times).contains(true);
}

/// For each push at [times] (ms), whether it completes a shake. The phone is
/// quiet in between.
List<bool> _hits(List<int> times, {double force = _push}) {
  var detector = const ShakeDetector();
  final hits = <bool>[];
  for (final ms in times) {
    detector = detector.next(force, at: Duration(milliseconds: ms));
    hits.add(detector.isShaken);
    detector = detector.next(0, at: Duration(milliseconds: ms + 20));
  }
  return hits;
}

void main() {
  const examples = <(List<int>, bool)>[
    ([0], false),
    ([0, 300], false),
    ([0, 300, 600], true),
    ([0, 500, 1000], true),
    ([0, 600, 1200], false),
    ([0, 50, 90], false),
    ([0, 600, 1200, 1500], true),
  ];
  for (final (times, shaking) in examples) {
    test('K5: pushes at $times ms are ${shaking ? '' : 'no '}shaking', () {
      expect(_shakes(times), shaking);
    });
  }

  test('K5: a reading of 15 m/s² or less is no push', () {
    expect(_hits([0, 300, 600], force: 15), [false, false, false]);
  });

  test('K5: one hard move that stays above for 500 ms is one push', () {
    var detector = const ShakeDetector();
    for (var ms = 0; ms <= 500; ms += 20) {
      detector = detector.next(_push, at: Duration(milliseconds: ms));
      expect(detector.isShaken, isFalse, reason: '$ms ms');
    }
  });

  test('K5: after a hit the next one needs three new pushes', () {
    expect(_hits([0, 200, 400, 600, 800, 1000]), [
      false,
      false,
      true,
      false,
      false,
      true,
    ]);
  });
}
