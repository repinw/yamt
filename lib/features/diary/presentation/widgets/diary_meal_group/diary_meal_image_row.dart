import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_dashed_frame_painter.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_thumb.dart';

/// The images of a meal's foods, as many as fit, then "+N" for the rest, and
/// an arrow at the end that points down while the meal is closed and up
/// while it is open. A tap anywhere on the row opens or closes the meal.
///
/// Newest food first, overlapping; the plans follow, each in a dashed frame
/// in the plan colour. While [open] the images and "+N" are pale and the
/// arrow is not.
class DiaryMealImageRow extends StatelessWidget {
  /// Creates the image row of [meal].
  const new({
    required this.meal,
    required this.label,
    required this.eaten,
    required this.plans,
    required this.open,
    required this.onTap,
    super.key,
  });

  /// The meal time the row belongs to.
  final MealType meal;

  /// What a screen reader calls the row: the meal's name.
  final String label;

  /// One entry per eaten row, newest first.
  final List<DiaryMealEntry> eaten;

  /// One entry per plan row.
  final List<DiaryMealEntry> plans;

  /// Whether the meal's rows show below the image row.
  final bool open;

  /// Opens or closes the meal.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMealView.unfold;
    return Semantics(
      button: true,
      expanded: open,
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
                child: AnimatedOpacity(
                  key: DiaryMealBarKeys.paleImages(meal),
                  opacity: open ? AppMealView.openImagesOpacity : 1,
                  duration: duration,
                  curve: Curves.easeInOutCubic,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _Images(meal: meal, eaten: eaten, plans: plans),
                  ),
                ),
              ),
              ExcludeSemantics(
                child: AnimatedRotation(
                  turns: open ? 0.5 : 0,
                  duration: duration,
                  curve: Curves.easeInOutCubic,
                  child: Icon(
                    Icons.expand_more_rounded,
                    key: DiaryMealBarKeys.rowArrow(meal),
                    size: AppMealView.rowArrow,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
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
        _widthOf(context, '+$total', moreStyle) + AppSpacing.tight;
    // Width of the first [count] images: the eaten ones overlap, the plans
    // follow after a gap.
    double widthOf(int count) {
      final eatenCount = math.min(count, eaten.length);
      final planCount = count - eatenCount;
      return (eatenCount > 0
              ? AppMealView.thumbSize + AppMealView.thumbStep * (eatenCount - 1)
              : 0) +
          (planCount > 0
              ? (eatenCount > 0 ? AppSpacing.xs : 0) +
                    planCount * AppMealView.thumbSize +
                    (planCount - 1) * AppSpacing.tight
              : 0);
    }

    return LayoutBuilder(
      builder: (context, box) {
        // As many as fit; room for "+N" stays free when some do not.
        var count = total;
        while (count > 1 &&
            widthOf(count) + (count < total ? moreWidth : 0) > box.maxWidth) {
          count--;
        }
        final eatenShown = math.min(count, eaten.length);
        final shown = eaten.take(eatenShown).toList();
        final plansShown = plans.take(count - eatenShown).toList();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (eatenShown > 0)
              SizedBox(
                width:
                    AppMealView.thumbSize +
                    AppMealView.thumbStep * (eatenShown - 1),
                height: AppMealView.thumbSize,
                child: Stack(
                  children: [
                    // The newest lies in front, so it paints last.
                    for (final (index, entry)
                        in shown.indexed.toList().reversed)
                      Positioned(
                        left: index * AppMealView.thumbStep,
                        child: _EatenImage(entry: entry),
                      ),
                  ],
                ),
              ),
            if (plansShown.isNotEmpty) ...[
              SizedBox(width: eatenShown > 0 ? AppSpacing.xs : 0),
              for (final (index, plan) in plansShown.indexed) ...[
                if (index > 0) const SizedBox(width: AppSpacing.tight),
                _PlanImage(plan: plan),
              ],
            ],
            if (count < total) ...[
              const SizedBox(width: AppSpacing.tight),
              Text(
                '+${total - count}',
                key: DiaryMealBarKeys.imageMore(meal),
                style: moreStyle,
              ),
            ],
          ],
        );
      },
    );
  }
}

double _widthOf(BuildContext context, String text, TextStyle? style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

class _EatenImage extends StatelessWidget {
  const new({required this.entry});

  final DiaryMealEntry entry;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      key: DiaryMealBarKeys.image(entry.id),
      dimension: AppMealView.thumbSize,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: Theme.of(context).colorScheme.surface,
            width: AppSpacing.xxs,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
        ),
        child: MealThumb(entry: entry, compact: true),
      ),
    );
  }
}

class _PlanImage extends StatelessWidget {
  const new({required this.plan});

  final DiaryMealEntry plan;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      key: DiaryMealBarKeys.image(plan.id),
      dimension: AppMealView.thumbSize,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: AppGraphit.pendingRowOpacity,
            child: MealThumb(entry: plan, compact: true),
          ),
          IgnorePointer(
            child: CustomPaint(
              key: DiaryMealBarKeys.imageFrame(plan.id),
              painter: DiaryDashedFramePainter(
                color: FoodLabelColors.of(context).plan,
                radius: AppRadius.sm,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
