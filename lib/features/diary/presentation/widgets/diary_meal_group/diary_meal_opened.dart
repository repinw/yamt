import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_eat_all_button.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_group.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What an open meal time of the view "Balken" shows in place of its image
/// row: the line "Gegessen", or "Gegessen und geplant" with planned rows too,
/// with an arrow that closes it, the eaten rows, the planned rows, and at the
/// bottom "Mahlzeit kopieren" and "Alle essen". A
/// line "Geplant" with the arrow stands on top only when nothing was eaten.
class DiaryMealOpened extends StatelessWidget {
  /// Creates the open state of [group]'s meal; [onClose] shows the image row
  /// again.
  const new({required this.group, required this.onClose, super.key});

  /// The meal group whose rows and actions the state shows.
  final DiaryMealGroup group;

  /// Closes the meal time.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final section = group.section;
    final meal = section.mealType;
    final hasEaten = section.entries.isNotEmpty;
    final copy = group.onCopy;
    final eatAll = switch (group.onAcceptAllPlans) {
      final acceptAll? when group.hasSeveralPlansToEat => DiaryEatAllButton(
        key: DiaryMealsSectionKeys.planAcceptAllButton(meal),
        onPressed: acceptAll,
      ),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasEaten)
          _OpenedLine(
            lineKey: DiaryMealBarKeys.openedEaten(meal),
            meal: meal,
            label: section.plannedEntries.isEmpty
                ? l10n.diaryBalanceEatenLabel
                : l10n.diaryMealEatenAndPlanned,
            onClose: onClose,
          ),
        ...group.eatenRows(),
        if (section.plannedEntries.isNotEmpty && !hasEaten)
          _OpenedLine(
            lineKey: DiaryMealBarKeys.openedPlanned(meal),
            meal: meal,
            label: l10n.diaryBalancePlannedLabel,
            onClose: onClose,
          ),
        ...group.planRows(),
        if (copy != null || eatAll != null)
          Wrap(
            alignment: copy == null
                ? WrapAlignment.end
                : WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (copy != null)
                TextButton.icon(
                  key: DiaryMealsSectionKeys.mealCopyButton(meal),
                  onPressed: copy,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, AppSizes.minTapTarget),
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  icon: const Icon(Icons.content_copy_rounded),
                  label: Text(l10n.diaryMealCopyLine),
                ),
              ?eatAll,
            ],
          ),
      ],
    );
  }
}

/// A line over the rows of an open meal time: its name and the arrow that
/// points up. A tap closes the meal time.
class _OpenedLine extends StatelessWidget {
  const new({
    required this.lineKey,
    required this.meal,
    required this.label,
    required this.onClose,
  });

  final Key lineKey;
  final MealType meal;
  final String label;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      button: true,
      expanded: true,
      label: label,
      onTap: onClose,
      child: AppInkWell(
        key: lineKey,
        onTap: onClose,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(AppRadius.md),
        // The line's own semantics name it once.
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: context
                        .graphitNameOn(theme.textTheme.titleSmall)
                        ?.copyWith(color: theme.colorScheme.onSurface),
                  ),
                ),
                // The arrow of the image row, turned: it points up.
                RotatedBox(
                  quarterTurns: 2,
                  child: Icon(
                    Icons.expand_more_rounded,
                    key: DiaryMealBarKeys.upArrow(meal),
                    size: AppMealView.rowArrow,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
