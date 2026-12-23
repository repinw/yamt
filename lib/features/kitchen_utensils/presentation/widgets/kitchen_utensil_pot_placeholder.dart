import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_pot_icon.dart';

/// The pot that stands where a utensil has no photo or its photo cannot show.
class KitchenUtensilPotPlaceholder extends StatelessWidget {
  /// Creates the placeholder; it fills the space of its parent.
  const new({super.key});

  /// Key of the pot icon.
  static const iconKey = ValueKey<String>('kitchen_utensil_pot_icon');

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            size: AppSizes.utensilPotIcon,
            color: colors.onSurfaceVariant,
          ),
          child: const KitchenUtensilPotIcon(key: iconKey),
        ),
      ),
    );
  }
}
