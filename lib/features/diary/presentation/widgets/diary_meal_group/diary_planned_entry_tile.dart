import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_dashed_frame_painter.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_entry_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_row_drag/diary_draggable_row.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One plan: a food row in full colour with a check button once its day has
/// come. A plan of a meal has a dashed frame and the word "Geplant" in the
/// plan color, so it reads as not eaten yet; the section "Geplant" shows its
/// plans without both. A hold lifts the row to drag it to a meal. The frame
/// reaches past the row on both sides and keeps one small step of air
/// to the image and the check button, so the row's content and its macro
/// columns stand where those of an eaten row stand.
class DiaryPlannedEntryTile extends ConsumerWidget {
  /// Creates the row for [plan].
  const new({
    required this.plan,
    required this.onTap,
    this.onAccept,
    this.isShort = false,
    this.portionText,
    this.framed = true,
    super.key,
  });

  /// Plan to display.
  final DiaryMealEntry plan;

  /// Called when the row is tapped.
  final VoidCallback onTap;

  /// Eats the plan as planned. Without it, the row has no check button.
  final VoidCallback? onAccept;

  /// Whether the Vorrat cannot cover the plan in full.
  final bool isShort;

  /// The amount as the plan's meal is now; null keeps the stored one.
  final String? portionText;

  /// Whether the plan belongs to a meal, which shows by the dashed frame and
  /// the word "Geplant"; false in the section "Geplant".
  final bool framed;

  // Whether the values come from a last cooking, not from the estimate of a
  // recipe never cooked.
  bool _wasCooked(WidgetRef ref) => switch (plan.recipe) {
    (:final recipeId, :final versionId) => ref.watch(
      hasCookedRecipeValuesProvider(recipeId, versionId),
    ),
    null => false,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final combinedFoods = plan.combinedFoods;
    final row = (
      ids: [plan.id],
      isPlan: true,
      meal: framed ? plan.mealType : null,
    );
    // A recipe says where its values come from. Else too few portions left
    // matters more than the meal prep mark.
    final tag = switch (plan.recipeRow) {
      DiaryRecipeRow.estimated when _wasCooked(ref) => null,
      DiaryRecipeRow.estimated => _PlanTag(l10n.diaryPlanRowEstimatedNotCooked),
      DiaryRecipeRow.cooked => _PlanTag(l10n.diaryPlanRowCookedInStock),
      DiaryRecipeRow.plain => null,
      null when isShort => const _ShortTag(),
      null when plan.isPreparedMeal => _PlanTag(l10n.diaryPlanMealPrepTag),
      null => null,
    };
    return DiaryDraggableRow(
      row: row,
      child: Stack(
        key: DiaryMealsSectionKeys.plannedEntryTile(plan.id),
        clipBehavior: Clip.none,
        children: [
          Padding(
            // The row has some air to its image already; this adds the rest,
            // so the frame stands one small step from the image. Without a
            // frame the row stands as close as an eaten one.
            padding: EdgeInsets.symmetric(
              vertical: framed ? AppSpacing.xs - AppSpacing.xxs : 0,
            ),
            child: Row(
              children: [
                Expanded(
                  // One node, so a screen reader names the row a plan.
                  child: MergeSemantics(
                    child: Semantics(
                      label: l10n.diaryPlanSemanticsLabel,
                      customSemanticsActions: DiaryDraggableRow.actionsOf(
                        context,
                        row,
                      ),
                      child: DiaryMealEntryTile(
                        entry: plan,
                        onTap: onTap,
                        portionText: portionText,
                        count: combinedFoods?.length ?? 1,
                        countLabel: combinedFoods == null
                            ? null
                            : l10n.caloriesCombinedFoodCount(
                                combinedFoods.length,
                              ),
                        tag: framed
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // The label of the row says it already.
                                  ExcludeSemantics(
                                    child: _PlanTag(l10n.diaryPlanSectionTitle),
                                  ),
                                  ?tag,
                                ],
                              )
                            : tag,
                      ),
                    ),
                  ),
                ),
                if (onAccept case final accept?) ...[
                  // The button draws 40 dp in its 48 dp area, so with these
                  // 4 dp the amount ends 8 dp before the drawn button.
                  const SizedBox(width: AppSpacing.tight),
                  IconButton.filledTonal(
                    key: DiaryMealsSectionKeys.planAcceptButton(plan.id),
                    tooltip: l10n.diaryPlanAcceptAction,
                    onPressed: accept,
                    icon: const Icon(Icons.check_rounded),
                  ),
                ],
              ],
            ),
          ),
          // Wider than the row, so the content keeps the place of an eaten
          // row; the frames of two rows never touch.
          if (framed)
            Positioned.fill(
              left: -AppSpacing.xs,
              right: -AppSpacing.xs,
              child: IgnorePointer(
                child: CustomPaint(
                  key: DiaryMealsSectionKeys.planFrame(plan.id),
                  painter: AppDashedFramePainter(
                    color: FoodLabelColors.of(context).plan,
                    radius: AppRadius.md,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A line under a plan in the plan color, such as the meal prep mark.
class _PlanTag extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: FoodLabelColors.of(context).plan),
    );
  }
}

/// Marks a plan that the Vorrat cannot cover in full.
class _ShortTag extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalizations.of(context)!.diaryPlanShortTag,
      key: DiaryMealsSectionKeys.planShortTag,
      style: Theme.of(context).textTheme.labelSmall
          ?.copyWith(color: FoodLabelColors.of(context).low),
    );
  }
}
