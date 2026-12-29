import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

/// A dark layer over a tile that a menu of another tile leaves behind. It
/// darkens the tile's card or, for a tile without one, the page under its
/// content. Taps go through to the tile.
class DiaryDashboardDim extends StatelessWidget {
  /// Creates the layer; it fills the box it is placed in.
  const new({this.buttonOnEdge = false, super.key});

  /// Whether a round button on the tile's lower edge reaches past it; the
  /// layer darkens that part too.
  final bool buttonOnEdge;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.scrim
        .withValues(alpha: AppDashboard.dimOpacity);
    final layer = DecoratedBox(
      key: DiaryTileEditKeys.dim,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppDashboard.tileRadius),
      ),
    );
    return IgnorePointer(
      child: !buttonOnEdge
          ? layer
          : Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                layer,
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -AppBudgetCard.detailsButtonOverhang,
                  height: AppBudgetCard.detailsButtonOverhang,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.bottomCenter,
                      maxHeight: AppBudgetCard.dayButton,
                      child: Container(
                        width: AppBudgetCard.dayButton,
                        height: AppBudgetCard.dayButton,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
