import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/progress/domain/progress_tdee_range.dart';

/// Half widths of 90 days whose line stays at 2500 kcal, on the days of the
/// table in F17, counted from 1.
Map<int, double> _widths({
  double? Function(int day)? eaten,
  double? Function(int day)? weight,
  double Function(int day)? measured,
}) {
  final widths = progressTdeeHalfWidths([
    for (var day = 1; day <= 90; day++)
      (
        eatenKcal: eaten == null ? 2200 : eaten(day),
        weightKg: weight == null ? 80 : weight(day),
        tdeeKcal: 2500,
        measuredKcal: measured == null ? 2500 : measured(day),
      ),
  ]);
  return {
    for (final day in [1, 7, 14, 30, 45, 60, 90]) day: widths[day - 1],
  };
}

void _expectRow(Map<int, double> actual, List<double> expected) {
  for (final (index, day) in actual.keys.indexed) {
    expect(actual[day], closeTo(expected[index], 2), reason: 'day $day');
  }
}

void main() {
  test('F17: calm, weighs daily', () {
    _expectRow(_widths(), [384, 388, 352, 232, 196, 190, 189]);
  });

  test('F17: calm, weighs every 7th day', () {
    _expectRow(_widths(weight: (day) => day % 7 == 1 ? 80 : null), [
      384,
      395,
      403,
      354,
      287,
      255,
      241,
    ]);
  });

  test('F17: scale 1.5 kg below and above in turn', () {
    _expectRow(_widths(weight: (day) => day.isOdd ? 78.5 : 81.5), [
      384,
      391,
      386,
      305,
      252,
      233,
      227,
    ]);
  });

  test('F17: loses 0.5 kg a week, weighs every 7th day', () {
    _expectRow(
      _widths(weight: (day) => day % 7 == 1 ? 80 - (day - 1) / 14 : null),
      [384, 395, 403, 354, 287, 255, 241],
    );
  });

  test('F17: logs every second day', () {
    _expectRow(_widths(eaten: (day) => day.isOdd ? 2200 : null), [
      384,
      388,
      354,
      239,
      204,
      197,
      196,
    ]);
  });

  test('F17: never weighs', () {
    _expectRow(_widths(weight: (_) => null), [
      384,
      395,
      408,
      436,
      461,
      484,
      528,
    ]);
  });

  test('F17: weighs daily, stops after day 30', () {
    _expectRow(_widths(weight: (day) => day <= 30 ? 80 : null), [
      384,
      388,
      352,
      232,
      275,
      313,
      377,
    ]);
  });

  test('F17: day values 300 kcal above the line from day 46', () {
    _expectRow(_widths(measured: (day) => day >= 46 ? 2800 : 2500), [
      384,
      388,
      352,
      232,
      196,
      305,
      352,
    ]);
  });
}
