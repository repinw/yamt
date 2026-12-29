import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_layout.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_texts.dart';

/// One ingredient: the picture over its kcal, the name with the amount at the
/// right, fat, carbs and protein with the state at the right, and at the end
/// an arrow or the page's buttons. Built by `AppIngredientRows`.
class AppIngredientRow extends StatelessWidget {
  /// Creates the row of [ingredient].
  const new({required this.ingredient, required this.layout, super.key});

  /// The food of the row.
  final AppIngredient ingredient;

  /// What the list's rows share.
  final AppIngredientLayout layout;

  // The amount takes a tap: a place of its own beside the name.
  bool get _hasAmountTap => ingredient.onAmountTap != null;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final picture = _picture(context);
    final texts = AppIngredientTexts(ingredient: ingredient, layout: layout);
    final end = [
      if (ingredient.opens)
        Icon(
          Icons.chevron_right_rounded,
          key: ingredient.arrowKey,
          size: AppSizes.listChevron,
          color: colors.muted,
        ),
      for (final button in ingredient.buttons)
        IconButton(
          key: button.key,
          tooltip: button.tooltip,
          onPressed: button.onPressed,
          icon: Icon(button.icon, color: colors.muted),
        ),
    ];
    final amountTap = _hasAmountTap ? _amountButton(context) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          button: ingredient.opens ? true : null,
          child: AppInkWell(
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
                              picture,
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [?amountTap, ...end],
                              ),
                            ],
                          ),
                        ),
                        texts,
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              picture,
                              const SizedBox(width: AppSpacing.md),
                              // The macros use the room under the amount.
                              Expanded(
                                child: Stack(
                                  alignment: Alignment.topRight,
                                  children: [texts, ?amountTap],
                                ),
                              ),
                            ],
                          ),
                        ),
                        ...end,
                      ],
                    ),
            ),
          ),
        ),
        ?ingredient.below,
      ],
    );
  }

  Widget _picture(BuildContext context) {
    final id = ingredient.id;
    final piece = AppKcalPicture(
      picture: KeyedSubtree(
        key: Key('ingredient_image_$id'),
        child: ingredient.isLeftOut
            ? Opacity(
                opacity: AppFoodLabel.rowLeftOutOpacity,
                child: ingredient.picture,
              )
            : ingredient.picture,
      ),
      width: layout.pictureWidth,
      pictureHeight: AppFoodLabel.rowPicture,
      barHeight: AppFoodLabel.rowKcalBar,
      radius: AppFoodLabel.rowPictureRadius,
      kcal: layout.kcalOf(ingredient),
      readsKcal: false,
    );
    return ExcludeSemantics(
      child: KeyedSubtree(
        key: Key('ingredient_picture_$id'),
        child: switch (ingredient.badge) {
          final badge? => Stack(
            clipBehavior: Clip.none,
            children: [
              piece,
              Positioned(
                top: -AppSpacing.xxs,
                right: -AppSpacing.xxs,
                child: badge,
              ),
            ],
          ),
          null => piece,
        },
      ),
    );
  }

  /// The underlined amount; a tap changes it.
  Widget _amountButton(BuildContext context) {
    final isStacked = layout.isStacked;
    return AppInkWell(
      onTap: ingredient.onAmountTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppSizes.minTapTarget,
          minHeight: AppSizes.minTapTarget,
        ),
        child: Align(
          alignment: isStacked ? Alignment.centerRight : Alignment.topRight,
          widthFactor: 1,
          heightFactor: 1,
          // Beside the name, the amount stands on its line.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: isStacked ? 0 : AppFoodLabel.rowPicture,
            ),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: AppIngredientAmount(ingredient: ingredient),
            ),
          ),
        ),
      ),
    );
  }
}
