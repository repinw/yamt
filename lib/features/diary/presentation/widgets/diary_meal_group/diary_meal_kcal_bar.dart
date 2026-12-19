import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_layout.dart';

/// The thick kcal bar of a meal: what was eaten up to the meal's target,
/// what is above it in the warning colour, the planned kcal after it in the
/// plan colour, and the number "eaten / target" in one part of it.
///
/// The full bar stands for the larger of eaten plus planned and the target.
/// The number shows the eaten kcal only; the planned part has its own "+N".
class DiaryMealKcalBar extends StatelessWidget {
  /// Creates the bar of [meal].
  const new({
    required this.meal,
    required this.eaten,
    required this.planned,
    required this.target,
    required this.format,
    super.key,
  });

  /// The meal time the bar belongs to.
  final MealType meal;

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
    final colors = Theme.of(context).colorScheme;
    final label = FoodLabelColors.of(context);
    final target = this.target;
    final number = target == null || target <= 0
        ? format(eaten)
        : '${format(eaten)} / ${format(target)}';
    final plannedLabel = '+${format(planned)}';
    final textStyle = context.graphitNumberOn(
      Theme.of(context).textTheme.labelMedium,
    );
    Size sizeOf(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: textStyle),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final numberSize = sizeOf(number);
    final numberWidth = numberSize.width;
    final plannedLabelWidth = sizeOf(plannedLabel).width;
    // The bar grows with the text, so a large text size is never cut.
    final barHeight = math.max(
      AppMealView.barHeight,
      numberSize.height + AppSpacing.tight,
    );
    return SizedBox(
      key: DiaryMealBarKeys.bar(meal),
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
              plannedLabelWidth: plannedLabelWidth,
            );
            var left = 0.0;
            Widget part(Key key, double width, Color color, {Widget? child}) {
              final placed = Positioned(
                left: left,
                width: width,
                top: 0,
                bottom: 0,
                child: ColoredBox(key: key, color: color, child: child),
              );
              left += width;
              return placed;
            }

            // A divider stands on the border of two neighbouring parts, so
            // the parts themselves meet without a gap.
            Widget divider(double at) => Positioned(
              left: at - AppMealView.barDivider / 2,
              width: AppMealView.barDivider,
              top: 0,
              bottom: 0,
              child: ColoredBox(color: colors.surfaceContainerHighest),
            );
            final eatenEnd = layout.eatenWidth;
            final overEnd = eatenEnd + layout.overWidth;
            final plannedEnd = overEnd + layout.plannedWidth;
            final overParts = layout.overWidth > 0 && layout.plannedWidth > 0;
            final numberOnPart =
                layout.numberSlot != DiaryMealBarSlot.tail &&
                (layout.numberSlot != DiaryMealBarSlot.end ||
                    layout.tailWidth <= 0);
            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(color: colors.surfaceContainerHighest),
                ),
                if (layout.eatenWidth > 0)
                  part(
                    DiaryMealBarKeys.barEaten(meal),
                    layout.eatenWidth,
                    colors.primary,
                  ),
                if (layout.overWidth > 0)
                  part(
                    DiaryMealBarKeys.barOver(meal),
                    layout.overWidth,
                    label.over,
                  ),
                if (layout.plannedWidth > 0)
                  part(
                    DiaryMealBarKeys.barPlanned(meal),
                    layout.plannedWidth,
                    label.plan,
                    child: layout.showsPlannedLabel
                        ? Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                right: AppMealView.barTextPad,
                              ),
                              child: Text(
                                plannedLabel,
                                key: DiaryMealBarKeys.barPlannedLabel(meal),
                                maxLines: 1,
                                style: textStyle?.copyWith(
                                  color: colors.onPrimary,
                                ),
                              ),
                            ),
                          )
                        : null,
                  ),
                if (eatenEnd > 0 && plannedEnd > eatenEnd) divider(eatenEnd),
                if (overParts) divider(overEnd),
                Positioned(
                  left: layout.numberLeft,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Text(
                      number,
                      key: DiaryMealBarKeys.barNumber(meal),
                      maxLines: 1,
                      style: textStyle?.copyWith(
                        color: numberOnPart
                            ? colors.onPrimary
                            : colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
