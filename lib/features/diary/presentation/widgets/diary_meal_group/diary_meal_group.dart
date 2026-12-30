import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/diary/domain/diary_meal_section.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_entry_group_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_planned_entry_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Logged meal: quiet heading (its kcal against its part of the day's
/// target, else the kcal total when it has several foods), then its
/// entries, then its plans.
class DiaryMealGroup extends StatelessWidget {
  /// Creates a diary meal group.
  const new({
    required this.section,
    required this.onTapEntry,
    required this.onTapPlan,
    this.onAcceptPlan,
    this.onAcceptAllPlans,
    this.shortPlanIds = const {},
    this.planPortionTexts = const {},
    this.countsOpenPlans = false,
    this.onCopy,
    this.onOpen,
    this.targetKcal,
    this.overIsMiss = true,
    super.key,
  });

  /// Meal section with at least one entry or plan.
  final DiaryMealSection section;

  /// Called when an entry row is tapped.
  final ValueChanged<DiaryMealEntry> onTapEntry;

  /// Called when a plan row is tapped.
  final ValueChanged<DiaryMealEntry> onTapPlan;

  /// Eats a plan as planned. Without it, plan rows have no check button.
  final ValueChanged<DiaryMealEntry>? onAcceptPlan;

  /// Eats every plan of the meal. Shown only with more than one plan.
  final VoidCallback? onAcceptAllPlans;

  /// Plans the Vorrat cannot cover in full.
  final Set<String> shortPlanIds;

  /// The amount text of meal plans by plan id, as their meals are now.
  final Map<String, String> planPortionTexts;

  /// Whether today's head counts the open plans, so the meal total adds
  /// them too.
  final bool countsOpenPlans;

  /// Copies the meal as plans to other days. Without it, no copy icon.
  final VoidCallback? onCopy;

  /// Opens the page of the meal; only the view "Balken" has one.
  final VoidCallback? onOpen;

  /// The meal's part of the day's kcal target. With it, the heading shows
  /// the counted kcal against it.
  final double? targetKcal;

  /// Whether going over the target is a miss, which shows in orange.
  final bool overIsMiss;

  /// Whether the meal has more than one plan that can be eaten as planned.
  /// Reminders wait for their meal's values.
  bool get hasSeveralPlansToEat =>
      section.plannedEntries.where((plan) => !plan.nutritionPending).length > 1;

  /// The rows of the eaten entries.
  List<Widget> eatenRows() => [
    for (final group in section.entryGroups)
      DiaryMealEntryGroupTile(
        key: ValueKey<String>(group.entries.first.id),
        group: group,
        onTapEntry: onTapEntry,
      ),
  ];

  /// The rows of the plans.
  List<Widget> planRows() => [
    for (final plan in section.plannedEntries)
      Padding(
        key: ValueKey<String>(plan.id),
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: DiaryPlannedEntryTile(
          plan: plan,
          isShort: shortPlanIds.contains(plan.id),
          portionText: planPortionTexts[plan.id],
          onTap: () => onTapPlan(plan),
          onAccept: switch (onAcceptPlan) {
            final accept? => () => accept(plan),
            null => null,
          },
        ),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final l10n = AppLocalizations.of(context)!;
    final numberFormat = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final kcal = section.barKcal(withOpenPlans: countsOpenPlans);
    final rows = section.headingTotal(withOpenPlans: countsOpenPlans).rows;
    final planned = kcal.planned.round();
    final plannedSpan = planned == 0
        ? null
        : TextSpan(
            text: '+${numberFormat.format(planned)}',
            style: labelStyle?.copyWith(
              color: FoodLabelColors.of(context).plan,
            ),
          );

    return Column(
      key: DiaryMealsSectionKeys.mealGroup(section.mealType),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _MealHeading(
                name: section.mealType.localizedName(l10n),
                style: labelStyle,
                kcal: switch (targetKcal) {
                  final target? => _kcalOfTarget(
                    l10n: l10n,
                    style: labelStyle,
                    overStyle: labelStyle?.copyWith(
                      color: overIsMiss
                          ? FoodLabelColors.of(context).over
                          : FoodLabelColors.of(context).ink,
                    ),
                    eaten: kcal.eaten.round(),
                    planned: plannedSpan,
                    target: target.round(),
                    format: numberFormat.format,
                  ),
                  // A single counted row already shows the same kcal.
                  null when rows > 1 => _kcalOf(
                    text: l10n.commonKcalValue(kcal.eaten.round()),
                    number: numberFormat.format(kcal.eaten.round()),
                    style: labelStyle,
                    planned: plannedSpan,
                    showsEaten: section.entries.isNotEmpty,
                  ),
                  null => null,
                },
                kcalKey: targetKcal == null
                    ? null
                    : DiaryMealsSectionKeys.mealKcalOfTarget(section.mealType),
              ),
            ),
            if (onCopy case final copy?)
              IconButton(
                key: DiaryMealsSectionKeys.mealCopyButton(section.mealType),
                tooltip: l10n.diaryMealCopyAction,
                onPressed: copy,
                // Keeps the heading as low as a heading without the icon.
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.content_copy_rounded),
              ),
            if (onAcceptAllPlans case final acceptAll?
                when hasSeveralPlansToEat)
              IconButton(
                key: DiaryMealsSectionKeys.planAcceptAllButton(
                  section.mealType,
                ),
                tooltip: l10n.diaryPlanAcceptAllAction,
                onPressed: acceptAll,
                icon: const Icon(Icons.done_all_rounded),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        ...eatenRows(),
        ...planRows(),
      ],
    );
  }
}

/// [text], the eaten kcal with their unit, with [planned] behind the
/// [number], or in its place when nothing was eaten.
TextSpan _kcalOf({
  required String text,
  required String number,
  required TextStyle? style,
  required TextSpan? planned,
  required bool showsEaten,
}) {
  final at = text.indexOf(number);
  if (planned == null || at < 0) {
    return TextSpan(text: keepTogether(text), style: style);
  }
  final end = at + number.length;
  return TextSpan(
    style: style,
    children: [
      TextSpan(text: keepTogether(text.substring(0, at))),
      if (showsEaten) TextSpan(text: '$number\u00A0'),
      planned,
      TextSpan(text: keepTogether(text.substring(end))),
    ],
  );
}

/// "eaten / target kcal" with the eaten number in [overStyle] when the meal
/// is over its target, and [planned] behind it. Number and
/// unit are joined; the text breaks only at " / ".
TextSpan _kcalOfTarget({
  required AppLocalizations l10n,
  required TextStyle? style,
  required TextStyle? overStyle,
  required int eaten,
  required int target,
  required TextSpan? planned,
  required String Function(int) format,
}) {
  // The sentence puts the eaten number where the marker stands.
  const marker = '\u0000';
  final parts = l10n
      .diaryMealKcalOfTarget(marker, format(target))
      .split(marker);
  return TextSpan(
    style: style,
    children: [
      TextSpan(text: keepNumbersWithUnits(parts.first)),
      TextSpan(text: format(eaten), style: eaten > target ? overStyle : null),
      if (planned != null) ...[const TextSpan(text: '\u00A0'), planned],
      TextSpan(text: keepNumbersWithUnits(parts.last)),
    ],
  );
}

/// The meal name and its [kcal]: side by side with the kcal on the right when
/// both fit one line, else the kcal under the name, still on the right. The
/// name wraps and is never cut.
class _MealHeading extends StatelessWidget {
  const new({
    required this.name,
    required this.style,
    required this.kcal,
    required this.kcalKey,
  });

  final String name;
  final TextStyle? style;
  final TextSpan? kcal;
  final Key? kcalKey;

  @override
  Widget build(BuildContext context) {
    final nameText = Text(name, style: style);
    final kcal = this.kcal;
    if (kcal == null) {
      return nameText;
    }
    final kcalText = Text.rich(kcal, key: kcalKey, textAlign: TextAlign.end);
    return LayoutBuilder(
      builder: (context, constraints) {
        final fits =
            measureTextWidth(context, name, style) +
                AppSpacing.md +
                measureLineWidth(context, kcal) <=
            constraints.maxWidth;
        if (fits) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [nameText, kcalText],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [nameText, kcalText],
        );
      },
    );
  }
}
