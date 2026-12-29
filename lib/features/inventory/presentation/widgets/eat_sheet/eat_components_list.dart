import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/decimal_mark.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient.dart';
import 'package:yamt/core/widgets/ingredients/app_ingredient_rows.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/presentation/formatters/inventory_nutrition_format.dart';
import 'package:yamt/features/inventory/presentation/inventory_amount_unit_l10n.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_framed_box.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Text of an ingredient [amount] in [unit], such as "150 g".
String eatComponentAmount(
  AppLocalizations l10n,
  double amount,
  InventoryAmountUnit unit,
) {
  return l10n.inventoryEatSheetAmountWithUnit(
    localizeDecimalMark(formatInventoryNutritionValue(amount), l10n.localeName),
    unit.localizedName(l10n),
  );
}

/// Collapsible list of the ingredients of a meal, open at first.
class EatComponentsList extends StatefulWidget {
  /// Creates the list for [ingredients].
  const new({required this.ingredients, super.key});

  /// Header that opens and closes the list.
  static const toggleKey = Key('eat_sheet_components_toggle');

  /// The rows of the ingredients.
  final List<AppIngredient> ingredients;

  @override
  State<EatComponentsList> createState() => _EatComponentsListState();
}

class _EatComponentsListState extends State<EatComponentsList> {
  var _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final rowStyle = textTheme.bodySmall?.copyWith(color: colors.ink);

    return EatFramedBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppInkWell(
            key: EatComponentsList.toggleKey,
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.preparedMealIngredientsTitle,
                      style: textTheme.titleMedium?.copyWith(color: colors.ink),
                    ),
                  ),
                  Text(
                    l10n.preparedMealIngredientsCount(
                      widget.ingredients.length,
                    ),
                    style: rowStyle?.copyWith(color: colors.muted),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colors.ink,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) AppIngredientRows(ingredients: widget.ingredients),
        ],
      ),
    );
  }
}
