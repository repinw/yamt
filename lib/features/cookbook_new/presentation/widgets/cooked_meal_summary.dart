import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_components_list.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_ingredients_box.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The name field of the "Gekocht" step, starting with the meal's [seed].
class CookedMealNameController extends TextEditingController {
  /// Creates the field with the meal's name [seed].
  new(this.seed) : super(text: seed);

  /// The meal's name when the step opened.
  final String seed;

  /// The typed name, or `null` while it is still [seed], so a rename made
  /// meanwhile on the detail page or another device stays.
  String? get changedName => text == seed ? null : text;
}

/// The top of the "Gekocht" step: the meal's name to edit, its ingredients with
/// amounts and values, and its open rows with "Füllen".
class CookedMealSummary extends ConsumerWidget {
  /// Creates the summary of [meal].
  const new({
    required this.meal,
    required this.nameController,
    required this.onFill,
    super.key,
  });

  /// Key of the name field.
  static const nameKey = ValueKey<String>('cooked-name');

  /// Key of the button that fills the open rows.
  static const fillKey = ValueKey<String>('cooked-fill');

  /// The meal in the pot.
  final PreparedMeal meal;

  /// Holds the meal's name as the cook edits it.
  final CookedMealNameController nameController;

  /// Opens the meal to fill its open rows.
  final VoidCallback onFill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final openRows = meal.pendingRecipeIngredients.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: nameKey,
          controller: nameController,
          textCapitalization: TextCapitalization.sentences,
          onTapUpOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          decoration: InputDecoration(hintText: meal.name),
        ),
        const SizedBox(height: AppSpacing.md),
        if (meal.components.isNotEmpty)
          EatComponentsList(
            ingredients: eatMealIngredients(
              l10n,
              ref.watch(itemIconsProvider),
              [
                for (final component in meal.components)
                  (component: component, amount: null),
              ],
            ),
          ),
        if (openRows > 0)
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.cookedOpenRows(openRows),
                  style: textTheme.bodyMedium?.copyWith(color: colors.low),
                ),
              ),
              TextButton(
                key: fillKey,
                onPressed: onFill,
                child: Text(l10n.cookedFillRows),
              ),
            ],
          ),
      ],
    );
  }
}
