import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_plan_image.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_thumb.dart';

/// The images of a meal's foods side by side, in the order of the meal's
/// rows, as many as fit, then "+N" for the rest, and an arrow at the end that
/// points down. A tap anywhere on the row opens the meal's rows in its place.
///
/// The eaten foods come first, each image whole; the plans follow, each in a
/// dashed frame in the plan colour.
class DiaryMealImageRow extends StatelessWidget {
  /// Creates the image row of [meal].
  const new({
    required this.meal,
    required this.label,
    required this.eaten,
    required this.plans,
    required this.onTap,
    super.key,
  });

  /// The meal time the row belongs to.
  final MealType meal;

  /// What a screen reader calls the row: the meal's name.
  final String label;

  /// One entry per eaten row, in the order of the rows.
  final List<DiaryMealEntry> eaten;

  /// One entry per plan row.
  final List<DiaryMealEntry> plans;

  /// Opens the meal.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      expanded: false,
      label: label,
      onTap: onTap,
      child: AppInkWell(
        key: DiaryMealBarKeys.imageRow(meal),
        onTap: onTap,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _Images(meal: meal, eaten: eaten, plans: plans),
                ),
              ),
              ExcludeSemantics(
                child: Icon(
                  Icons.expand_more_rounded,
                  key: DiaryMealBarKeys.rowArrow(meal),
                  size: AppMealView.rowArrow,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Images extends StatelessWidget {
  const new({required this.meal, required this.eaten, required this.plans});

  final MealType meal;
  final List<DiaryMealEntry> eaten;
  final List<DiaryMealEntry> plans;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = eaten.length + plans.length;
    final moreStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // The widest "+N" there can be, with the gap before it.
    final moreWidth =
        measureTextWidth(context, '+$total', moreStyle) + AppSpacing.tight;
    // Width of the first [count] images with a gap between each two.
    double widthOf(int count) =>
        count * AppMealView.thumbSize + (count - 1) * AppSpacing.tight;

    return LayoutBuilder(
      builder: (context, box) {
        // As many as fit; room for "+N" stays free when some do not.
        var count = total;
        while (count > 1 &&
            widthOf(count) + (count < total ? moreWidth : 0) > box.maxWidth) {
          count--;
        }
        final eatenShown = math.min(count, eaten.length);
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.tight,
          children: [
            for (final entry in eaten.take(eatenShown))
              _EatenImage(entry: entry),
            for (final plan in plans.take(count - eatenShown))
              DiaryMealPlanImage(key: ValueKey(plan.id), plan: plan),
            if (count < total)
              Text(
                '+${total - count}',
                key: DiaryMealBarKeys.imageMore(meal),
                style: moreStyle,
              ),
          ],
        );
      },
    );
  }
}

class _EatenImage extends StatelessWidget {
  const new({required this.entry});

  final DiaryMealEntry entry;

  @override
  Widget build(BuildContext context) {
    final hasPicture = entry.imageAssetId != null || entry.imageUrl != null;
    return SizedBox.square(
      key: DiaryMealBarKeys.image(entry.id),
      dimension: AppMealView.thumbSize,
      child: KeyedSubtree(
        key: hasPicture ? DiaryMealBarKeys.imagePicture(entry.id) : null,
        child: MealThumb(entry: entry, compact: true),
      ),
    );
  }
}
