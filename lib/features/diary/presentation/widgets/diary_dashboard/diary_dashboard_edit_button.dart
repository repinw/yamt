import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What the dashboard shows when every tile is hidden and nothing is left
/// to long press: a big symbol in the middle with "Kachel hinzufügen".
class DiaryDashboardEditButton extends StatelessWidget {
  /// Creates the button.
  const new({required this.onPressed, super.key});

  /// Enters edit mode and opens the list of hidden tiles.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.diaryDashboardAddTile;
    final colors = FoodLabelColors.of(context);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        key: DiaryTileEditKeys.emptyAdd,
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppDashboard.emptyPadding,
          ),
          child: Column(
            spacing: AppSpacing.md,
            children: [
              Icon(
                Icons.dashboard_customize_rounded,
                size: AppDashboard.emptyIcon,
                color: colors.ink,
              ),
              ExcludeSemantics(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: colors.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
