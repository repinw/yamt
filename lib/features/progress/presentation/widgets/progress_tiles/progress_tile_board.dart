import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/progress/domain/progress_period.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_macro_rows.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_photos_tile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tdee_tile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_training_tile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_week_tile.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_weight_tile.dart';

/// The tiles of the Fortschritt start page: "Gewicht" over the whole width,
/// the others in two columns while their rows fit.
class ProgressTileBoard extends StatelessWidget {
  /// Creates the board for [scope].
  const new({required this.scope, super.key});

  /// The chosen goal.
  final ProgressScope scope;

  /// Key of the tile that opens [path].
  static ValueKey<String> tileKey(String path) =>
      ValueKey<String>('progress-tile-$path');

  @override
  Widget build(BuildContext context) {
    VoidCallback open(String path) =>
        () => unawaited(
          context.push(AppRoutes.homeProgressDetailPath(path, scope.name)),
        );
    const weight = AppRoutes.homeProgressWeight;
    const tdee = AppRoutes.homeProgressTdee;
    const week = AppRoutes.homeProgressWeek;
    const photos = AppRoutes.homeProgressBeforeAfter;
    const training = AppRoutes.homeProgressTraining;
    final small = <Widget>[
      ProgressTdeeTile(key: tileKey(tdee), scope: scope, onTap: open(tdee)),
      // The week belongs to the running goal.
      if (scope == ProgressScope.goal)
        ProgressWeekTile(key: tileKey(week), onTap: open(week)),
      ProgressPhotosTile(
        key: tileKey(photos),
        scope: scope,
        onTap: open(photos),
      ),
      ProgressTrainingTile(
        key: tileKey(training),
        scope: scope,
        onTap: open(training),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final inner =
            (constraints.maxWidth - AppSpacing.md) / 2 - 2 * AppSpacing.md;
        final columns = inner >= ProgressMacroRows.minWidth(context) ? 2 : 1;
        // An odd number leaves the first tile the whole width.
        final wide = small.length.isOdd ? 1 : 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            ProgressWeightTile(
              key: tileKey(weight),
              scope: scope,
              onTap: open(weight),
            ),
            if (columns == 1)
              ...small
            else ...[
              ...small.take(wide),
              for (var i = wide; i < small.length; i += 2)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      for (final tile in small.skip(i).take(2))
                        Expanded(child: tile),
                    ],
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}
