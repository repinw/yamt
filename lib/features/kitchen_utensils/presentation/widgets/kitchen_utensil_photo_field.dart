import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/core/widgets/app_sheet.dart';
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

/// The large photo area of the utensil sheet with the button below it.
///
/// Without a photo the area opens the camera and the button the gallery. A
/// photo and its button both open a choice that also removes it.
class KitchenUtensilPhotoField extends StatelessWidget {
  /// Creates the field.
  const new({
    required this.hasPhoto,
    required this.imageBytes,
    required this.imageUrl,
    required this.supportsCamera,
    required this.onAction,
    super.key,
  });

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
    final openChoice = onAction == null
        ? null
        : () => _chooseAction(context, onAction);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: hasPhoto
              ? Semantics(
                  button: true,
                  label: l10n.kitchenUtensilChangeImageAction,
                  child: AppInkWell(
                    onTap: openChoice,
                    child: SizedBox(
                      height: AppSizes.utensilPhotoAreaHeight,
                      child: _Photo(bytes: imageBytes, url: imageUrl),
                    ),
                  ),
                )
              : _EmptyArea(
                  icon: supportsCamera
                      ? Icons.photo_camera_rounded
                      : Icons.photo_library_rounded,
                  label: supportsCamera
                      ? l10n.kitchenUtensilImageCameraAction
                      : l10n.kitchenUtensilImageGalleryAction,
                  onTap: onAction == null
                      ? null
                      : () => onAction(
                          supportsCamera
                              ? KitchenUtensilPhotoAction.camera
                              : KitchenUtensilPhotoAction.gallery,
                        ),
                ),
        ),
        if (hasPhoto)
          Center(
            child: KitchenUtensilGreyButton(
              icon: Icons.photo_camera_rounded,
              label: l10n.kitchenUtensilChangeImageAction,
              onPressed: openChoice,
            ),
          )
        else if (supportsCamera)
          Center(
            child: KitchenUtensilGreyButton(
              icon: Icons.photo_library_rounded,
              label: l10n.kitchenUtensilImageGalleryAction,
              onPressed: onAction == null
                  ? null
                  : () => onAction(KitchenUtensilPhotoAction.gallery),
            ),
          ),
      ],
    );
  }

  Future<void> _chooseAction(
    BuildContext context,
    ValueChanged<KitchenUtensilPhotoAction> onAction,
  ) async {
    final action = await showAppSheet<KitchenUtensilPhotoAction>(
      context,
      builder: (_) => _PhotoChoiceSheet(supportsCamera: supportsCamera),
    );
    if (context.mounted && action != null) onAction(action);
  }
}

class _Photo extends StatelessWidget {
  const new({required this.bytes, required this.url});

  final Uint8List? bytes;
  final String? url;

  @override
  Widget build(BuildContext context) {
    const placeholder = KitchenUtensilPotPlaceholder();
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
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

class _EmptyArea extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      child: AppInkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.utensilPhotoAreaHeight,
          ),
          child: Padding(
            padding: AppInsets.card,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                Icon(icon, size: AppSizes.utensilPotIcon),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhotoChoiceSheet extends StatelessWidget {
  const new({required this.supportsCamera});

  final bool supportsCamera;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppSheet(
      title: l10n.kitchenUtensilChangeImageAction,
      child: Column(
        children: [
          if (supportsCamera)
            _choice(
              context,
              KitchenUtensilPhotoAction.camera,
              Icons.photo_camera_rounded,
              l10n.kitchenUtensilImageCameraAction,
            ),
          _choice(
            context,
            KitchenUtensilPhotoAction.gallery,
            Icons.photo_library_rounded,
            l10n.kitchenUtensilImageGalleryAction,
          ),
          _choice(
            context,
            KitchenUtensilPhotoAction.remove,
            Icons.delete_outline_rounded,
            l10n.kitchenUtensilRemoveImageAction,
          ),
        ],
      ),
    );
  }

  Widget _choice(
    BuildContext context,
    KitchenUtensilPhotoAction action,
    IconData icon,
    String label,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      onTap: () => Navigator.of(context).pop(action),
    );
  }
}
