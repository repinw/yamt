import 'dart:math' as math;

import 'package:yamt/core/constants/app_meal_view_constants.dart';

/// Where the number of a meal bar stands.
enum DiaryMealBarSlot {
  /// Inside the eaten part, up to the target.
  eaten,

  /// Inside the part above the target.
  over,

  /// Inside the planned part.
  planned,

  /// On the empty part of the bar.
  tail,
}

/// The parts of the kcal bar of one meal and where its number and the "+N"
/// of its planned and its orange part stand, for a bar `width` dp wide.
///
/// The parts lie side by side: eaten up to the target, then the planned kcal
/// up to the target, then one part above the target for all that is eaten or
/// planned there, then the empty rest. The full bar stands for the larger of
/// eaten plus planned and the target. Without a target the bar draws no part.
///
/// The number stands in the first of these places that works: whole in the
/// eaten part at the size of the text; whole in the eaten part, shrunk as far
/// as needed but not below its size at text size 100 %; whole in the next part
/// with room for it at the size of the text; whole in the widest part, shrunk
/// until it fits. So no border runs through it at any text size.
///
/// A bar with a planned or an orange part is segmented: a gap of `gap` dp
/// stands before each part that follows another one, and takes its width
/// from that part, so every part still ends where its kcal end.
class DiaryMealBarLayout {
  /// Lays out the bar of [eaten] and [planned] kcal against [target], with a
  /// number of [numberWidth] (at [numberWidth100] at text size 100 %, which
  /// is [numberWidth] if not given), a "+N" label of [plannedLabelWidth] in
  /// the planned part and one of [overLabelWidth] above the target. A filled
  /// eaten part is at least [minEatenWidth] wide.
  factory of({
    required double width,
    required int eaten,
    required int planned,
    required int? target,
    required double numberWidth,
    required double plannedLabelWidth,
    double overLabelWidth = 0,
    double? numberWidth100,
    double gap = 0,
    double minEatenWidth = 0,
  }) {
    final hasTarget = target != null && target > 0;
    final goal = hasTarget ? target : 0;
    final plan = hasTarget ? planned : 0;
    // The planned kcal up to the target keep the plan colour; everything
    // above the target is one orange part, eaten or planned.
    final planKcal = math.max(0, math.min(plan, goal - eaten));
    final overKcal = hasTarget ? math.max(0, eaten + plan - goal) : 0;
    final segmented = overKcal > 0 || planKcal > 0;
    final scale = math.max(eaten + plan, goal).toDouble();
    double dp(num kcal) => scale <= 0 ? 0 : width * kcal / scale;
    final eatenWidth = hasTarget && eaten > 0
        ? math.min(width, math.max(dp(math.min(eaten, goal)), minEatenWidth))
        : 0.0;
    // Every part ends where its kcal end; only the eaten part may be wider
    // than its kcal, and then it takes room from the gap and the next part.
    final plannedEnd = planKcal > 0
        ? math.max(eatenWidth, dp(eaten + planKcal))
        : eatenWidth;
    final overEnd = overKcal > 0
        ? math.max(plannedEnd, dp(eaten + plan))
        : plannedEnd;
    final tailEnd = math.max(width, overEnd);
    // The gap before a part that follows another one; none in a bar that is
    // only eaten.
    double gapBefore(double start) => segmented && start > 0 ? gap : 0;
    final plannedStart = math.min(
      eatenWidth + gapBefore(eatenWidth),
      plannedEnd,
    );
    final overStart = math.min(plannedEnd + gapBefore(plannedEnd), overEnd);
    final tailStart = math.min(overEnd + gapBefore(overEnd), tailEnd);
    final plannedWidth = planKcal > 0
        ? math.max(0, plannedEnd - plannedStart).toDouble()
        : 0.0;
    final overWidth = overKcal > 0
        ? math.max(0, overEnd - overStart).toDouble()
        : 0.0;
    final tailWidth = math.max(0, tailEnd - tailStart).toDouble();

    final partWidth = {
      DiaryMealBarSlot.eaten: eatenWidth,
      DiaryMealBarSlot.planned: plannedWidth,
      DiaryMealBarSlot.over: overWidth,
      DiaryMealBarSlot.tail: tailWidth,
    };
    final partStart = {
      DiaryMealBarSlot.eaten: 0.0,
      DiaryMealBarSlot.planned: plannedStart,
      DiaryMealBarSlot.over: overStart,
      DiaryMealBarSlot.tail: tailStart,
    };
    const pad = 2 * AppMealView.barTextPad;
    final smallest = math.min(numberWidth, numberWidth100 ?? numberWidth);
    final DiaryMealBarSlot slot;
    if (eatenWidth + _rounding >= smallest + pad) {
      slot = DiaryMealBarSlot.eaten;
    } else {
      slot = partWidth.keys.firstWhere(
        (part) => partWidth[part]! >= numberWidth + pad,
        orElse: () => partWidth.keys.reduce(
          (widest, part) =>
              partWidth[part]! > partWidth[widest]! ? part : widest,
        ),
      );
    }
    final numberScale =
        (numberWidth <= 0
                ? 1
                : math.min(
                    1,
                    math.max(0, partWidth[slot]! - pad) / numberWidth,
                  ))
            .toDouble();
    final shown = numberWidth * numberScale;
    final numberLeft = slot == DiaryMealBarSlot.tail
        ? tailStart + tailWidth - AppMealView.barTextPad - shown
        : partStart[slot]! + AppMealView.barTextPad;
    // The "+N" stands in the plan-colour part only, beside the number when
    // both fit there with [AppMealView.barTextPad] between them, and is left
    // out otherwise.
    final labelLeft =
        plannedStart +
        plannedWidth -
        AppMealView.barTextPad -
        plannedLabelWidth;
    final showsPlannedLabel =
        planKcal > 0 &&
        plannedWidth >= width * AppMealView.plannedLabelShare &&
        plannedWidth >= plannedLabelWidth + 2 * AppMealView.barTextPad &&
        (numberLeft + shown + AppMealView.barTextPad <= labelLeft ||
            numberLeft >= plannedStart + plannedWidth);
    // The "+N" above the target stands wholly in that part, also beside the
    // number, or is left out.
    final overLabelLeft =
        overStart + overWidth - AppMealView.barTextPad - overLabelWidth;
    final overTextStart = slot == DiaryMealBarSlot.over
        ? numberLeft + shown
        : overStart;
    final showsOverLabel =
        overKcal > 0 && overTextStart + AppMealView.barTextPad <= overLabelLeft;
    return DiaryMealBarLayout._(
      segmented: segmented,
      eatenWidth: eatenWidth,
      overStart: overStart,
      overWidth: overWidth,
      plannedStart: plannedStart,
      plannedWidth: plannedWidth,
      tailStart: tailStart,
      tailWidth: tailWidth,
      numberSlot: slot,
      numberLeft: numberLeft,
      numberScale: numberScale,
      showsPlannedLabel: showsPlannedLabel,
      showsOverLabel: showsOverLabel,
    );
  }

  const new _({
    required this.segmented,
    required this.eatenWidth,
    required this.overStart,
    required this.overWidth,
    required this.plannedStart,
    required this.plannedWidth,
    required this.tailStart,
    required this.tailWidth,
    required this.numberSlot,
    required this.numberLeft,
    required this.numberScale,
    required this.showsPlannedLabel,
    required this.showsOverLabel,
  });

  /// A hair of room against rounding in the measuring of the number.
  static const double _rounding = 0.5;

  /// Whether the bar has a "drüber" or a planned part, so its parts stand
  /// apart by a gap.
  final bool segmented;

  /// Width of the eaten part, up to the target; it starts at the left end.
  final double eatenWidth;

  /// Distance of the part above the target from the left end of the bar.
  final double overStart;

  /// Width of the part above the target.
  final double overWidth;

  /// Distance of the planned part from the left end of the bar.
  final double plannedStart;

  /// Width of the planned part.
  final double plannedWidth;

  /// Distance of the empty rest from the left end of the bar.
  final double tailStart;

  /// Width of the empty rest.
  final double tailWidth;

  /// The part that holds the number.
  final DiaryMealBarSlot numberSlot;

  /// Distance of the number's left end from the left end of the bar.
  final double numberLeft;

  /// How much smaller than at the size of the text the number is drawn, from
  /// its left end; 1 when it is not shrunk.
  final double numberScale;

  /// Whether the planned part carries its "+N".
  final bool showsPlannedLabel;

  /// Whether the part above the target carries its "+N".
  final bool showsOverLabel;
}
