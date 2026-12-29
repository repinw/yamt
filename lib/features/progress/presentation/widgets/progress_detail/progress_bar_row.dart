import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_progress_constants.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// Name, share, and value of a [ProgressBarRows] row.
typedef ProgressBarEntry = ({InlineSpan name, Widget bar, InlineSpan value});

/// Rows of a name, a bar, and a value. The bars of all rows are equally wide;
/// where large text leaves them no room they go below the words.
class ProgressBarRows extends StatelessWidget {
  /// Creates the rows; [barTitle] stands above the bars, given their width.
  const new({
    required this.rows,
    required this.columnRows,
    this.barTitle,
    super.key,
  });

  /// The rows, from the top.
  final List<ProgressBarEntry> rows;

  /// The rows that set the widths, so several groups line up.
  final List<ProgressBarEntry> columnRows;

  /// Stands above the bars.
  final Widget? barTitle;

  @override
  Widget build(BuildContext context) {
    double widest(InlineSpan Function(ProgressBarEntry row) span) => columnRows
        .map((row) => measureLineWidth(context, span(row)).ceilToDouble())
        .fold(0, math.max);
    final nameWidth = widest((row) => row.name);
    final valueWidth = widest((row) => row.value);
    final barTitle = this.barTitle;
    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth =
            constraints.maxWidth -
            nameWidth -
            valueWidth -
            AppSpacing.md -
            AppSpacing.md;
        final isStacked = barWidth < AppProgress.minBarWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: isStacked ? AppSpacing.md : AppSpacing.xs,
          children: [
            if (barTitle != null)
              Padding(
                padding: isStacked
                    ? EdgeInsets.zero
                    : EdgeInsets.only(
                        left: nameWidth + AppSpacing.md,
                        right: valueWidth + AppSpacing.md,
                      ),
                child: barTitle,
              ),
            for (final row in rows)
              MergeSemantics(
                child: isStacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: AppSpacing.md,
                            children: [
                              Text.rich(row.name),
                              Text.rich(row.value),
                            ],
                          ),
                          row.bar,
                        ],
                      )
                    : Row(
                        spacing: AppSpacing.md,
                        children: [
                          SizedBox(
                            width: nameWidth,
                            child: Text.rich(row.name),
                          ),
                          Expanded(child: row.bar),
                          SizedBox(
                            width: valueWidth,
                            child: Text.rich(
                              row.value,
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
              ),
          ],
        );
      },
    );
  }
}
