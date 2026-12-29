import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_bar_words.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_big_text.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_fade_in.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_kcal_texts.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Left column of the budget card: the kcal left (or eaten) as a big
/// number, what it means, and the kcal bar, which can mark where the day
/// should be by now; the open details name the marks of the bar. Over the
/// target it shows the overage in orange; a pause day shows its word instead.
class DiaryBudgetKcalColumn extends StatelessWidget {
  /// Creates the column.
  const new({
    required this.data,
    required this.showDetails,
    required this.showEaten,
    required this.numberFormat,
    super.key,
  });

  /// Card data.
  final DiaryBudgetCardData data;

  /// Whether the details are open.
  final bool showDetails;

  /// Whether the big number shows the kcal eaten, plans counted, instead of
  /// the kcal left. A pause day always shows what was eaten.
  final bool showEaten;

  /// Locale number format.
  final NumberFormat numberFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final metrics = data.metrics;
    final (:unitStyle, :subStyle) = _styles(context);
    String kcal(double value) => numberFormat.format(value.round());
    // Going over is the miss for every weight goal but gaining.
    final overColor = data.overIsMiss ? colors.over : colors.ink;

    if (data.isPauseDay) {
      return _PauseKcal(
        data: data,
        showDetails: showDetails,
        numberFormat: numberFormat,
      );
    }

    final counted = metrics.eatenKcal + data.countedPlannedKcal;
    final (:value, :unit, color: _) = diaryBudgetKcalTexts(
      context,
      data: data,
      showEaten: showEaten,
      numberFormat: numberFormat,
    );
    // The eaten view never warns; it counts what was eaten.
    final color = data.isOver && !showEaten
        ? overColor
        : data.isPlannedDay
        ? colors.plan
        : colors.accentText;
    final planned = l10n.diaryBudgetMacroPlanned(kcal(data.countedPlannedKcal));
    final hasTotal = !showEaten;
    return Column(
      key: DiaryBudgetCardKeys.kcalColumn,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxs,
      children: [
        DiaryBudgetCrossFade(
          value: value,
          child: DiaryBudgetBigText(
            value,
            size: AppBudgetCard.bigNumber,
            color: color,
          ),
        ),
        DiaryBudgetCrossFade(
          value: unit,
          child: Text(
            unit,
            key: DiaryBudgetCardKeys.kcalUnit,
            style: unitStyle,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (showDetails)
          DiaryBudgetFadeIn(
            child: DiaryBudgetBarWords(
              paceShare: switch (data.paceKcal) {
                final pace? when metrics.targetKcal > 0 =>
                  pace / metrics.targetKcal,
                _ => null,
              },
            ),
          ),
        _KcalLine(
          // Only the eaten view shows no text under the bar.
          endsAtBar: showDetails && !hasTotal,
          DiaryBudgetLine(
            eaten: metrics.eatenKcal,
            planned: data.countedPlannedKcal,
            target: metrics.targetKcal,
            // On a planned day all of the day is a plan; else the eaten kcal
            // take the user's accent.
            eatenColor: data.isPlannedDay ? colors.plan : colors.accent,
            pace: data.paceKcal,
            overColor: overColor,
            partKeys: _barKeys,
          ),
        ),
        // The eaten view already shows eaten of target.
        if (showDetails && hasTotal)
          DiaryBudgetFadeIn(
            child: DiaryBudgetCrossFade(
              value: (counted.round(), data.countedPlannedKcal.round()),
              child: Text.rich(
                key: DiaryBudgetCardKeys.kcalTotal,
                TextSpan(
                  text: l10n.diaryBudgetKcalEatenOfTarget(
                    kcal(counted),
                    kcal(metrics.targetKcal),
                  ),
                  children: [
                    if (data.countedPlannedKcal.round() > 0)
                      TextSpan(
                        text: '\n$planned',
                        style: subStyle?.copyWith(color: colors.plan),
                      ),
                  ],
                ),
                style: subStyle,
              ),
            ),
          ),
      ],
    );
  }
}

/// The kcal column of a pause day: its word in grey, what was eaten and
/// planned, and that the day is ignored.
class _PauseKcal extends StatelessWidget {
  const new({
    required this.data,
    required this.showDetails,
    required this.numberFormat,
  });

  final DiaryBudgetCardData data;
  final bool showDetails;
  final NumberFormat numberFormat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final metrics = data.metrics;
    final (:unitStyle, :subStyle) = _styles(context);
    String kcal(double value) => numberFormat.format(value.round());

    final planned = data.countedPlannedKcal;
    return Column(
      key: DiaryBudgetCardKeys.kcalColumn,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxs,
      children: [
        DiaryBudgetBigText(
          l10n.diaryBalancePauseDayValue,
          size: AppBudgetCard.bigWord,
          color: colors.muted,
        ),
        Text.rich(
          key: DiaryBudgetCardKeys.kcalUnit,
          TextSpan(
            text: l10n.diaryBudgetPauseEaten(kcal(metrics.realEatenKcal)),
            children: [
              if (planned > 0)
                TextSpan(
                  text: ' ${l10n.diaryBudgetPausePlanned(kcal(planned))}',
                  style: unitStyle?.copyWith(color: colors.plan),
                ),
            ],
          ),
          style: unitStyle,
        ),
        Text(l10n.diaryBalancePauseDaySubtitle, style: subStyle),
        const SizedBox(height: AppSpacing.xs),
        _KcalLine(
          endsAtBar: showDetails,
          DiaryBudgetLine(
            eaten: metrics.realEatenKcal,
            planned: planned,
            target: null,
            scaleKcal: metrics.targetKcal,
            eatenColor: colors.muted,
            partKeys: _barKeys,
          ),
        ),
      ],
    );
  }
}

/// The kcal [line] with the room under its bar cut to that of a macro line,
/// or, when [endsAtBar], with no room under it, so that the block of the
/// column ends where the bar does.
class _KcalLine extends StatelessWidget {
  const new(this.line, {required this.endsAtBar});

  final DiaryBudgetLine line;
  final bool endsAtBar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height:
          AppBudgetCard.line -
          (endsAtBar
              ? AppBudgetCard.kcalLineBelowBar
              : AppBudgetCard.kcalLineLift),
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: AppBudgetCard.line,
        maxHeight: AppBudgetCard.line,
        child: line,
      ),
    );
  }
}

/// The keys of the kcal bar.
const ({Key bar, Key eaten, Key over}) _barKeys = (
  bar: DiaryBudgetCardKeys.kcalBar,
  eaten: DiaryBudgetCardKeys.kcalBarEaten,
  over: DiaryBudgetCardKeys.kcalBarOver,
);

/// The unit line under the big number and the smaller lines under it.
({TextStyle? unitStyle, TextStyle? subStyle}) _styles(BuildContext context) {
  final textTheme = Theme.of(context).textTheme;
  final muted = FoodLabelColors.of(context).muted;
  return (
    unitStyle: textTheme.bodyMedium?.copyWith(
      fontFamily: AppFonts.geist,
      fontWeight: FontWeight.w500,
      color: muted,
    ),
    subStyle: textTheme.bodySmall?.copyWith(
      fontFamily: AppFonts.geist,
      color: muted,
    ),
  );
}
