import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/domain/diary_plans_without_meal.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_macro_summary.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_card.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_planned_entry_tile.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The section "Geplant" before the meals, in a card of its own: the plans
/// that belong to no meal yet.
///
/// Its rows stand open, and its numbers are those of the plans, whatever
/// "Nach Plan" says.
class DiaryPlansWithoutMealSection extends StatelessWidget {
  /// Creates the section of [plans].
  const new({
    required this.plans,
    required this.bars,
    required this.onTap,
    required this.onAccept,
    this.shortPlanIds = const {},
    this.portionTexts = const {},
    super.key,
  });

  /// The plans.
  final DiaryPlansWithoutMeal plans;

  /// Whether the section shows its macros and a bar, as the meals of the view
  /// "Balken" do, instead of its kcal.
  final bool bars;

  /// Called when a row is tapped.
  final ValueChanged<DiaryMealEntry> onTap;

  /// Eats a plan. Without it, the rows have no check button.
  final ValueChanged<DiaryMealEntry>? onAccept;

  /// Plans the Vorrat cannot cover in full.
  final Set<String> shortPlanIds;

  /// The amount text of meal plans by plan id, as their meals are now.
  final Map<String, String> portionTexts;

  /// Key of the section.
  static const sectionKey = Key('diary_plans_without_meal');

  /// Key of its card.
  static const cardKey = Key('diary_plans_without_meal_card');

  /// Key of the heading.
  static const headingKey = Key('diary_plans_without_meal_heading');

  /// Key of the bar of the view "Balken".
  static const barKey = Key('diary_plans_without_meal_bar');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kcal = keepTogether(appKcalText(l10n, plans.kcal));
    return DiaryMealCard(
      key: sectionKey,
      cardKey: cardKey,
      children: [
        _Heading(
          bars: bars,
          trailing: bars
              ? DiaryMacroSummary(
                  protein: plans.protein,
                  carbs: plans.carbs,
                  fat: plans.fat,
                )
              : Text(
                  kcal,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.tight),
        if (bars) _KcalBar(kcal: kcal),
        for (final plan in plans.rows)
          Padding(
            key: ValueKey(plan.id),
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: DiaryPlannedEntryTile(
              plan: plan,
              isShort: shortPlanIds.contains(plan.id),
              portionText: portionTexts[plan.id],
              framed: false,
              onTap: () => onTap(plan),
              onAccept: switch (onAccept) {
                final accept? => () => accept(plan),
                null => null,
              },
            ),
          ),
      ],
    );
  }
}

/// A calendar sign and "Geplant" in the plan colour, with [trailing] flush
/// right, or under it where both do not fit in one line.
class _Heading extends StatelessWidget {
  const new({required this.bars, required this.trailing});

  final bool bars;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = FoodLabelColors.of(context).plan;
    return Wrap(
      key: DiaryPlansWithoutMealSection.headingKey,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xxs,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.tight,
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: AppMealView.headingArrow,
              color: color,
            ),
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  AppLocalizations.of(context)!.diaryPlanSectionTitle,
                  style:
                      (bars
                              ? context.graphitNameOn(textTheme.titleSmall)
                              : textTheme.labelLarge)
                          ?.copyWith(color: color),
                ),
              ),
            ),
          ],
        ),
        trailing,
      ],
    );
  }
}

/// A full bar in the plan colour with [kcal] in it. It is as high as the bar
/// of a meal and grows with its text.
class _KcalBar extends StatelessWidget {
  const new({required this.kcal});

  final String kcal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = context
        .graphitNumberOn(theme.textTheme.labelMedium)
        ?.copyWith(color: theme.colorScheme.onPrimary);
    final height = math.max(
      AppMealView.barHeight,
      measureTextHeight(context, kcal, style) + AppSpacing.tight,
    );
    return Container(
      key: DiaryPlansWithoutMealSection.barKey,
      height: height,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: AppMealView.barTextPad),
      decoration: BoxDecoration(
        color: FoodLabelColors.of(context).plan,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: Text(kcal, maxLines: 1, style: style),
    );
  }
}
