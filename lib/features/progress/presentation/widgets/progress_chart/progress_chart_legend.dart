import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/features/progress/presentation/widgets/progress_tiles/progress_tile_text.dart';

/// How a legend shows its color.
enum ProgressLegendMark {
  /// A short line.
  line,

  /// A point.
  dot,

  /// A filled square.
  area,
}

/// Names the lines, points, and areas of a chart.
class ProgressChartLegend extends StatelessWidget {
  /// Creates the legend.
  const new({required this.entries, super.key});

  /// Mark, color, and name of each entry.
  final List<(ProgressLegendMark, Color, String)> entries;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xl,
      runSpacing: AppSpacing.tight,
      children: [
        for (final (mark, color, name) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(
                    mark == ProgressLegendMark.dot
                        ? AppRadius.pill
                        : AppSpacing.xxs,
                  ),
                ),
                child: SizedBox(
                  width: switch (mark) {
                    ProgressLegendMark.line => AppSpacing.xl,
                    ProgressLegendMark.dot => 2 * AppProgress.weighInRadius,
                    ProgressLegendMark.area => AppSpacing.md,
                  },
                  height: switch (mark) {
                    ProgressLegendMark.line => AppProgress.wayStroke,
                    ProgressLegendMark.dot => 2 * AppProgress.weighInRadius,
                    ProgressLegendMark.area => AppSpacing.md,
                  },
                ),
              ),
              Flexible(child: ProgressTileText(name)),
            ],
          ),
      ],
    );
  }
}
