import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The protein, carbs and fat of the meal in three tiles side by side, each
/// with its letter and its grams in its fixed macro colour.
class DiaryMealMacroTiles extends StatelessWidget {
  /// Creates the tiles for the given grams.
  const new({
    required this.protein,
    required this.carbs,
    required this.fat,
    super.key,
  });

  /// Protein in grams, or null when an entry does not list it.
  final double? protein;

  /// Carbs in grams, or null when an entry does not list it.
  final double? carbs;

  /// Fat in grams, or null when an entry does not list it.
  final double? fat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accents = MetricAccentColors.of(context);
    final grams = NumberFormat(
      '#,##0.#',
      Localizations.localeOf(context).toLanguageTag(),
    );
    final tiles = [
      (
        DiaryBudgetMacroKind.protein,
        l10n.diaryDashboardMacroProteinShort,
        l10n.caloriesProteinLabel,
        protein,
        accents.protein,
      ),
      (
        DiaryBudgetMacroKind.carbs,
        l10n.diaryDashboardMacroCarbsShort,
        l10n.caloriesCarbsLabel,
        carbs,
        accents.carbs,
      ),
      (
        DiaryBudgetMacroKind.fat,
        l10n.diaryDashboardMacroFatShort,
        l10n.caloriesFatLabel,
        fat,
        accents.fat,
      ),
    ];
    return Row(
      spacing: AppSpacing.xs,
      children: [
        for (final (kind, letter, label, value, color) in tiles)
          Expanded(
            child: _MacroTile(
              key: DiaryMealPageKeys.macroTile(kind),
              letter: letter,
              label: label,
              value: value == null
                  ? l10n.eatPageMealUnknownValue
                  : '${grams.format(value)} ${l10n.caloriesUnitGram}',
              color: color,
            ),
          ),
      ],
    );
  }
}

class _MacroTile extends StatelessWidget {
  const new({
    required this.letter,
    required this.label,
    required this.value,
    required this.color,
    super.key,
  });

  final String letter;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      label: label,
      value: value,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                letter,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: context
                      .graphitNumberOn(theme.textTheme.titleMedium)
                      ?.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The switch of the page: the table counts the eaten entries only, or the
/// planned ones too.
class DiaryMealPlansSwitch extends StatelessWidget {
  /// Creates the switch; [withPlanned] is the picked side.
  const new({required this.withPlanned, required this.onChanged, super.key});

  /// Whether the planned entries count.
  final bool withPlanned;

  /// Called with the side the user picks.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget side(Key key, String label, {required bool plans}) {
      final picked = withPlanned == plans;
      return ChoiceChip(
        key: key,
        avatar: picked
            ? Icon(
                Icons.check_rounded,
                key: DiaryMealPageKeys.switchSelected,
                color: Theme.of(context).colorScheme.surface,
              )
            : null,
        showCheckmark: false,
        label: Text(label),
        selected: picked,
        onSelected: (_) => onChanged(plans),
      );
    }

    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        side(
          DiaryMealPageKeys.switchEaten,
          l10n.diaryBalanceEatenLabel,
          plans: false,
        ),
        side(
          DiaryMealPageKeys.switchWithPlanned,
          l10n.diaryMealPageWithPlanned,
          plans: true,
        ),
      ],
    );
  }
}

/// A heading of the page, with an action at its end when there is one.
class DiaryMealPageHeading extends StatelessWidget {
  /// Creates the heading [label].
  const new({required this.label, this.action, super.key});

  /// The heading's text.
  final String label;

  /// What stands at the end of the heading.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}
