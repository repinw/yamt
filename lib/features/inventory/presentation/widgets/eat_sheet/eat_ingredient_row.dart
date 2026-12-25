import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_ingredient.dart';

/// A macro column of the ingredient list, the same for every row.
class EatIngredientColumn {
  /// Creates the column.
  const new({
    required this.id,
    required this.letter,
    required this.color,
    required this.width,
  });

  /// Names the column in the keys of its cells.
  final String id;

  /// Letters before the value, such as "KH".
  final String letter;

  /// Colour of the value.
  final Color color;

  /// Width of the widest cell.
  final double width;
}

/// What all rows of one ingredient list share, so they line up.
class EatIngredientLayout {
  /// Creates the layout.
  const new({
    required this.pictureWidth,
    required this.columns,
    required this.isStacked,
    required this.kcal,
    required this.values,
  });

  /// Width of the picture with its kcal strip.
  final double pictureWidth;

  /// Fat, carbs and protein.
  final List<EatIngredientColumn> columns;

  /// Whether name and macros stand under the picture and the amount.
  final bool isStacked;

  /// The text of the kcal strip per row, or null without a strip.
  final Map<String, String?> kcal;

  /// The texts of the macro values per row, in the order of [columns].
  final Map<String, List<String>> values;
}

/// One row of the ingredient list: the picture over its kcal, the name over
/// fat, carbs and protein, the amount and the button that takes it out.
class EatIngredientRow extends StatelessWidget {
  /// Creates the row of [ingredient].
  const new({required this.ingredient, required this.layout, super.key});

  /// The food of the row.
  final EatIngredient ingredient;

  /// What the list's rows share.
  final EatIngredientLayout layout;

  /// Style of the name.
  static TextStyle nameStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleSmall!
          .copyWith(color: FoodLabelColors.of(context).ink);

  /// Style of the amount.
  static TextStyle amountStyle(BuildContext context) => context
      .graphitNumberOn(Theme.of(context).textTheme.titleSmall)!
      .copyWith(
        color: FoodLabelColors.of(context).ink,
        height: AppFoodLabel.rowAmountLineHeight,
      );

  /// Style of a macro cell; its number [isNumber] is in the number style.
  static TextStyle macroStyle(BuildContext context, {bool isNumber = false}) {
    final style = Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: AppFoodLabel.headSmallText,
      color: FoodLabelColors.of(context).muted,
    );
    return isNumber ? context.graphitRegularNumberOn(style)! : style;
  }

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final editor = ingredient.editor;
    final errorText = ingredient.errorText;
    final id = ingredient.id;

    final piece = KeyedSubtree(
      key: Key('eat_ingredient_picture_$id'),
      child: AppKcalPicture(
        picture: KeyedSubtree(
          key: Key('eat_ingredient_image_$id'),
          child: AppItemPicture(
            name: ingredient.food.name,
            icon: ingredient.food.icon,
            imageUrl: ingredient.food.imageUrl,
            imageBytes: ingredient.food.imageBytes,
            fillsFrame: true,
          ),
        ),
        width: layout.pictureWidth,
        pictureHeight: AppFoodLabel.rowPicture,
        barHeight: AppFoodLabel.rowKcalBar,
        radius: AppFoodLabel.rowPictureRadius,
        kcal: layout.kcal[id],
      ),
    );
    final end = [_amount(context), ?_remove(context)];

    return ColoredBox(
      color: ingredient.isOpen ? colors.paper : colors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppInkWell(
            onTap: ingredient.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: layout.isStacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.tight,
                      children: [
                        // An amount too wide to stand beside the picture
                        // goes under it.
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              piece,
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: end,
                              ),
                            ],
                          ),
                        ),
                        _texts(context),
                      ],
                    )
                  : Row(
                      children: [
                        piece,
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: _texts(context)),
                        const SizedBox(width: AppSpacing.xs),
                        ...end,
                      ],
                    ),
            ),
          ),
          if (ingredient.isOpen && editor != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: editor,
            ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Text(
                errorText,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }

  /// The name over the macros; the name stands beside the picture and the
  /// macros beside the strip.
  Widget _texts(BuildContext context) {
    final id = ingredient.id;
    final values = layout.values[id]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: layout.isStacked ? 0 : AppFoodLabel.rowPicture,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              ingredient.food.name,
              key: Key('eat_ingredient_name_$id'),
              style: nameStyle(context),
            ),
          ),
        ),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final (index, column) in layout.columns.indexed)
              SizedBox(
                width: column.width,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${column.letter}$noBreakSpace'),
                      TextSpan(
                        text: values[index],
                        style: macroStyle(
                          context,
                          isNumber: true,
                        ).copyWith(color: column.color),
                      ),
                    ],
                  ),
                  key: Key('eat_ingredient_macro_${column.id}_$id'),
                  style: macroStyle(context),
                  softWrap: false,
                ),
              ),
          ],
        ),
        if (ingredient.note case final note?)
          Text(note, key: ingredient.noteKey, style: macroStyle(context)),
      ],
    );
  }

  /// The amount, dashed where a tap types it.
  Widget _amount(BuildContext context) {
    final onTap = ingredient.onAmountTap;
    final colors = FoodLabelColors.of(context);
    final text = Text(
      ingredient.amount,
      key: Key('eat_ingredient_amount_${ingredient.id}'),
      softWrap: false,
      style: amountStyle(context).copyWith(
        decoration: onTap == null ? null : TextDecoration.underline,
        decorationStyle: TextDecorationStyle.dashed,
        decorationColor: colors.muted,
      ),
    );
    return onTap == null
        ? text
        : AppInkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: AppSizes.minTapTarget,
                minHeight: AppSizes.minTapTarget,
              ),
              child: Align(
                alignment: Alignment.centerRight,
                widthFactor: 1,
                heightFactor: 1,
                child: text,
              ),
            ),
          );
  }

  Widget? _remove(BuildContext context) {
    final onRemove = ingredient.onRemove;
    return onRemove == null
        ? null
        : IconButton(
            key:
                ingredient.removeKey ??
                Key('eat_ingredient_remove_${ingredient.id}'),
            tooltip: ingredient.removeTooltip,
            onPressed: onRemove,
            icon: Icon(
              Icons.close_rounded,
              color: FoodLabelColors.of(context).muted,
            ),
          );
  }
}
