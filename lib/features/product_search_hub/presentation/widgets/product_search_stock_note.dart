import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The quiet line that says the Vorrat could not be loaded (S58).
class ProductSearchStockNote extends StatelessWidget {
  /// Creates the line.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Text(
        AppLocalizations.of(context)!.productSearchStockLoadFailed,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: FoodLabelColors.of(context).muted),
      ),
    );
  }
}
