import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/features/progress/domain/progress_trend_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/models/progress_chart_window.dart';
import 'package:yamt/features/progress/presentation/models/progress_numbers.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_painter.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_period.dart';

/// A chart with one place per day: a finger picks a day, arrows and chips
/// change the period.
class ProgressChartView extends StatefulWidget {
  /// Creates the chart of [trends].
  const new({
    required this.trends,
    required this.label,
    required this.head,
    required this.painter,
    required this.legend,
    super.key,
  });

  /// Weight and Verbrauch per day.
  final ProgressTrends trends;

  /// What the chart shows, for screen readers.
  final String label;

  /// Builds the numbers above the chart, of the picked day or the period.
  final Widget Function(ProgressTrendPeriod period, int? picked) head;

  /// Creates the painter of the chart.
  final ProgressChartPainter Function(
    ProgressTrendPeriod period,
    int? picked,
    ProgressChartStyle style,
  )
  painter;

  /// Explains the lines below the chart.
  final Widget legend;

  /// Key of the chart that the finger touches.
  static const chartKey = ValueKey<String>('progress-chart');

  @override
  State<ProgressChartView> createState() => _ProgressChartViewState();
}

class _ProgressChartViewState extends State<ProgressChartView> {
  ProgressChartRange _range = ProgressChartRange.threeMonths;
  var _daysBack = 0;

  /// The picked day; as a date, so new data keep it.
  DateTime? _picked;

  void _show(ProgressChartWindow window) => setState(() {
    _range = window.range;
    _daysBack = window.daysBack;
    _picked = null;
  });

  @override
  Widget build(BuildContext context) {
    final days = widget.trends.days;
    final window = ProgressChartWindow(
      count: days.length,
      range: _range,
      daysBack: _daysBack,
    );
    final period = ProgressTrendPeriod(
      trends: widget.trends,
      first: window.first,
      last: window.last,
    );
    final pickedDay = _picked;
    final picked = pickedDay == null
        ? null
        : localDaysBetween(
            days.first.day,
            pickedDay,
          ).clamp(window.first, window.last);
    final painter = widget.painter(period, picked, ProgressChartStyle(context));
    void pick(int index) => setState(() => _picked = days[index].day);
    final spoken = picked ?? window.last;
    final numbers = ProgressNumbers(context);
    final today = widget.trends.today;
    String spokenDay(int index) => numbers.weekdayDay(
      days[index.clamp(window.first, window.last)].day,
      today: today,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(liveRegion: true, child: widget.head(period, picked)),
        const SizedBox(height: AppSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            void pickAt(Offset place) =>
                pick(painter.dayAt(place.dx, constraints.maxWidth));
            return Semantics(
              label: widget.label,
              value: spokenDay(spoken),
              increasedValue: spokenDay(spoken + 1),
              decreasedValue: spokenDay(spoken - 1),
              onIncrease: spoken < window.last ? () => pick(spoken + 1) : null,
              onDecrease: spoken > window.first ? () => pick(spoken - 1) : null,
              // Up and down stay with the page, so only sideways counts.
              child: GestureDetector(
                key: ProgressChartView.chartKey,
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => pickAt(details.localPosition),
                onHorizontalDragStart: (details) =>
                    pickAt(details.localPosition),
                onHorizontalDragUpdate: (details) =>
                    pickAt(details.localPosition),
                child: SizedBox(
                  height: AppProgress.detailChartHeight,
                  child: CustomPaint(size: Size.infinite, painter: painter),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        widget.legend,
        const SizedBox(height: AppSpacing.tight),
        ProgressChartPeriod(
          window: window,
          text: numbers.dayRange(
            days[window.first].day,
            days[window.last].day,
            today: today,
          ),
          onChanged: _show,
        ),
      ],
    );
  }
}
