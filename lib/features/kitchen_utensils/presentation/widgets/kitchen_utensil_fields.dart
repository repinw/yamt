import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Name and empty weight of a utensil, one above the other.
class KitchenUtensilFields extends StatelessWidget {
  /// Creates the fields.
  const new({
    required this.nameController,
    required this.weightController,
    required this.onNameChanged,
    super.key,
  });

  /// The name.
  final TextEditingController nameController;

  /// The empty weight in grams; the form refuses anything but more than 0.
  final TextEditingController weightController;

  /// Called when the cook changes the name.
  final VoidCallback onNameChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        TextFormField(
          controller: nameController,
          textInputAction: TextInputAction.next,
          onChanged: (_) => onNameChanged(),
          decoration: _decoration(context, l10n.kitchenUtensilNameLabel),
        ),
        TextFormField(
          controller: weightController,
          keyboardType: TextInputType.number,
          decoration: _decoration(
            context,
            l10n.kitchenUtensilWeightLabel,
          ).copyWith(suffixText: l10n.inventoryUnitGram, errorMaxLines: 4),
          validator: (value) {
            final grams = int.tryParse(value?.trim() ?? '');
            return grams == null || grams <= 0
                ? l10n.kitchenUtensilInvalidWeight
                : null;
          },
        ),
      ],
    );
  }

  /// The filled field of the app, with its label inside at the top.
  InputDecoration _decoration(BuildContext context, String label) {
    final border = UnderlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide.none,
    );
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      // Grey also while focused; the accent is too light to read on white.
      floatingLabelStyle: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      filled: true,
      fillColor: FoodLabelColors.of(context).tile,
      // With this, two fields are as high as the photo beside them.
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + AppSpacing.xxs,
      ),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(
          color: theme.colorScheme.primary,
          width: AppSizes.selectedBorder,
        ),
      ),
    );
  }
}
