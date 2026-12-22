import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_meal_view_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The protein, carbs and fat of the meal in three tiles side by side, each
/// with its grams on top in its fixed macro colour and its word below.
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
    final grams = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    // The word below the value, the full name a screen reader says, the
    // grams and the colour of each tile.
    final tiles = [
      (
        DiaryBudgetMacroKind.protein,
        l10n.caloriesProteinLabel,
        l10n.caloriesProteinLabel,
        protein,
        accents.protein,
      ),
      (
        DiaryBudgetMacroKind.carbs,
        l10n.diaryBudgetCarbsLabel,
        l10n.caloriesCarbsLabel,
        carbs,
        accents.carbs,
      ),
      (
        DiaryBudgetMacroKind.fat,
        l10n.caloriesFatLabel,
        l10n.caloriesFatLabel,
        fat,
        accents.fat,
      ),
    ];
    return Row(
      spacing: AppSpacing.xs,
      children: [
        for (final (kind, word, name, value, color) in tiles)
          Expanded(
            child: _MacroTile(
              kind: kind,
              word: word,
              name: name,
              value: value == null
                  ? l10n.eatPageMealUnknownValue
                  : l10n.progressGrams(grams.format(value.round())),
              color: color,
            ),
          ),
      ],
    );
  }
}

class _MacroTile extends StatelessWidget {
  const new({
    required this.kind,
    required this.word,
    required this.name,
    required this.value,
    required this.color,
  });

  final DiaryBudgetMacroKind kind;
  final String word;
  final String name;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      key: DiaryMealPageKeys.macroTile(kind),
      label: name,
      value: value,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppMealView.macroTileRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  key: DiaryMealPageKeys.macroValue(kind),
                  maxLines: 1,
                  style: context
                      .graphitNumberOn(theme.textTheme.titleMedium)
                      ?.copyWith(color: color),
                ),
              ),
              Text(
                word,
                key: DiaryMealPageKeys.macroWord(kind),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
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
/// planned ones too. One segmented control, right-aligned.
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
    // The segments are equally wide; the content of each stands in the middle
    // of its segment, so a side without the mark has no room kept for it.
    ButtonSegment<bool> side(Key key, String label, {required bool plans}) {
      return ButtonSegment(
        value: plans,
        label: KeyedSubtree(
          key: key,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.tight,
            ),
            // Fills the segment, so the key covers it whole.
            child: Align(
              child: _SwitchSide(label: label, picked: withPlanned == plans),
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerRight,
      child: SegmentedButton<bool>(
        key: DiaryMealPageKeys.switchControl,
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.minTapTarget),
          padding: EdgeInsets.zero,
        ),
        segments: [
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
        selected: {withPlanned},
        onSelectionChanged: (picked) => onChanged(picked.first),
      ),
    );
  }
}

class _SwitchSide extends StatelessWidget {
  const new({required this.label, required this.picked});

  final String label;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    // The mark and the words stand side by side, the mark above the words
    // when a large text leaves no room for both; the words wrap and are
    // never cut.
    return Wrap(
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.tight,
      children: [
        if (picked)
          const Icon(
            Icons.check_rounded,
            key: DiaryMealPageKeys.switchSelected,
            size: AppMealView.switchMark,
          ),
        Text(label, textAlign: TextAlign.center),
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
            style: context
                .graphitNameOn(theme.textTheme.titleSmall)
                ?.copyWith(color: theme.colorScheme.onSurface),
          ),
        ),
        ?action,
      ],
    );
  }
}
