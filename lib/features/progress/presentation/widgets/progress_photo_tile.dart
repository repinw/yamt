import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/progress_photo_frame.dart';
import 'package:yamt/features/health/domain/progress_photo.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// A photo with its name, day, and weight below; an outlined frame with a
/// hint without a photo.
class ProgressPhotoTile extends StatelessWidget {
  /// Creates the tile.
  const new({
    required this.name,
    required this.photo,
    required this.weightKg,
    required this.today,
    super.key,
  });

  /// "Vorher" or "Nachher".
  final String name;

  /// The photo, if any.
  final ProgressPhoto? photo;

  /// The weight shown with the photo.
  final double? weightKg;

  /// The current day; a photo of another year names its year.
  final DateTime today;

  /// Key of the hint in the frame of a tile without a photo.
  static const emptyHintKey = ValueKey<String>('progress-photo-empty-hint');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final photo = this.photo;
    final weightKg = this.weightKg;
    final theme = Theme.of(context);
    final numbers = ProgressNumbers(context);
    final style = theme.textTheme.titleSmall;
    final radius = BorderRadius.circular(AppRadius.sm);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (photo == null)
          AspectRatio(
            aspectRatio: AppSizes.progressPhotoAspectRatio,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Text(
                    l10n.progressPhotoEmptyHint,
                    key: emptyHintKey,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: FoodLabelColors.of(context).muted,
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          ClipRRect(
            borderRadius: radius,
            child: ProgressPhotoFrame(photoId: photo.id),
          ),
        const SizedBox(height: AppSpacing.xs),
        ProgressTileText(name),
        if (photo == null)
          // Keeps the buttons below in place when the pose changes.
          Text('', style: style)
        else
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.xs,
            children: [
              Text(numbers.dayFrom(photo.day, today: today), style: style),
              if (weightKg != null)
                Text(
                  l10n.progressWayTarget(numbers.kg(weightKg)),
                  style: style,
                ),
            ],
          ),
      ],
    );
  }
}
