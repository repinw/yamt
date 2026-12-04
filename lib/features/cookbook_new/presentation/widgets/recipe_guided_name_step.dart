import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'recipe_editor_header.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Page 1 of the guided new recipe: the name, the portions, and an offer to
/// add a photo now.
class RecipeGuidedNameStep extends StatelessWidget {
  /// Creates the page.
  const new({
    required this.nameController,
    required this.onNameChanged,
    required this.portions,
    required this.onPortionsChanged,
    required this.photo,
    required this.onPhoto,
    super.key,
  });

  /// Key of "Foto dazu".
  static const photoKey = ValueKey<String>('recipe-guided-photo');

  /// Holds the typed name.
  final TextEditingController nameController;

  /// Called when the cook edits the name.
  final ValueChanged<String> onNameChanged;

  /// The portion count.
  final int portions;

  /// Called with the new portion count.
  final ValueChanged<int> onPortionsChanged;

  /// The photo picked so far.
  final Uint8List? photo;

  /// Asks for a photo.
  final VoidCallback onPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        RecipeEditorHeader(
          nameController: nameController,
          onNameChanged: onNameChanged,
          portions: portions,
          onPortionsChanged: onPortionsChanged,
          autofocus: true,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: photoKey,
            onPressed: onPhoto,
            icon: Icon(
              photo == null ? Icons.photo_camera_rounded : Icons.check_rounded,
            ),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xs,
              children: [
                Text(l10n.cookbookGuidedPhotoAction),
                Text(
                  l10n.cookbookGuidedPhotoLaterNote,
                  style: textTheme.bodyMedium?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
