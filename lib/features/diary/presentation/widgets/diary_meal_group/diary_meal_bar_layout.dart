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

  /// Right-aligned in the bar, because no single part holds it.
  end,
}

/// The parts of the kcal bar of one meal and where its number and the "+N"
/// of its planned part stand, for a bar `width` dp wide.
///
/// The parts lie side by side: eaten up to the target, then what is above
/// the target, then the planned part, then the empty rest. The full bar
/// stands for the larger of eaten plus planned and the target. Without a
/// target the bar draws no part.
///
/// A bar with a "drüber" or a planned part is segmented: a gap of `gap` dp
/// stands before each part that follows another one, and takes its width
/// from that part, so every part still ends where its kcal end.
class DiaryMealBarLayout {
  /// Lays out the bar of [eaten] and [planned] kcal against [target], with a
  /// number of [numberWidth] and a "+N" label of [plannedLabelWidth]. A
  /// filled eaten part is at least [minEatenWidth] wide.
  factory of({
    required double width,
    required int eaten,
    required int planned,
    required int? target,
    required double numberWidth,
    required double plannedLabelWidth,
    double gap = 0,
    double minEatenWidth = 0,
  }) {
    final hasTarget = target != null && target > 0;
    final goal = hasTarget ? target : 0;
    final plan = hasTarget ? planned : 0;
    final isOver = hasTarget && eaten > goal;
    final segmented = isOver || plan > 0;
    final scale = math.max(eaten + plan, goal).toDouble();
    double dp(num kcal) => scale <= 0 ? 0 : width * kcal / scale;
    final eatenWidth = hasTarget && eaten > 0
        ? math.min(width, math.max(dp(math.min(eaten, goal)), minEatenWidth))
        : 0.0;
    // Every part ends where its kcal end; only the eaten part may be wider
    // than its kcal, and then it takes room from the gap and the next part.
    final overEnd = isOver ? math.max(eatenWidth, dp(eaten)) : eatenWidth;
    final plannedEnd = plan > 0 ? math.max(overEnd, dp(eaten + plan)) : overEnd;
    final tailEnd = math.max(width, plannedEnd);
    // The gap before a part that follows another one; none in a bar that is
    // only eaten.
    double gapBefore(double start) => segmented && start > 0 ? gap : 0;
    final overStart = math.min(eatenWidth + gapBefore(eatenWidth), overEnd);
    final plannedStart = math.min(overEnd + gapBefore(overEnd), plannedEnd);
    final tailStart = math.min(plannedEnd + gapBefore(plannedEnd), tailEnd);
    final overWidth = isOver
        ? math.max(0, overEnd - overStart).toDouble()
        : 0.0;
    final plannedWidth = plan > 0
        ? math.max(0, plannedEnd - plannedStart).toDouble()
        : 0.0;
    final tailWidth = math.max(0, tailEnd - tailStart).toDouble();

    // The first part that holds the number whole. Over the target the number
    // stays where the eating is; otherwise it stands in the filled part when
    // that is wide, else after it.
    final order = isOver
        ? const [
            DiaryMealBarSlot.eaten,
            DiaryMealBarSlot.over,
            DiaryMealBarSlot.planned,
          ]
        : eatenWidth >= width * AppMealView.numberInsideShare
        ? const [
            DiaryMealBarSlot.eaten,
            DiaryMealBarSlot.tail,
            DiaryMealBarSlot.planned,
          ]
        : const [
            DiaryMealBarSlot.tail,
            DiaryMealBarSlot.planned,
            DiaryMealBarSlot.eaten,
          ];
    final partWidth = {
      DiaryMealBarSlot.eaten: eatenWidth,
      DiaryMealBarSlot.over: overWidth,
      DiaryMealBarSlot.planned: plannedWidth,
      DiaryMealBarSlot.tail: tailWidth,
    };
    final partStart = {
      DiaryMealBarSlot.eaten: 0.0,
      DiaryMealBarSlot.over: overStart,
      DiaryMealBarSlot.planned: plannedStart,
      DiaryMealBarSlot.tail: tailStart,
    };
    final slot = order.firstWhere(
      (part) => partWidth[part]! >= numberWidth,
      orElse: () => DiaryMealBarSlot.end,
    );
    final double numberLeft;
    if (slot == DiaryMealBarSlot.end) {
      numberLeft = math.max(0, width - AppMealView.barTextPad - numberWidth);
    } else {
      final room = partWidth[slot]!;
      final pad = math.min(AppMealView.barTextPad, (room - numberWidth) / 2);
      numberLeft = slot == DiaryMealBarSlot.tail
          ? tailStart + tailWidth - pad - numberWidth
          : partStart[slot]! + pad;
    }
    final labelLeft =
        plannedStart +
        plannedWidth -
        AppMealView.barTextPad -
        plannedLabelWidth;
    final showsPlannedLabel =
        plan > 0 &&
        plannedWidth >= width * AppMealView.plannedLabelShare &&
        plannedWidth >= plannedLabelWidth + 2 * AppMealView.barTextPad &&
        slot != DiaryMealBarSlot.planned &&
        (slot != DiaryMealBarSlot.end ||
            labelLeft + plannedLabelWidth <= numberLeft);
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
      showsPlannedLabel: showsPlannedLabel,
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
    required this.showsPlannedLabel,
  });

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

  /// Whether the planned part carries its "+N".
  final bool showsPlannedLabel;
}
