import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/widgets/app_dashboard_sheet.dart';
import 'package:yamt/features/calories/presentation/widgets/calories_page_keys.dart';
import 'package:yamt/features/calories/presentation/widgets/week_balance_mode_choice.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Opens the menu of the week balance: the choice of the mode and where to
/// change it later. A pick closes the menu. The settings pass
/// [showChangeLater] false, because the user is already there.
Future<void> showWeekBalanceMenu(
  BuildContext context, {
  bool showChangeLater = true,
}) => showAppDashboardSheet(
  context,
  (_) => WeekBalanceMenu(showChangeLater: showChangeLater),
);

/// Content of the week balance menu.
class WeekBalanceMenu extends StatelessWidget {
  /// Creates the menu.
  const new({this.showChangeLater = true, this.showHeading = true, super.key});

  /// Whether the line that names the settings shows.
  final bool showChangeLater;

  /// Whether the heading shows; a tile menu brings its own.
  final bool showHeading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      key: WeekBalanceModeKeys.menu,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (showHeading)
          AppDashboardSheetHeading(
            icon: Icons.calendar_month_rounded,
            label: l10n.weekBalanceTitle,
          ),
        WeekBalanceModeChoice(
          onPicked: () {
            // A second pick while the sheet leaves must not pop the page
            // below it.
            if (context.mounted && ModalRoute.of(context)!.isCurrent) {
              Navigator.of(context).pop();
            }
          },
        ),
        if (showChangeLater)
          Text(
            l10n.weekBalanceChangeLater,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: FoodLabelColors.of(context).muted),
          ),
      ],
    );
  }
}
