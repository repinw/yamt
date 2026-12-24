import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_framed_box.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_title.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The ingredients of a meal in the frame "Zutaten", always open. All rows
/// share one picture width and one set of macro columns.
class EatIngredientList extends StatelessWidget {
  /// Creates the list of [ingredients], with [footer] rows below them.
  const new({
    required this.ingredients,
    this.footer = const <Widget>[],
    super.key,
  });

  /// The rows.
  final List<EatIngredient> ingredients;

  /// Further rows below the ingredients, such as the link to add one.
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    return EatFramedBox(
      child: LayoutBuilder(
        key: const Key('eat_ingredient_list'),
        builder: (context, constraints) {
          final layout = _layout(context, constraints.maxWidth);
          final rows = [
            for (final ingredient in ingredients)
              EatIngredientRow(
                key: ValueKey('eat_ingredient_row_${ingredient.id}'),
                ingredient: ingredient,
                layout: layout,
              ),
            for (final row in footer)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: row,
              ),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EatLabelTitle(text: l10n.preparedMealIngredientsTitle),
              for (final (index, row) in rows.indexed)
                // In front, else the ground of the row covers the line.
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: index < rows.length - 1
                          ? BorderSide(color: colors.rule)
                          : BorderSide.none,
                    ),
                  ),
                  child: row,
                ),
            ],
          );
        },
      ),
    );
  }

  /// What all rows of a list [width] wide share.
  EatIngredientLayout _layout(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context)!;
    final accents = MetricAccentColors.of(context);
    final number = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 1;
    final macros = [
      for (final (id, letter, color, valueOf) in [
        (
          'fat',
          l10n.caloriesFatShortLetter,
          accents.fat,
          (EatIngredient food) => food.fat,
        ),
        (
          'carbs',
          l10n.caloriesCarbsShortLabel,
          accents.carbs,
          (EatIngredient food) => food.carbs,
        ),
        (
          'protein',
          l10n.caloriesProteinShortLetter,
          accents.protein,
          (EatIngredient food) => food.protein,
        ),
      ])
        (
          id: id,
          letter: letter,
          color: color,
          values: [
            for (final food in ingredients)
              switch (valueOf(food)) {
                final value? => number.format(value),
                null => l10n.eatPageAmountUnknown,
              },
          ],
        ),
    ];
    final columns = [
      for (final macro in macros)
        EatIngredientColumn(
          id: macro.id,
          letter: macro.letter,
          color: macro.color,
          width: _widest(context, [
            for (final value in macro.values) '${macro.letter} $value',
          ], EatIngredientRow.macroStyle(context, isNumber: true)),
        ),
    ];
    final kcal = [
      for (final food in ingredients)
        switch (food.kcal) {
          final kcal? =>
            '${number.format(kcal.round())} ${l10n.caloriesUnitKcal}',
          null => null,
        },
    ];
    final pictureWidth = AppKcalPicture.widthFor(
      context,
      kcal.nonNulls,
      barHeight: AppFoodLabel.rowKcalBar,
    );

    // At large text the name and the macros take the whole width under the
    // picture and the amount.
    final hasRemove = ingredients.any((food) => food.onRemove != null);
    final amounts = _widest(context, [
      for (final food in ingredients) food.amount,
    ], EatIngredientRow.amountStyle(context));
    final canTapAmount = ingredients.any((food) => food.onAmountTap != null);
    final textWidth =
        width -
        pictureWidth -
        AppSpacing.md -
        (canTapAmount ? math.max(amounts, AppSizes.minTapTarget) : amounts) -
        AppSpacing.xs -
        (hasRemove ? kMinInteractiveDimension : 0);
    final nameStyle = EatIngredientRow.nameStyle(context);
    final isStacked = ingredients.any(
      (food) =>
          measureWidestWord(context, food.food.name, nameStyle) > textWidth ||
          columns.any((column) => column.width > textWidth),
    );

    return EatIngredientLayout(
      pictureWidth: pictureWidth,
      columns: columns,
      isStacked: isStacked,
      kcal: {
        for (final (index, food) in ingredients.indexed) food.id: kcal[index],
      },
      values: {
        for (final (index, food) in ingredients.indexed)
          food.id: [for (final macro in macros) macro.values[index]],
      },
    );
  }

  static double _widest(
    BuildContext context,
    Iterable<String> texts,
    TextStyle style,
  ) => texts.fold(
    0,
    (widest, text) =>
        math.max(widest, measureTextWidth(context, text, style).ceilToDouble()),
  );
}
