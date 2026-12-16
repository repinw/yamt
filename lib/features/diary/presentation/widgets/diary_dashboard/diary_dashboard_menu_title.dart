import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';

/// The title row of the tile menu: the tile's name in the middle and an "x"
/// at the end that closes the menu.
class DiaryDashboardMenuTitle extends StatelessWidget {
  /// Creates the row with [title]; the "x" calls [onClose].
  const new({required this.title, required this.onClose, super.key});

  /// The tile's name.
  final String title;

  /// The "x" was tapped.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final ink = FoodLabelColors.of(context).ink;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDashboard.menuTitleMinHeight,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Room on both sides, so the name stays in the middle.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDashboard.menuTitleMinHeight,
              vertical: AppSpacing.tight,
            ),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: ink),
            ),
          ),
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            child: Semantics(
              key: DiaryTileEditKeys.menuClose,
              button: true,
              label: MaterialLocalizations.of(context).closeButtonTooltip,
              child: IconButton(
                onPressed: onClose,
                icon: Icon(
                  Icons.close_rounded,
                  size: AppDashboard.menuIcon,
                  color: ink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
