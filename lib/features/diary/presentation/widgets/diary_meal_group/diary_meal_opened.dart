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
/// row: the line "Gegessen" with an arrow that closes it, the eaten rows, the
/// line "Geplant" with "Alle essen", the planned rows, and "Mahlzeit
/// kopieren". Without eaten rows the line "Geplant" comes first and closes.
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasEaten)
          _OpenedLine(
            lineKey: DiaryMealBarKeys.openedEaten(meal),
            meal: meal,
            label: l10n.diaryBalanceEatenLabel,
            onClose: onClose,
          ),
        ...group.eatenRows(),
        if (section.plannedEntries.isNotEmpty)
          _OpenedLine(
            lineKey: DiaryMealBarKeys.openedPlanned(meal),
            meal: meal,
            label: l10n.diaryBalancePlannedLabel,
            onClose: hasEaten ? null : onClose,
            eatAll: switch (group.onAcceptAllPlans) {
              final acceptAll? when group.hasSeveralPlansToEat =>
                DiaryEatAllButton(
                  key: DiaryMealsSectionKeys.planAcceptAllButton(meal),
                  onPressed: acceptAll,
                ),
              _ => null,
            },
          ),
        ...group.planRows(framed: false),
        if (group.onCopy case final copy?)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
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
          ),
      ],
    );
  }
}

/// A line over the rows of an open meal time: its name, [eatAll] and, with
/// [onClose], the arrow that points up. A line with [onClose] closes the meal
/// time on a tap.
class _OpenedLine extends StatelessWidget {
  const new({
    required this.lineKey,
    required this.meal,
    required this.label,
    required this.onClose,
    this.eatAll,
  });

  final Key lineKey;
  final MealType meal;
  final String label;
  final VoidCallback? onClose;
  final Widget? eatAll;

  @override
  Widget build(BuildContext context) {
    final close = onClose;
    final theme = Theme.of(context);
    final line = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
      child: Row(
        children: [
          Expanded(
            // The line's own semantics name it once; "Alle essen" stays a
            // button of its own.
            child: ExcludeSemantics(
              child: Text(
                label,
                style: context
                    .graphitNameOn(theme.textTheme.titleSmall)
                    ?.copyWith(color: theme.colorScheme.onSurface),
              ),
            ),
          ),
          ?eatAll,
          if (close != null)
            ExcludeSemantics(
              // The arrow of the image row, turned: it points up.
              child: RotatedBox(
                quarterTurns: 2,
                child: Icon(
                  Icons.expand_more_rounded,
                  key: DiaryMealBarKeys.upArrow(meal),
                  size: AppMealView.rowArrow,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
    if (close == null) {
      return KeyedSubtree(
        key: lineKey,
        child: Semantics(container: true, label: label, child: line),
      );
    }
    return Semantics(
      container: true,
      button: true,
      expanded: true,
      label: label,
      onTap: close,
      child: AppInkWell(
        key: lineKey,
        onTap: close,
        excludeFromSemantics: true,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: line,
      ),
    );
  }
}
