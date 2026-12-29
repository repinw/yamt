import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/progress/presentation/models/progress_chart_window.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The period of a chart: arrows to earlier and later days around its dates,
/// and a chip for each length.
class ProgressChartPeriod extends StatelessWidget {
  /// Creates the period choice.
  const new({
    required this.window,
    required this.text,
    required this.onChanged,
    super.key,
  });

  /// The days that show.
  final ProgressChartWindow window;

  /// The dates of the period.
  final String text;

  /// Called with the days to show next.
  final ValueChanged<ProgressChartWindow> onChanged;

  /// Key of the arrow to earlier days.
  static const backKey = ValueKey<String>('progress-chart-back');

  /// Key of the arrow to later days.
  static const onKey = ValueKey<String>('progress-chart-on');

  /// Key of the chip of [range].
  static ValueKey<String> rangeKey(ProgressChartRange range) =>
      ValueKey<String>('progress-chart-range-${range.name}');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              key: backKey,
              tooltip: l10n.progressPeriodBack,
              onPressed: window.hasEarlier
                  ? () => onChanged(window.earlier)
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            IconButton(
              key: onKey,
              tooltip: l10n.progressPeriodOn,
              onPressed: window.hasLater ? () => onChanged(window.later) : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.xs,
          children: [
            for (final range in ProgressChartRange.values)
              ChoiceChip(
                key: rangeKey(range),
                label: Text(switch (range) {
                  ProgressChartRange.fourWeeks =>
                    l10n.progressWeightsRangeFourWeeks,
                  ProgressChartRange.threeMonths =>
                    l10n.progressPeriodThreeMonths,
                  ProgressChartRange.all => l10n.progressWeightsRangeAll,
                }),
                selected: range == window.range,
                onSelected: (_) => onChanged(
                  ProgressChartWindow(count: window.count, range: range),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
