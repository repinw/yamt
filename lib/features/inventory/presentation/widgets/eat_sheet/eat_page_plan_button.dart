import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The plan button of the eat page: one accent pill as high as the day and
/// meal pill, whose parts keep 48 pixel tap targets around the pill. With
/// [onPlanDays] it has two parts split by a thin line: "Planen" and an arrow
/// that plans several days.
class EatPagePlanButton extends StatelessWidget {
  /// Creates the plan button.
  const new({
    required this.onPlan,
    this.onPlanDays,
    this.enabled = true,
    this.showsIcon = true,
    super.key,
  });

  /// Key of the "Planen" part.
  static const planKey = Key('eat_page_plan_button');

  /// Key of the arrow part.
  static const planDaysKey = Key('eat_page_plan_days_button');

  /// Key of the line between the two parts.
  static const dividerKey = Key('eat_page_plan_divider');

  /// Called by the "Planen" part; the part is disabled when null.
  final VoidCallback? onPlan;

  /// Called by the arrow part. Without it, the button has no arrow.
  final VoidCallback? onPlanDays;

  /// Whether the parts can be tapped; else both show disabled.
  final bool enabled;

  /// Whether a calendar stands before "Planen"; off where space is short.
  final bool showsIcon;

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

    // Solid also when disabled, so the picture behind it never shows through.
    final disabled = Color.alphaBlend(
      Theme.of(context).colorScheme.onSurface
          .withValues(alpha: AppOpacities.disabledContainer),
      colors.tile,
    );

    final locked = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: AppOpacities.disabledContent);
    final canPlan = enabled && onPlan != null;

    final label = l10n.eatPagePlanIconTooltip;
    // The pill is as high as the day pill and grows with the text, so the
    // arrow, which has no text, is set to the height of the label. The tap
    // targets reach 48 around the pill, so no part is stretched to them.
    final pillHeight = math.max(
      AppFoodLabel.chip,
      measureTextHeight(
            context,
            label,
            Theme.of(context).textTheme.labelLarge,
          ) +
          2 * AppSpacing.tight,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FilledButton.icon(
          key: planKey,
          onPressed: enabled ? onPlan : null,
          style: FilledButton.styleFrom(
            backgroundColor: colors.accent,
            foregroundColor: colors.onAccent,
            disabledBackgroundColor: disabled,
            minimumSize: Size(0, pillHeight),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            tapTargetSize: MaterialTapTargetSize.padded,
            shape: planDays == null ? const StadiumBorder() : left,
          ),
          icon: showsIcon ? const Icon(Icons.event_rounded) : null,
          label: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: canPlan ? colors.onAccent : locked),
          ),
        ),
        if (planDays != null) ...[
          SizedBox(
            width: AppFoodLabel.chipOutline,
            height: pillHeight,
            // The line sits on the accent, so the two parts read as one pill.
            child: ColoredBox(
              key: dividerKey,
              color: enabled
                  ? Color.alphaBlend(
                      colors.onAccent.withValues(alpha: AppOpacities.buttonTag),
                      colors.accent,
                    )
                  : locked,
            ),
          ),
          IconButton.filled(
            key: planDaysKey,
            tooltip: l10n.eatPlanDaysTooltip,
            onPressed: enabled ? planDays : null,
            style: IconButton.styleFrom(
              backgroundColor: colors.accent,
              foregroundColor: colors.onAccent,
              disabledBackgroundColor: disabled,
              // As wide as its tap target, so no gap opens next to the line.
              padding: EdgeInsets.zero,
              minimumSize: Size(kMinInteractiveDimension, pillHeight),
              maximumSize: const Size(
                kMinInteractiveDimension,
                double.infinity,
              ),
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: right,
            ),
            icon: Icon(
              Icons.expand_more_rounded,
              color: enabled ? colors.onAccent : locked,
            ),
          ),
        ],
      ],
    );
  }
}
