import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_layout.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';

/// The keys of the parts of a [DiaryMealKcalBar]. The bar with a [number]
/// is the thick one of the view "Balken"; without one it is the thin bar of
/// the meal page, which has no text.
class DiaryMealKcalBarKeys {
  /// Creates the keys of a bar.
  const new({
    required this.bar,
    required this.eaten,
    required this.over,
    required this.planned,
    this.number,
    this.plannedLabel,
  });

  /// The keys of the thick bar of [meal] in the view "Balken".
  new ofMeal(MealType meal)
    : bar = DiaryMealBarKeys.bar(meal),
      eaten = DiaryMealBarKeys.barEaten(meal),
      over = DiaryMealBarKeys.barOver(meal),
      planned = DiaryMealBarKeys.barPlanned(meal),
      number = DiaryMealBarKeys.barNumber(meal),
      plannedLabel = DiaryMealBarKeys.barPlannedLabel(meal);

  /// The keys of the thin bar of the meal page.
  const new page()
    : bar = DiaryMealPageKeys.kcalBar,
      eaten = DiaryMealPageKeys.kcalBarEaten,
      over = DiaryMealPageKeys.kcalBarOver,
      planned = DiaryMealPageKeys.kcalBarPlanned,
      number = null,
      plannedLabel = null;

  /// The track of the bar.
  final Key bar;

  /// The eaten part.
  final Key eaten;

  /// The part above the target.
  final Key over;

  /// The planned part.
  final Key planned;

  /// The number "eaten / target"; null for a bar without text.
  final Key? number;

  /// The "+N" label of the planned part; null for a bar without text.
  final Key? plannedLabel;
}

/// The kcal bar of a meal: what was eaten up to the meal's target in green,
/// the planned kcal up to the target in the plan colour, everything above the
/// target in one orange part, and with [DiaryMealKcalBarKeys.number] the
/// number "eaten / target" in one part of it.
///
/// The full bar stands for the larger of eaten plus planned and the target.
/// The number shows the eaten kcal only; the plan-colour part carries "+N",
/// all planned kcal, when it is wide enough. A bar with only eaten kcal is one
/// pill on its track; with a plan-colour or an orange part the parts stand
/// apart by a thin gap.
class DiaryMealKcalBar extends StatelessWidget {
  /// Creates a bar with the parts [keys] names.
  const new({
    required this.keys,
    required this.eaten,
    required this.planned,
    required this.target,
    required this.format,
    super.key,
  });

  /// The keys of the parts.
  final DiaryMealKcalBarKeys keys;

  /// Eaten kcal.
  final int eaten;

  /// Planned kcal that the bar shows after the eaten part; 0 for none.
  final int planned;

  /// The meal's target, or null without one.
  final int? target;

  /// Formats a number with the locale's thousands separator.
  final String Function(int) format;

  @override
  Widget build(BuildContext context) {
    final target = this.target;
    final hasNumber = keys.number != null;
    final number = target == null || target <= 0
        ? format(eaten)
        : '${format(eaten)} / ${format(target)}';
    final plannedLabel = '+${format(planned)}';
    final textStyle = context.graphitNumberOn(
      Theme.of(context).textTheme.labelMedium,
    );
    final numberWidth = hasNumber
        ? measureTextWidth(context, number, textStyle)
        : 0.0;
    final numberWidth100 = hasNumber
        ? measureTextWidth(
            context,
            number,
            textStyle,
            textScaler: TextScaler.noScaling,
          )
        : 0.0;
    final numberHeight = hasNumber
        ? measureTextHeight(context, number, textStyle)
        : 0.0;
    // The thick bar grows with its text, so a large text size is never cut.
    final barHeight = hasNumber
        ? math.max(AppMealView.barHeight, numberHeight + AppSpacing.tight)
        : AppMealView.pageBarHeight;
    return SizedBox(
      key: keys.bar,
      height: barHeight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(barHeight / 2),
        child: LayoutBuilder(
          builder: (context, box) {
            final layout = DiaryMealBarLayout.of(
              width: box.maxWidth,
              eaten: eaten,
              planned: planned,
              target: target,
              numberWidth: numberWidth,
              numberWidth100: numberWidth100,
              plannedLabelWidth: hasNumber
                  ? measureTextWidth(context, plannedLabel, textStyle)
                  : 0,
              gap: AppMealView.segmentGap,
              minEatenWidth: barHeight,
            );
            return _parts(
              context,
              layout,
              barHeight: barHeight,
              number: number,
              plannedLabel: plannedLabel,
              textStyle: textStyle,
            );
          },
        ),
      ),
    );
  }

  Widget _parts(
    BuildContext context,
    DiaryMealBarLayout layout, {
    required double barHeight,
    required String number,
    required String plannedLabel,
    required TextStyle? textStyle,
  }) {
    final colors = Theme.of(context).colorScheme;
    final label = FoodLabelColors.of(context);
    Widget part(
      Key key,
      double left,
      double width,
      Color color, {
      Widget? child,
      BorderRadius? radius,
    }) => Positioned(
      left: left,
      width: width,
      top: 0,
      bottom: 0,
      child: DecoratedBox(
        key: key,
        decoration: BoxDecoration(color: color, borderRadius: radius),
        child: child,
      ),
    );

    final numberKey = keys.number;
    final numberOnPart = layout.numberSlot != DiaryMealBarSlot.tail;
    return Stack(
      children: [
        // A bar with only eaten kcal is a pill on its whole track; a
        // segmented bar draws its rest as a part of its own.
        if (!layout.segmented)
          Positioned.fill(
            child: ColoredBox(color: colors.surfaceContainerHighest),
          )
        else if (layout.tailWidth > 0)
          Positioned(
            left: layout.tailStart,
            width: layout.tailWidth,
            top: 0,
            bottom: 0,
            child: ColoredBox(color: colors.surfaceContainerHighest),
          ),
        if (layout.eatenWidth > 0)
          part(
            keys.eaten,
            0,
            layout.eatenWidth,
            colors.primary,
            radius: layout.segmented
                ? null
                : BorderRadius.circular(barHeight / 2),
          ),
        if (layout.overWidth > 0)
          part(keys.over, layout.overStart, layout.overWidth, label.over),
        if (layout.plannedWidth > 0)
          part(
            keys.planned,
            layout.plannedStart,
            layout.plannedWidth,
            label.plan,
            child: layout.showsPlannedLabel && keys.plannedLabel != null
                ? Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        right: AppMealView.barTextPad,
                      ),
                      child: Text(
                        plannedLabel,
                        key: keys.plannedLabel,
                        maxLines: 1,
                        style: textStyle?.copyWith(color: colors.onPrimary),
                      ),
                    ),
                  )
                : null,
          ),
        if (numberKey != null)
          Positioned(
            left: layout.numberLeft,
            top: 0,
            bottom: 0,
            child: Center(
              child: Transform.scale(
                scale: layout.numberScale,
                alignment: Alignment.centerLeft,
                child: Text(
                  number,
                  key: numberKey,
                  maxLines: 1,
                  style: textStyle?.copyWith(
                    color: numberOnPart ? colors.onPrimary : colors.onSurface,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
