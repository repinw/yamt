import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/progress_photo_frame.dart';
import 'package:yamt/features/progress/application/progress_photo_overview_provider.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/domain/progress_photo_overview.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_section_state.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Tile "Fotos": the first and the newest photo of a pose and the change
/// between them.
class ProgressPhotosTile extends ConsumerWidget {
  /// Creates the tile for [scope].
  const new({required this.scope, required this.onTap, super.key});

  /// The chosen goal.
  final ProgressScope scope;

  /// Opens the page "Fotos".
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProgressTile(
      title: AppLocalizations.of(context)!.progressTilePhotos,
      onTap: onTap,
      child: ref
          .watch(progressPhotoOverviewProvider(scope))
          .when(
            skipLoadingOnReload: true,
            data: (overview) => _content(context, overview),
            loading: () => const ProgressSectionLoading(),
            error: (_, _) => const ProgressSectionError(),
          ),
    );
  }

  Widget _content(BuildContext context, ProgressPhotoOverview overview) {
    final l10n = AppLocalizations.of(context)!;
    if (overview.photos.isEmpty) {
      return ProgressSectionNote(text: l10n.progressPhotosNone);
    }
    final pair = overview.tilePair;
    final photos = pair == null
        ? [?overview.newestPhoto]
        : [?pair.before, ?pair.after];
    final change = pair?.changeKg;
    final weeks = pair?.weeks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.tight,
      children: [
        const SizedBox.shrink(),
        Row(
          spacing: AppSpacing.xs,
          children: [
            for (final photo in photos)
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: SizedBox(
                    height: AppProgress.tilePhotoHeight,
                    child: OverflowBox(
                      maxHeight: double.infinity,
                      child: ProgressPhotoFrame(photoId: photo.id),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (change != null && weeks != null)
          ProgressTileText(
            l10n.progressPhotoChange(
              ProgressNumbers(context).signedKg(change),
              weeks,
            ),
            color: FoodLabelColors.of(context).ink,
          ),
      ],
    );
  }
}
