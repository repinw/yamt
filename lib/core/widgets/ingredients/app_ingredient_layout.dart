import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A macro column of the ingredient rows, the same for every row of a list.
typedef AppIngredientColumn = ({
  String id,
  String letter,
  String word,
  Color color,
  double width,
  double? Function(AppIngredient) valueOf,
});

/// What all rows of one ingredient list share, so they line up.
class AppIngredientLayout {
  const new _({
    required this.width,
    required this.pictureWidth,
    required this.columns,
    required this.isStacked,
    required this._number,
    required this._l10n,
  });

  /// The layout of [ingredients] in a list [width] wide.
  factory of(
    BuildContext context,
    List<AppIngredient> ingredients,
    double width,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final accents = MetricAccentColors.of(context);
    final number = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 1;
    final macroStyle = appIngredientMacroStyle(context, isNumber: true);
    final withValues = ingredients.where((food) => food.hasValues);
    AppIngredientColumn column(
      String id,
      String letter,
      String word,
      Color color,
      double? Function(AppIngredient) valueOf,
    ) => (
      id: id,
      letter: letter,
      word: word,
      color: color,
      valueOf: valueOf,
      width: _widest(context, [
        for (final food in withValues)
          '$letter ${_text(l10n, number, valueOf(food))}',
      ], macroStyle),
    );
    final columns = [
      column(
        'fat',
        l10n.caloriesFatShortLetter,
        l10n.caloriesFatLabel,
        accents.fat,
        (food) => food.fat,
      ),
      column(
        'carbs',
        l10n.caloriesCarbsShortLabel,
        l10n.caloriesCarbsLabel,
        accents.carbs,
        (food) => food.carbs,
      ),
      column(
        'protein',
        l10n.caloriesProteinShortLetter,
        l10n.caloriesProteinLabel,
        accents.protein,
        (food) => food.protein,
      ),
    ];
    final kcal = [for (final food in ingredients) ?_kcal(l10n, food)];
    final pictureWidth = AppKcalPicture.widthFor(
      context,
      // Before the values come, the pictures keep the room of their bars.
      kcal.isEmpty ? [l10n.commonKcalEstimated(_usualKcal)] : kcal,
      barHeight: AppFoodLabel.rowKcalBar,
    );
    final nameStyle = appIngredientNameStyle(context);
    final stateStyle = appIngredientStateStyle(context);
    final layout = AppIngredientLayout._(
      width: width,
      pictureWidth: pictureWidth,
      columns: columns,
      isStacked: false,
      number: number,
      l10n: l10n,
    );
    // At large text the name and the macros take the whole width under the
    // picture. All rows of a list do, or none.
    final isStacked = ingredients.any((food) {
      final room = layout.textWidth(food);
      return measureWidestWord(context, food.name, nameStyle) >
              room - layout.amountTapWidth(context, food) ||
          measureWidestWord(context, food.state ?? '', stateStyle) > room ||
          (food.hasValues && columns.any((column) => column.width > room));
    });
    return AppIngredientLayout._(
      width: width,
      pictureWidth: pictureWidth,
      columns: columns,
      isStacked: isStacked,
      number: number,
      l10n: l10n,
    );
  }

  // The longest usual text of the bar.
  static const _usualKcal = 888;

  /// Width of the whole row.
  final double width;

  /// Width of the picture with its kcal bar.
  final double pictureWidth;

  /// Fat, carbs and protein.
  final List<AppIngredientColumn> columns;

  /// Whether name and macros stand under the picture.
  final bool isStacked;

  final NumberFormat _number;
  final AppLocalizations _l10n;

  /// Width of the three macros on one line.
  double get macrosWidth =>
      columns.fold<double>(0, (sum, column) => sum + column.width) +
      AppSpacing.xs * (columns.length - 1);

  /// The room beside the picture, up to the arrow or the buttons of [food].
  double textWidth(AppIngredient food) =>
      width -
      (isStacked ? 0 : pictureWidth + AppSpacing.md) -
      (food.opens ? AppSizes.listChevron : 0) -
      kMinInteractiveDimension * food.buttons.length;

  /// The place at the right of the name for an amount that takes a tap, with
  /// the gap before it. In a stacked row it stands beside the picture.
  double amountTapWidth(BuildContext context, AppIngredient food) =>
      food.onAmountTap == null || isStacked
      ? 0
      : AppSpacing.xs +
            math.max(
              AppSizes.minTapTarget,
              _widest(context, [
                food.amount ?? '',
              ], appIngredientAmountStyle(context)),
            );

  /// The text of the kcal bar of [food], or null without a bar.
  String? kcalOf(AppIngredient food) => _kcal(_l10n, food);

  /// The text of the macro [value], "–" when it is unknown.
  String macroText(double? value) => _text(_l10n, _number, value);

  /// The row of [food] as a screen reader says it, without its amount where
  /// a tap on the amount has its own place.
  String spoken(AppIngredient food) => [
    food.name,
    if (food.onAmountTap == null) ?food.amount,
    if (kcalOf(food) case final kcal?) spokenKcalText(_l10n, kcal),
    if (!food.isLeftOut)
      for (final column in columns)
        if (column.valueOf(food) case final value?)
          _l10n.productSearchLabelMacro(column.word, macroText(value)),
    ...food.notes,
    ?food.warning,
    ?food.state,
  ].map((text) => spokenKcalText(_l10n, text)).join(', ');

  static String? _kcal(AppLocalizations l10n, AppIngredient food) =>
      switch (food.kcal) {
        final kcal? when !food.isLeftOut => appKcalText(
          l10n,
          kcal,
          estimated: food.isEstimated,
        ),
        _ => null,
      };

  static String _text(
    AppLocalizations l10n,
    NumberFormat number,
    double? value,
  ) => value == null ? l10n.eatPageAmountUnknown : number.format(value);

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

/// Style of the name in an ingredient row.
TextStyle appIngredientNameStyle(BuildContext context) =>
    Theme.of(context).textTheme.titleSmall!
        .copyWith(color: FoodLabelColors.of(context).ink);

/// Style of the amount in an ingredient row.
TextStyle appIngredientAmountStyle(BuildContext context) => context
    .graphitNumberOn(Theme.of(context).textTheme.titleSmall)!
    .copyWith(
      color: FoodLabelColors.of(context).ink,
      height: AppFoodLabel.rowAmountLineHeight,
    );

/// Style of the macros, the notes and the state; a macro's number is in the
/// number style ([isNumber]).
TextStyle appIngredientMacroStyle(
  BuildContext context, {
  bool isNumber = false,
}) {
  final style = Theme.of(context).textTheme.bodyMedium!.copyWith(
    fontSize: AppFoodLabel.headSmallText,
    color: FoodLabelColors.of(context).muted,
  );
  return isNumber ? context.graphitRegularNumberOn(style)! : style;
}

/// Style of the state word, such as "bereit".
TextStyle appIngredientStateStyle(BuildContext context) => Theme.of(context)
    .textTheme
    .labelLarge!
    .copyWith(
      fontSize: AppFoodLabel.headSmallText,
      color: FoodLabelColors.of(context).muted,
    );
