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
class DiaryMealBarLayout {
  /// Lays out the bar of [eaten] and [planned] kcal against [target], with a
  /// number of [numberWidth] and a "+N" label of [plannedLabelWidth].
  factory of({
    required double width,
    required int eaten,
    required int planned,
    required int? target,
    required double numberWidth,
    required double plannedLabelWidth,
  }) {
    final hasTarget = target != null && target > 0;
    final goal = hasTarget ? target : 0;
    final plan = hasTarget ? planned : 0;
    final isOver = hasTarget && eaten > goal;
    final scale = math.max(eaten + plan, goal).toDouble();
    double dp(num kcal) => scale <= 0 ? 0 : width * kcal / scale;
    final eatenWidth = hasTarget ? dp(math.min(eaten, goal)) : 0.0;
    final overWidth = isOver ? dp(eaten - goal) : 0.0;
    final plannedWidth = dp(plan);
    final tailStart = eatenWidth + overWidth + plannedWidth;
    final tailWidth = math.max(0, width - tailStart).toDouble();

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
      DiaryMealBarSlot.over: eatenWidth,
      DiaryMealBarSlot.planned: eatenWidth + overWidth,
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
          ? width - pad - numberWidth
          : partStart[slot]! + pad;
    }
    final plannedStart = partStart[DiaryMealBarSlot.planned]!;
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
      eatenWidth: eatenWidth,
      overWidth: overWidth,
      plannedWidth: plannedWidth,
      tailWidth: tailWidth,
      numberSlot: slot,
      numberLeft: numberLeft,
      showsPlannedLabel: showsPlannedLabel,
    );
  }

  const new _({
    required this.eatenWidth,
    required this.overWidth,
    required this.plannedWidth,
    required this.tailWidth,
    required this.numberSlot,
    required this.numberLeft,
    required this.showsPlannedLabel,
  });

  /// Width of the eaten part, up to the target.
  final double eatenWidth;

  /// Width of the part above the target.
  final double overWidth;

  /// Width of the planned part.
  final double plannedWidth;

  /// Width of the empty rest.
  final double tailWidth;

  /// The part that holds the number.
  final DiaryMealBarSlot numberSlot;

  /// Distance of the number's left end from the left end of the bar.
  final double numberLeft;

  /// Whether the planned part carries its "+N".
  final bool showsPlannedLabel;
}
