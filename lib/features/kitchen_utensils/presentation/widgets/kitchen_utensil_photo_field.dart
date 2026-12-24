import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/constants/app_utensil_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_grey_button.dart';
import 'package:yamt/features/kitchen_utensils/presentation/widgets/'
    'kitchen_utensil_pot_placeholder.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the cook does with the photo of a utensil.
enum KitchenUtensilPhotoAction {
  /// Takes one with the camera.
  camera,

  /// Picks one from the gallery.
  gallery,

  /// Removes the chosen one.
  remove,
}

/// The square photo of the utensil sheet beside its [fields], and under both
/// the buttons for the camera and the gallery.
///
/// Without a photo the square opens the camera too; with one it has an x that
/// removes it. At large text all of them stand below each other.
class KitchenUtensilPhotoField extends StatelessWidget {
  /// Creates the field.
  const new({
    required this.fields,
    required this.hasPhoto,
    required this.imageBytes,
    required this.imageUrl,
    required this.supportsCamera,
    required this.onAction,
    super.key,
  });

  /// Key of the square with the photo or the pot.
  static const squareKey = ValueKey<String>('kitchen_utensil_photo_square');

  /// The fields that stand beside the square.
  final Widget fields;

  /// Whether the utensil has a photo, loaded or not.
  final bool hasPhoto;

  /// The newly picked photo.
  final Uint8List? imageBytes;

  /// The URL of the stored photo.
  final String? imageUrl;

  /// Whether the device has a camera.
  final bool supportsCamera;

  /// Called with what the cook chose; null while a photo is being picked.
  final ValueChanged<KitchenUtensilPhotoAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onAction = this.onAction;
    VoidCallback? on(KitchenUtensilPhotoAction action) =>
        onAction == null ? null : () => onAction(action);

    final sideBySide =
        MediaQuery.textScalerOf(context).scale(1) <=
        AppUtensil.sheetSideBySideMaxTextScale;
    final square = _Square(
      hasPhoto: hasPhoto,
      imageBytes: imageBytes,
      imageUrl: imageUrl,
      emptyLabel: supportsCamera
          ? l10n.kitchenUtensilImageCameraAction
          : l10n.kitchenUtensilImageGalleryAction,
      onEmptyTap: on(
        supportsCamera
            ? KitchenUtensilPhotoAction.camera
            : KitchenUtensilPhotoAction.gallery,
      ),
      onRemove: on(KitchenUtensilPhotoAction.remove),
    );
    final buttons = [
      if (supportsCamera)
        KitchenUtensilGreyButton(
          icon: Icons.photo_camera_rounded,
          label: l10n.kitchenUtensilImageCameraAction,
          onPressed: on(KitchenUtensilPhotoAction.camera),
        ),
      KitchenUtensilGreyButton(
        icon: Icons.photo_library_rounded,
        label: l10n.kitchenUtensilImageGalleryAction,
        onPressed: on(KitchenUtensilPhotoAction.gallery),
      ),
    ];

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (sideBySide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              square,
              Expanded(child: fields),
            ],
          )
        else ...[
          Center(child: square),
          fields,
        ],
        if (sideBySide)
          // As high as each other, also when one label takes two lines.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [for (final button in buttons) Expanded(child: button)],
            ),
          )
        else
          ...buttons,
      ],
    );
    // Keeps the square clear of the title, also of one that takes two lines.
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: column,
    );
  }
}

class _Square extends StatelessWidget {
  const new({
    required this.hasPhoto,
    required this.imageBytes,
    required this.imageUrl,
    required this.emptyLabel,
    required this.onEmptyTap,
    required this.onRemove,
  });

  final bool hasPhoto;
  final Uint8List? imageBytes;
  final String? imageUrl;
  final String emptyLabel;
  final VoidCallback? onEmptyTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.lg);

    return SizedBox.square(
      key: KitchenUtensilPhotoField.squareKey,
      dimension: AppUtensil.photoSquare,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: radius,
            child: _Photo(bytes: imageBytes, url: imageUrl),
          ),
          if (!hasPhoto)
            Semantics(
              button: true,
              label: emptyLabel,
              child: Material(
                type: MaterialType.transparency,
                child: AppInkWell(
                  onTap: onEmptyTap,
                  borderRadius: radius,
                  child: const SizedBox.expand(),
                ),
              ),
            )
          else
            Align(
              alignment: Alignment.topRight,
              child: _RemoveButton(onPressed: onRemove),
            ),
        ],
      ),
    );
  }
}

/// The small x on the photo, dark in both themes so that it shows on any
/// photo.
class _RemoveButton extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.kitchenUtensilRemoveImageAction;
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: FoodLabelColors.dark.paper,
        foregroundColor: FoodLabelColors.dark.ink,
        minimumSize: const Size.square(AppSpacing.xxxxl),
        padding: EdgeInsets.zero,
        shape: const CircleBorder(),
      ),
      icon: Icon(
        Icons.close_rounded,
        size: AppSizes.iconSmall,
        semanticLabel: label,
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const new({required this.bytes, required this.url});

  final Uint8List? bytes;
  final String? url;

  @override
  Widget build(BuildContext context) {
    // The frame of the fields, so that the white square is seen.
    final placeholder = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: FoodLabelColors.of(context).rule),
      ),
      child: const KitchenUtensilPotPlaceholder(),
    );
    final bytes = this.bytes;
    final url = this.url;
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    if (url == null) return placeholder;
    return AppCachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholderBuilder: (_) => placeholder,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
