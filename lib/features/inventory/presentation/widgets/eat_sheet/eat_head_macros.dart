import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The largest value the columns of the head must hold, in g.
const _widestValue = 999.9;

/// The largest energy the row of the head must hold, in kcal.
const _widestKcal = 9999;

/// The share of a column beside the carbs column, as a flex factor.
const _columnFlex = 100;

/// The kcal of the energy row of [facts], such as "170 kcal", or null when
/// they are unknown.
String? eatHeadKcal(AppLocalizations l10n, List<NutritionFactsRow> facts) {
  final energy = facts.firstWhereOrNull(
    (row) => row.label == l10n.caloriesNutritionTableEnergy,
  );
  final lines = energy?.eaten.split('\n');
  return lines == null || lines.length < 2 ? null : lines.last;
}

/// Whether the macros of the head stand one under the other, because the
/// largest value or a word does not fit its column side by side. It depends
/// on the text size and the width only, so typing never switches it.
bool eatHeadUsesRows(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final inner = MediaQuery.sizeOf(context).width - 2 * AppSpacing.xxl;
  final column =
      (inner - 2 * AppFoodLabel.headMacroGap) /
      (2 + AppFoodLabel.headCarbsColumn);
  final value =
      '${NumberFormat.decimalPattern(l10n.localeName).format(_widestValue)} '
      '${l10n.caloriesUnitGram}';
  final valueWidth = measureTextWidth(context, value, _valueStyle(context));
  bool fits(String word, double width) =>
      valueWidth <= width &&
      measureTextWidth(context, word, _wordStyle(context)) <= width;
  return !(fits(l10n.caloriesFatLabel, column) &&
      fits(l10n.caloriesProteinLabel, column) &&
      fits(l10n.caloriesCarbsLabel, column * AppFoodLabel.headCarbsColumn));
}

/// Whether in rows each value stands below its word, because a word and the
/// largest value do not fit on one line. Side by side a longer value would
/// break the word and make the head higher while the amount is typed.
bool _stacksValues(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final number = NumberFormat.decimalPattern(l10n.localeName);
  final inner =
      MediaQuery.sizeOf(context).width - 2 * AppSpacing.xxl - AppSpacing.xs;
  bool tooWide(String word, String value, TextStyle style) =>
      measureTextWidth(context, word, style) +
          measureTextWidth(
            context,
            value,
            context.graphitRegularNumberOn(style),
          ) >
      inner;
  final grams = '${number.format(_widestValue)} ${l10n.caloriesUnitGram}';
  return [
        l10n.caloriesFatLabel,
        l10n.caloriesCarbsLabel,
        l10n.caloriesProteinLabel,
      ].any((word) => tooWide(word, grams, _wordStyle(context))) ||
      tooWide(
        l10n.caloriesNutritionTableEnergy,
        '${number.format(_widestKcal)} ${l10n.caloriesUnitKcal}',
        _energyStyle(context),
      );
}

TextStyle _valueStyle(BuildContext context) => context
    .graphitRegularNumberOn(Theme.of(context).textTheme.titleLarge)!
    .copyWith(height: AppFoodLabel.headMacroLineHeight);

TextStyle _wordStyle(BuildContext context) => Theme.of(context)
    .textTheme
    .labelMedium!
    .copyWith(
      fontSize: AppFoodLabel.headSmallText,
      height: AppFoodLabel.headMacroLineHeight,
    );

/// The word "Brennwert" of the energy row, heavier than the macro words.
TextStyle _energyStyle(BuildContext context) =>
    Theme.of(context).textTheme.titleSmall!.copyWith(
      color: FoodLabelColors.of(context).ink,
      fontSize: AppFoodLabel.headSmallText,
      height: AppFoodLabel.headMacroLineHeight,
    );

/// Fat, carbs and protein of the head, each as the eaten column of its row in
/// the table, or "–" without one; side by side, or in rows.
class EatHeadMacros extends StatelessWidget {
  /// Creates the macros of the table rows [facts].
  const new({
    required this.facts,
    required this.asRows,
    this.energyKey,
    super.key,
  });

  /// The rows of the nutrition table.
  final List<NutritionFactsRow> facts;

  /// Whether the macros stand one under the other. The kcal then stand as a
  /// first row, since no strip shows them.
  final bool asRows;

  /// Key of that row, by which the page finds the kcal.
  final Key? energyKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accents = MetricAccentColors.of(context);
    final stacks = asRows && _stacksValues(context);
    final cells = [
      for (final (id, label, color) in [
        ('fat', l10n.caloriesFatLabel, accents.fat),
        ('carbs', l10n.caloriesCarbsLabel, accents.carbs),
        ('protein', l10n.caloriesProteinLabel, accents.protein),
      ])
        _cell(context, id: id, label: label, color: color, stacks: stacks),
    ];
    // Rows stand closer together, so a head at large text stays whole.
    final top = asRows ? AppSpacing.xs : AppFoodLabel.headMacrosTop;
    final gap = asRows ? AppSpacing.xxs : AppSpacing.tight;
    final energy = _energyStyle(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The kcal stand like a macro row: word left, value right.
        if (asRows)
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xxl,
              top,
              AppSpacing.xxl,
              gap,
            ),
            child: KeyedSubtree(
              key: energyKey,
              child: KeyedSubtree(
                key: const Key('eat_head_brennwert'),
                child: _row(
                  stacks: stacks,
                  word: Text(l10n.caloriesNutritionTableEnergy, style: energy),
                  value: Text(
                    eatHeadKcal(l10n, facts) ?? l10n.eatPageAmountUnknown,
                    style: context.graphitRegularNumberOn(energy),
                  ),
                ),
              ),
            ),
          ),
        Padding(
          key: const Key('eat_head_macros'),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            asRows ? 0 : top,
            AppSpacing.xxl,
            AppSpacing.tight,
          ),
          child: asRows
              ? Column(spacing: gap, children: cells)
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppFoodLabel.headMacroGap,
                  children: [
                    for (final (index, cell) in cells.indexed)
                      Expanded(
                        flex: index == 1
                            ? (AppFoodLabel.headCarbsColumn * _columnFlex)
                                  .round()
                            : _columnFlex,
                        child: cell,
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _cell(
    BuildContext context, {
    required String id,
    required String label,
    required Color color,
    required bool stacks,
  }) {
    final row = facts.firstWhereOrNull((row) => row.label == label);
    final shown = row?.accent ?? color;
    final word = Text(
      label,
      key: Key('eat_head_macro_word_$id'),
      style: _wordStyle(context).copyWith(color: shown),
    );
    final style = asRows
        ? context.graphitRegularNumberOn(_wordStyle(context))!
        : _valueStyle(context);
    final number = Text(
      row?.eaten ?? AppLocalizations.of(context)!.eatPageAmountUnknown,
      key: Key('eat_head_macro_value_$id'),
      style: style.copyWith(color: shown),
    );
    return KeyedSubtree(
      key: Key('eat_head_macro_$id'),
      child: asRows
          ? _row(word: word, value: number, stacks: stacks)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxs,
              children: [number, word],
            ),
    );
  }

  /// The word left and the value right, on one line or the value below.
  static Widget _row({
    required Widget word,
    required Widget value,
    required bool stacks,
  }) => stacks
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            word,
            Align(alignment: Alignment.centerRight, child: value),
          ],
        )
      : Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: AppSpacing.xs,
          children: [
            Flexible(child: word),
            value,
          ],
        );
}
