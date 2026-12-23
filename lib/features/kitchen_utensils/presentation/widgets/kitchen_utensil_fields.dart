import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Name and empty weight of a utensil, side by side unless the text is large.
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
    final stacked =
        MediaQuery.textScalerOf(context).scale(1) >
        AppSizes.utensilFieldsSideBySideMaxTextScale;
    final name = TextFormField(
      controller: nameController,
      textInputAction: TextInputAction.next,
      onChanged: (_) => onNameChanged(),
      decoration: InputDecoration(labelText: l10n.kitchenUtensilNameLabel),
    );
    final weight = TextFormField(
      controller: weightController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: l10n.kitchenUtensilWeightLabel,
        errorMaxLines: 4,
      ),
      validator: (value) {
        final grams = int.tryParse(value?.trim() ?? '');
        return grams == null || grams <= 0
            ? l10n.kitchenUtensilInvalidWeight
            : null;
      },
    );
    if (stacked) {
      return Column(spacing: AppSpacing.md, children: [name, weight]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        Expanded(flex: 3, child: name),
        Expanded(flex: 2, child: weight),
      ],
    );
  }
}
