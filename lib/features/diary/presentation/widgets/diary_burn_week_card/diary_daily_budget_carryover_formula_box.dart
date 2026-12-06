import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_budget_details_data.dart';
import 'package:yamt/features/diary/presentation/models/diary_burn_week_balance/diary_balance_formatters.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Formula box explaining how carryover is distributed across remaining days
/// and its impact on macronutrients.
class DiaryDailyBudgetCarryoverFormulaBox extends StatelessWidget {
  /// Creates the carryover distribution formula box.
  const new({
    required this.data,
    required this.numberFormat,
    required this.unit,
    super.key,
  });

  /// Budget details data.
  final DiaryDailyBudgetDetailsData data;

  /// Locale-aware number format.
  final NumberFormat numberFormat;

  /// Energy unit label (e.g. kcal).
  final String unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final hasCarryover = data.carryoverKcal.round() != 0;

    String gramsDelta(double grams) {
      final rounded = grams.round();
      if (rounded == 0) {
        return '±0 ${l10n.caloriesUnitGram}';
      }
      final sign = rounded > 0 ? '+' : '';
      return '$sign${numberFormat.format(rounded)} ${l10n.caloriesUnitGram}';
    }

    final carbsStr = gramsDelta(data.carryoverCarbsDeltaGrams);
    final fatStr = gramsDelta(data.carryoverFatDeltaGrams);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        _FormulaLine(
          icon: Icons.swap_horiz_rounded,
          style: theme.textTheme.bodySmall,
          text: l10n.diaryBudgetDetailsDistributionFormula(
            formatDiarySignedKcal(
              data.totalCarryoverBeforeTodayKcal,
              numberFormat,
              unit,
            ),
            data.remainingRunDays,
            formatDiarySignedKcal(data.carryoverKcal, numberFormat, unit),
          ),
        ),
        if (hasCarryover)
          _FormulaLine(
            icon: Icons.pie_chart_outline_rounded,
            style: theme.textTheme.labelSmall,
            text: l10n.diaryBudgetDetailsMacroAdjustment(carbsStr, fatStr),
          ),
        if (data.wasSafetyCapActive)
          _FormulaLine(
            icon: Icons.shield_rounded,
            style: theme.textTheme.labelSmall,
            text: l10n.diaryBudgetDetailsSafetyCapActive,
          ),
      ],
    );
  }
}

/// One line of the formula box: an icon and a text on a calm surface.
class _FormulaLine extends StatelessWidget {
  const new({required this.icon, required this.text, required this.style});

  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.iconSmall, color: colors.onSurface),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: Text(text, style: style)),
          ],
        ),
      ),
    );
  }
}
