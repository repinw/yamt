import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

/// A dark layer over a tile that a menu of another tile leaves behind. It
/// darkens the tile's card or, for a tile without one, the page under its
/// content. Taps go through to the tile.
class DiaryDashboardDim extends StatelessWidget {
  /// Creates the layer; it fills the box it is placed in.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        key: DiaryTileEditKeys.dim,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.scrim
              .withValues(alpha: AppDashboard.dimOpacity),
          borderRadius: BorderRadius.circular(AppDashboard.tileRadius),
        ),
      ),
    );
  }
}
