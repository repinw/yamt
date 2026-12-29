import 'dart:math' as math;

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/progress/domain/progress_trend_period.dart';
import 'package:yamt/features/progress/domain/progress_trends.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_chart/progress_chart_scale.dart';

/// Colors, texts, and sizes of the charts, taken from the context once.
@immutable
class ProgressChartStyle {
  /// Reads the style from [context].
  new(BuildContext context)
    : colors = FoodLabelColors.of(context),
      surface = Theme.of(context).colorScheme.surface,
      label = Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: FoodLabelColors.of(context).muted),
      textScaler = MediaQuery.textScalerOf(context),
      textDirection = Directionality.of(context),
      locale = Localizations.localeOf(context).toLanguageTag();

  /// Colors of the app.
  final FoodLabelColors colors;

  /// Color behind the chart.
  final Color surface;

  /// Style of the labels.
  final TextStyle? label;

  /// Scale of the labels.
  final TextScaler textScaler;

  /// Direction of the labels.
  final TextDirection textDirection;

  /// Language of the labels.
  final String locale;

  /// [text] laid out as a label.
  TextPainter text(String text) => TextPainter(
    text: TextSpan(text: text, style: label),
    textScaler: textScaler,
    textDirection: textDirection,
  )..layout();

  @override
  bool operator ==(Object other) =>
      other is ProgressChartStyle &&
      other.colors == colors &&
      other.surface == surface &&
      other.label == label &&
      other.textScaler == textScaler &&
      other.textDirection == textDirection &&
      other.locale == locale;

  @override
  int get hashCode =>
      Object.hash(colors, surface, label, textScaler, textDirection, locale);
}

/// Draws the lines, the labels, and the picked day around the content of a
/// chart, with one place per day.
abstract class ProgressChartPainter extends CustomPainter {
  /// Creates the painter of [period]; [picked] is a position in its days.
  const new({required this.period, required this.picked, required this.style});

  /// The days that show.
  final ProgressTrendPeriod period;

  /// The picked day, or `null`.
  final int? picked;

  /// Colors and texts.
  final ProgressChartStyle style;

  /// The values that the chart covers.
  ProgressChartScale get scale;

  /// Text of a line at [value].
  String lineLabel(double value);

  /// Value of the point on the picked day, or `null` without one.
  double? pointValue(ProgressTrendDay day);

  /// Draws the content between the lines and the picked day.
  void paintContent(Canvas canvas, ProgressChartPlot plot);

  /// Width of the labels beside the lines.
  double _labelWidth() => scale.lines
      .map((value) => style.text(lineLabel(value)).width)
      .reduce(math.max);

  /// Position of the day nearest to [dx] in a chart of [width].
  int dayAt(double dx, double width) {
    final plotWidth = width - _labelWidth() - AppSpacing.md;
    final span = period.last - period.first;
    final inner = plotWidth - 2 * AppProgress.chartInset;
    final share = ((dx - AppProgress.chartInset) / inner).clamp(0, 1);
    return period.first + (share * span).round();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = this.scale;
    final labels = [
      for (final value in scale.lines) (value, style.text(lineLabel(value))),
    ];
    final labelHeight = labels.first.$2.height;
    final plot = ProgressChartPlot(
      area: Rect.fromLTRB(
        0,
        labelHeight / 2,
        size.width - _labelWidth() - AppSpacing.md,
        size.height - labelHeight - AppSpacing.xs,
      ),
      scale: scale,
      first: period.first,
      last: period.last,
    );
    final line = Paint()
      ..color = style.colors.rule
      ..strokeWidth = AppProgress.thinStroke;
    for (final (value, label) in labels) {
      final y = plot.y(value);
      canvas.drawLine(Offset(0, y), Offset(plot.area.right, y), line);
      label.paint(
        canvas,
        Offset(size.width - label.width, y - labelHeight / 2),
      );
    }
    canvas
      ..save()
      ..clipRect(plot.area.inflate(AppProgress.trendStroke));
    paintContent(canvas, plot);
    canvas.restore();
    _paintDays(canvas, plot, size);
    _paintPicked(canvas, plot);
  }

  void _paintDays(Canvas canvas, ProgressChartPlot plot, Size size) {
    var free = double.negativeInfinity;
    for (final (index, text) in _dayLabels()) {
      final label = style.text(text);
      final left = plot.x(index) - label.width / 2;
      if (left < free || left < 0 || left + label.width > size.width) continue;
      label.paint(canvas, Offset(left, plot.area.bottom + AppSpacing.xs));
      free = left + label.width + AppSpacing.md;
    }
  }

  /// The first days of the months; in a short period one day per week.
  Iterable<(int, String)> _dayLabels() sync* {
    final days = period.trends.days;
    final isShort = period.last - period.first < AppProgress.dayLabelMaxDays;
    final spansYears =
        period.last - period.first > AppProgress.monthLabelMaxDays;
    final format = isShort
        ? DateFormat.MMMd(style.locale)
        : spansYears
        ? DateFormat.yMMM(style.locale)
        : DateFormat.MMM(style.locale);
    for (var index = period.first; index <= period.last; index++) {
      final shows = isShort
          ? (period.last - index) % DateTime.daysPerWeek == 0
          : days[index].day.day == 1;
      if (shows) yield (index, format.format(days[index].day));
    }
  }

  void _paintPicked(Canvas canvas, ProgressChartPlot plot) {
    final picked = this.picked;
    if (picked == null) return;
    final x = plot.x(picked);
    canvas.drawLine(
      Offset(x, plot.area.top),
      Offset(x, plot.area.bottom),
      Paint()
        ..color = style.colors.ink
        ..strokeWidth = AppProgress.thinStroke,
    );
    final value = pointValue(period.trends.days[picked]);
    if (value == null) return;
    final point = Offset(x, plot.y(value));
    canvas
      ..drawCircle(
        point,
        AppProgress.wayPointRadius + AppProgress.baseStroke,
        Paint()..color = style.surface,
      )
      ..drawCircle(
        point,
        AppProgress.wayPointRadius,
        Paint()..color = style.colors.ink,
      );
  }

  @override
  bool shouldRepaint(ProgressChartPainter oldDelegate) =>
      oldDelegate.period.trends != period.trends ||
      oldDelegate.period.first != period.first ||
      oldDelegate.period.last != period.last ||
      oldDelegate.picked != picked ||
      oldDelegate.style != style;
}

/// Where the days and values of a chart lie.
@immutable
class ProgressChartPlot {
  /// Creates the plot for the days from [first] to [last] in [area].
  const new({
    required this.area,
    required this.scale,
    required this.first,
    required this.last,
  });

  /// The space of the content.
  final Rect area;

  /// The values from the bottom to the top of [area].
  final ProgressChartScale scale;

  /// The first day.
  final int first;

  /// The last day.
  final int last;

  /// Distance between two days.
  double get dayWidth =>
      (area.width - 2 * AppProgress.chartInset) / math.max(last - first, 1);

  /// Place of the day at [index]; a single day stands at the end.
  double x(int index) => last == first
      ? area.right - AppProgress.chartInset
      : area.left + AppProgress.chartInset + (index - first) * dayWidth;

  /// Height of [value].
  double y(double value) =>
      area.bottom -
      (value - scale.low) / (scale.high - scale.low) * area.height;
}
