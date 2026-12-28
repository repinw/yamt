import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/features/settings/presentation/widgets/settings_macro_goals_sheet/settings_macro_goals_preview_data.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Card showing live preview of calculated macro distribution: the three
/// amounts in their macro colours on a calm surface.
class SettingsMacroGoalsPreviewCard extends StatelessWidget {
  /// Creates a macro goals preview card.
  const new({required this.data, super.key});

  /// The computed preview.
  final SettingsMacroGoalsPreviewData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accents = MetricAccentColors.of(context);
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final percents = data.percents;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          // Wraps when large text does not fit on one line.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              children: [
                Text(
                  l10n.settingsMacroGoalsPreviewTitle,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  l10n.settingsMacroGoalsPreviewBasis(
                    number.format(data.goalKcal),
                    number.format(data.weightKg.round()),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              for (final (label, grams, percentage, color) in [
                (
                  l10n.caloriesFatLabel,
                  data.fatGrams,
                  percents.fat,
                  accents.fat,
                ),
                (
                  l10n.caloriesCarbsLabel,
                  data.carbsGrams,
                  percents.carbs,
                  accents.carbs,
                ),
                (
                  l10n.caloriesProteinLabel,
                  data.proteinGrams,
                  percents.protein,
                  accents.protein,
                ),
              ])
                Expanded(
                  child: SettingsMacroGoalsPreviewValue(
                    label: label,
                    gramsText: l10n.settingsMacroGoalsGrams(
                      number.format(grams),
                    ),
                    percentText: l10n.settingsMacroGoalsPercent(percentage),
                    color: color,
                  ),
                ),
            ],
          ),
          if (data.isBudgetExceeded)
            Text(
              l10n.settingsMacroGoalsWarningBudgetExceeded,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
        ],
      ),
    );
  }
}

/// One macronutrient in the preview: its amount in the macro colour, its
/// name and its share of the calorie target in muted text.
class SettingsMacroGoalsPreviewValue extends StatelessWidget {
  /// Creates a macro preview value.
  const new({
    required this.label,
    required this.gramsText,
    required this.percentText,
    required this.color,
    super.key,
  });

  /// Name of the macro.
  final String label;

  /// Target grams, such as "64 g".
  final String gramsText;

  /// Share of the calorie target, such as "30 %".
  final String percentText;

  /// Distinctive accent color.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Column(
      children: [
        Text(
          gramsText,
          style: context.graphitStrongNumberStyle.copyWith(
            color: color,
            fontSize: theme.textTheme.titleMedium?.fontSize,
          ),
        ),
        // A long name such as "Kohlenhydrate" shrinks at large text.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1, style: muted),
        ),
        Text(percentText, style: muted),
      ],
    );
  }
}
