import 'dart:math' as math;

import 'package:meta/meta.dart';

/// How many days a chart shows.
enum ProgressChartRange {
  /// The last 28 days.
  fourWeeks(28),

  /// The last 90 days.
  threeMonths(90),

  /// Every day.
  all(null);

  new(this.days);

  /// Number of days, or `null` for every day.
  final int? days;
}

/// The part of [count] days that a chart shows.
@immutable
class ProgressChartWindow {
  /// Creates the window of [range] that ends [daysBack] days before the last
  /// day.
  const new({
    required this.count,
    this.range = ProgressChartRange.threeMonths,
    this.daysBack = 0,
  });

  /// Number of days there are.
  final int count;

  /// How many days show.
  final ProgressChartRange range;

  /// Days between the end of the window and the last day.
  final int daysBack;

  /// Number of days that show.
  int get span => math.min(range.days ?? count, count);

  /// Position of the last day that shows.
  int get last => math.max(count - 1 - daysBack, span - 1);

  /// Position of the first day that shows.
  int get first => last - span + 1;

  /// Whether there are earlier days.
  bool get hasEarlier => first > 0;

  /// Whether there are later days.
  bool get hasLater => last < count - 1;

  /// As many days earlier, at most back to the first day.
  ProgressChartWindow get earlier => _back(daysBack + span);

  /// As many days later, at most up to the last day.
  ProgressChartWindow get later => _back(daysBack - span);

  ProgressChartWindow _back(int days) => ProgressChartWindow(
    count: count,
    range: range,
    daysBack: days.clamp(0, count - span),
  );
}
