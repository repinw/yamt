import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The plan button of the eat page: one accent pill as high as the day and
/// meal pill, in 48 pixel tap targets. With [onPlanDays] it has two parts
/// split by a thin line: "Planen" and an arrow that plans several days.
class EatPagePlanButton extends StatelessWidget {
  /// Creates the plan button.
  const new({required this.onPlan, this.onPlanDays, super.key});

  /// Key of the "Planen" part.
  static const planKey = Key('eat_page_plan_button');

  /// Key of the arrow part.
  static const planDaysKey = Key('eat_page_plan_days_button');

  /// Called by the "Planen" part; the part is disabled when null.
  final VoidCallback? onPlan;

  /// Called by the arrow part. Without it, the button has no arrow.
  final VoidCallback? onPlanDays;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final l10n = AppLocalizations.of(context)!;
    final planDays = onPlanDays;
    const round = Radius.circular(AppRadius.pill);
    const left = RoundedRectangleBorder(
      borderRadius: BorderRadius.horizontal(left: round),
    );
    const right = RoundedRectangleBorder(
      borderRadius: BorderRadius.horizontal(right: round),
    );

    // Both parts and the line share the height of the taller part, also at
    // large text.
    return IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            key: planKey,
            onPressed: onPlan,
            style: FilledButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: colors.onAccent,
              minimumSize: const Size(0, AppFoodLabel.chip),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: planDays == null ? null : left,
            ),
            icon: const Icon(Icons.event_rounded),
            label: Text(l10n.eatPagePlanIconTooltip),
          ),
          if (planDays != null) ...[
            SizedBox(
              width: AppFoodLabel.chipOutline,
              // The line sits on the accent, so the two parts read as one pill.
              child: ColoredBox(
                color: Color.alphaBlend(
                  colors.onAccent.withValues(alpha: AppOpacities.buttonTag),
                  colors.accent,
                ),
              ),
            ),
            IconButton.filled(
              key: planDaysKey,
              tooltip: l10n.eatPlanDaysTooltip,
              onPressed: planDays,
              style: IconButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: colors.onAccent,
                // As wide as its tap target, so no gap opens next to the line;
                // no padding adds to its height, which the row sets.
                padding: EdgeInsets.zero,
                minimumSize: const Size(
                  kMinInteractiveDimension,
                  AppFoodLabel.chip,
                ),
                maximumSize: const Size(
                  kMinInteractiveDimension,
                  double.infinity,
                ),
                tapTargetSize: MaterialTapTargetSize.padded,
                shape: right,
              ),
              icon: const Icon(Icons.expand_more_rounded),
            ),
          ],
        ],
      ),
    );
  }
}
