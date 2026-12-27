import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Where a recipe photo comes from.
enum RecipePhotoSource {
  /// Taken with the camera.
  camera,

  /// Picked from the files.
  files,
}

/// Asks in a bottom sheet where a recipe photo comes from; without
/// [canUseCamera] it offers the files alone. `null` when the cook closes it.
Future<RecipePhotoSource?> showRecipePhotoSourceSheet(
  BuildContext context, {
  required bool canUseCamera,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet<RecipePhotoSource>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canUseCamera)
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: Text(l10n.preparedMealImageCameraAction),
              onTap: () => Navigator.of(context).pop(RecipePhotoSource.camera),
            ),
          ListTile(
            leading: const Icon(Icons.photo_library_rounded),
            title: Text(l10n.preparedMealAddImageAction),
            onTap: () => Navigator.of(context).pop(RecipePhotoSource.files),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    ),
  );
}
