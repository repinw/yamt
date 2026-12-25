import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cookbook_meal_picture.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The square "Foto" button of the recipe editor: a camera until a photo is
/// there, then that photo, the picked one or the saved recipe's.
class RecipePhotoButton extends StatelessWidget {
  /// Creates the button.
  const new({
    required this.photo,
    required this.onPressed,
    this.original,
    super.key,
  });

  /// Key of the button.
  static const photoKey = ValueKey<String>('recipe-editor-photo');

  /// The photo picked in the editor.
  final Uint8List? photo;

  /// The saved recipe, whose photo shows until another is picked; `null` for
  /// a new one.
  final PreparedMeal? original;

  /// Asks for a photo.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final photo = this.photo;
    final recipe = original;
    final camera = Icon(Icons.photo_camera_rounded, color: colors.ink);
    final picture = switch (photo) {
      // Bytes that are no picture leave the camera.
      final Uint8List bytes => Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => camera,
      ),
      null
          when recipe != null &&
              (recipe.imageAssetId != null || recipe.imageUrl != null) =>
        CookbookMealPicture(meal: recipe, size: AppGraphit.toolButton),
      _ => camera,
    };
    return Tooltip(
      message: l10n.recipeEditorPhoto,
      child: Material(
        color: colors.card,
        clipBehavior: Clip.antiAlias,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AppInkWell(
          key: photoKey,
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppGraphit.toolButton,
            child: Center(child: picture),
          ),
        ),
      ),
    );
  }
}
