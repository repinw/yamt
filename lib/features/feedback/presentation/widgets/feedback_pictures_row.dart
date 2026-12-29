import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The attached pictures as small previews: a tap opens one, its x takes it
/// away (K10).
class FeedbackPicturesRow extends StatelessWidget {
  /// Creates the row of [pictures].
  const new({
    required this.pictures,
    required this.onOpen,
    required this.onRemove,
    super.key,
  });

  /// Key of the preview at [index].
  static Key previewKey(int index) => Key('feedback_picture_$index');

  /// Key of the x at [index].
  static Key removeKey(int index) => Key('feedback_picture_remove_$index');

  /// The pictures as encoded files.
  final List<Uint8List> pictures;

  /// Opens the picture at an index; null while sending.
  final ValueChanged<int>? onOpen;

  /// Takes away the picture at an index; null while sending.
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.md);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final (index, picture) in pictures.indexed)
          SizedBox.fromSize(
            size: AppSizes.feedbackPicture,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  button: true,
                  label: l10n.feedbackPictureOpen(index + 1),
                  child: AppInkWell(
                    key: previewKey(index),
                    borderRadius: radius,
                    onTap: onOpen == null ? null : () => onOpen!(index),
                    child: DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: ClipRRect(
                        borderRadius: radius,
                        child: Image.memory(
                          picture,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          gaplessPlayback: true,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    key: removeKey(index),
                    tooltip: l10n.feedbackPictureRemove(index + 1),
                    onPressed: onRemove == null ? null : () => onRemove!(index),
                    constraints: const BoxConstraints.tightFor(
                      width: AppSizes.minTapTarget,
                      height: AppSizes.minTapTarget,
                    ),
                    // The circle sits in the corner of the larger target.
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    alignment: Alignment.topRight,
                    icon: DecoratedBox(
                      decoration: BoxDecoration(
                        // Stands out from dark and from light pictures.
                        color: onRemove == null
                            ? colors.surfaceContainerHighest
                            : colors.inverseSurface,
                        border: Border.all(
                          color: colors.surface,
                          strokeAlign: BorderSide.strokeAlignOutside,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: AppSizes.feedbackPictureRemove,
                        color: onRemove == null
                            ? colors.outline
                            : colors.onInverseSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
