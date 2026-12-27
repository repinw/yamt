import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/meal_type_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The four meals as chips that wrap, one of them picked.
class AppMealChips extends StatelessWidget {
  /// Creates the chips with [selected] picked.
  const new({
    required this.selected,
    required this.onSelected,
    required this.chipKey,
    super.key,
  });

  /// The picked meal.
  final MealType selected;

  /// Picks a meal.
  final ValueChanged<MealType> onSelected;

  /// Key of the chip of a meal.
  final Key Function(MealType type) chipKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.xs,
      // Without it, chips higher than their tap area touch at large text.
      runSpacing: AppSpacing.xs,
      children: [
        for (final type in MealType.sectionOrder)
          ChoiceChip(
            key: chipKey(type),
            label: Text(type.localizedName(l10n)),
            selected: type == selected,
            onSelected: (_) => onSelected(type),
          ),
      ],
    );
  }
}
