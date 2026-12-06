import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/widgets/app_card.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Card showing live preview of calculated macro distribution: the three
/// amounts in their macro colours on a calm surface.
class SettingsMacroGoalsPreviewCard extends StatelessWidget {
  /// Creates a macro goals preview card.
  const new({
    required this.goalKcal,
    required this.weightKg,
    required this.proteinGrams,
    required this.fatGrams,
    required this.carbsGrams,
    required this.proteinPct,
    required this.fatPct,
    required this.carbsPct,
    required this.isBudgetExceeded,
    super.key,
  });

  /// User's daily calorie goal.
  final double goalKcal;

  /// User's body weight in kg.
  final double weightKg;

  /// Target protein in grams.
  final int proteinGrams;

  /// Target fat in grams.
  final int fatGrams;

  /// Target carbohydrates in grams.
  final int carbsGrams;

  /// Protein percentage of total calories.
  final int proteinPct;

  /// Fat percentage of total calories.
  final int fatPct;

  /// Carbs percentage of total calories.
  final int carbsPct;

  /// Whether protein + fat already exceed the calorie goal.
  final bool isBudgetExceeded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accents = MetricAccentColors.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.settingsMacroGoalsPreviewTitle,
                style: theme.textTheme.titleSmall,
              ),
              Text(
                '${goalKcal.round()} kcal · '
                '${weightKg.toStringAsFixed(0)} kg',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: SettingsMacroGoalsPreviewValue(
                  label: l10n.caloriesProteinLabel,
                  grams: proteinGrams,
                  percentage: proteinPct,
                  color: accents.protein,
                ),
              ),
              Expanded(
                child: SettingsMacroGoalsPreviewValue(
                  label: l10n.caloriesCarbsLabel,
                  grams: carbsGrams,
                  percentage: carbsPct,
                  color: accents.carbs,
                ),
              ),
              Expanded(
                child: SettingsMacroGoalsPreviewValue(
                  label: l10n.caloriesFatLabel,
                  grams: fatGrams,
                  percentage: fatPct,
                  color: accents.fat,
                ),
              ),
            ],
          ),
          if (isBudgetExceeded)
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
    required this.grams,
    required this.percentage,
    required this.color,
    super.key,
  });

  /// Name of the macro.
  final String label;

  /// Target grams.
  final int grams;

  /// Percentage of total calorie target.
  final int percentage;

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
          '${grams}g',
          style: context.graphitStrongNumberStyle.copyWith(
            color: color,
            fontSize: theme.textTheme.titleMedium?.fontSize,
          ),
        ),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
        Text('$percentage%', style: muted),
      ],
    );
  }
}
