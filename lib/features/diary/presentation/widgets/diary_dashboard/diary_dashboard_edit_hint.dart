import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The line above the tiles in edit mode that says what a tap and a hold
/// do, until the user tapped another tile once. It stands in the room above
/// the dashboard, so the tiles do not move when edit mode starts.
class DiaryDashboardEditHint extends StatelessWidget {
  /// Creates the hint.
  const new({super.key});

  @override
  Widget build(BuildContext context) => FractionalTranslation(
    translation: const Offset(0, -1),
    child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(
        AppLocalizations.of(context)!.diaryDashboardEditHint,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: FoodLabelColors.of(context).muted),
      ),
    ),
  );
}
