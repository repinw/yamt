import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_layout.dart';

/// The amount of an ingredient on one line, underlined where a tap changes
/// it.
class AppIngredientAmount extends StatelessWidget {
  /// Creates the amount of [ingredient].
  const new({required this.ingredient, super.key});

  /// The food of the row.
  final AppIngredient ingredient;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final hasTap = ingredient.onAmountTap != null;
    return Text(
      ingredient.amount ?? '',
      key: Key('ingredient_amount_${ingredient.id}'),
      softWrap: false,
      style: _struck(context, appIngredientAmountStyle(context), ingredient)
          .copyWith(
            decoration: hasTap ? TextDecoration.underline : null,
            decorationStyle: hasTap ? TextDecorationStyle.dashed : null,
            decorationColor: hasTap ? colors.muted : null,
          ),
    );
  }
}

/// The name with the amount, the macros with the state, and the notes.
class AppIngredientTexts extends StatelessWidget {
  /// Creates the texts of [ingredient].
  const new({required this.ingredient, required this.layout, super.key});

  /// The food of the row.
  final AppIngredient ingredient;

  /// What the list's rows share.
  final AppIngredientLayout layout;

  @override
  Widget build(BuildContext context) {
    final id = ingredient.id;
    final small = appIngredientMacroStyle(context);
    final nameStyle = appIngredientNameStyle(context);
    final amount = ingredient.onAmountTap == null ? ingredient.amount : null;
    final state = ingredient.state;
    final room = layout.textWidth(ingredient);
    final stateStyle = appIngredientStateStyle(context).copyWith(
      color: ingredient.stateWarns ? FoodLabelColors.of(context).low : null,
    );

    // Beside the name while its longest word and the amount fit; else amount
    // and state go under the macros.
    final amountFits =
        amount == null ||
        (!layout.isStacked &&
            measureWidestWord(context, ingredient.name, nameStyle) +
                    AppSpacing.xs +
                    measureTextWidth(
                      context,
                      amount,
                      appIngredientAmountStyle(context),
                    ) <=
                room);
    final macrosWidth = ingredient.hasValues ? layout.macrosWidth : 0.0;
    final stateFits =
        state == null ||
        (amountFits &&
            !layout.isStacked &&
            macrosWidth +
                    AppSpacing.xs +
                    measureTextWidth(context, state, stateStyle) <=
                room);
    final amountText = amount == null
        ? null
        : AppIngredientAmount(ingredient: ingredient);
    final stateText = state == null
        ? null
        : Text(
            state,
            key: Key('ingredient_state_$id'),
            textAlign: TextAlign.end,
            style: stateStyle,
          );

    return Semantics(
      label: layout.spoken(ingredient),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: layout.isStacked ? 0 : AppFoodLabel.rowPicture,
            ),
            child: Padding(
              padding: EdgeInsets.only(
                right: layout.amountTapWidth(context, ingredient),
              ),
              child: Row(
                spacing: AppSpacing.xs,
                children: [
                  Expanded(
                    child: Text(
                      ingredient.name,
                      key: Key('ingredient_name_$id'),
                      style: _struck(context, nameStyle, ingredient),
                    ),
                  ),
                  if (amountFits) ?amountText,
                ],
              ),
            ),
          ),
          Row(
            spacing: AppSpacing.xs,
            children: [
              Expanded(
                // Without values the line keeps its height, so the list does
                // not jump when they come.
                child: ingredient.hasValues
                    ? _macros(context)
                    : Text.rich(
                        TextSpan(
                          text: noBreakSpace,
                          children: [
                            TextSpan(
                              text: noBreakSpace,
                              style: appIngredientMacroStyle(
                                context,
                                isNumber: true,
                              ),
                            ),
                          ],
                        ),
                        style: small,
                      ),
              ),
              if (stateFits) ?stateText,
            ],
          ),
          for (final (index, note) in ingredient.notes.indexed)
            Text(
              note,
              key: index == 0 ? ingredient.noteKey : null,
              style: small,
            ),
          if (ingredient.warning case final warning?)
            Text(
              warning,
              style: small.copyWith(color: FoodLabelColors.of(context).low),
            ),
          if (!amountFits)
            Align(alignment: Alignment.topRight, child: amountText),
          if (!stateFits)
            Align(alignment: Alignment.topRight, child: stateText),
        ],
      ),
    );
  }

  Widget _macros(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    children: [
      for (final column in layout.columns)
        SizedBox(
          width: column.width,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${column.letter}$noBreakSpace'),
                TextSpan(
                  text: layout.macroText(column.valueOf(ingredient)),
                  style: appIngredientMacroStyle(
                    context,
                    isNumber: true,
                  ).copyWith(color: column.color),
                ),
              ],
            ),
            key: Key('ingredient_macro_${column.id}_${ingredient.id}'),
            style: appIngredientMacroStyle(context),
            softWrap: false,
          ),
        ),
    ],
  );
}

// [style], struck through and muted for a left-out [ingredient].
TextStyle _struck(
  BuildContext context,
  TextStyle style,
  AppIngredient ingredient,
) => ingredient.isLeftOut
    ? style.copyWith(
        color: FoodLabelColors.of(context).muted,
        decoration: TextDecoration.lineThrough,
      )
    : style;
