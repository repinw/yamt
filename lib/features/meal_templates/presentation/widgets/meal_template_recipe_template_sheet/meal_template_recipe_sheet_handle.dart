import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';

/// A subtle handle bar at the top of the modal bottom sheet.
class MealTemplateRecipeSheetHandle extends StatelessWidget {
  /// Creates the handle in the sheet's [colors].
  const new({required this.colors, super.key});

  /// The sheet's color scheme.
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: AppSizes.sheetHandleWidth,
        height: AppSizes.sheetHandleHeight,
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.outlineVariant,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}
