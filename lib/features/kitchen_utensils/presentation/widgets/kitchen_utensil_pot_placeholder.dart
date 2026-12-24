import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_utensil_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_pot_icon.dart';

/// The pot that stands where a utensil has no photo or its photo does not
/// show (yet).
class KitchenUtensilPotPlaceholder extends StatelessWidget {
  /// Creates the placeholder; it fills the space of its parent.
  const new({super.key});

  /// Key of the pot icon.
  static const iconKey = ValueKey<String>('kitchen_utensil_pot_icon');

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: FoodLabelColors.of(context).tile,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            size: AppUtensil.potIcon,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          child: const KitchenUtensilPotIcon(key: iconKey),
        ),
      ),
    );
  }
}
