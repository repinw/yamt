import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/app_fonts.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_framed_box.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_columns.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_title.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Nutrition table drawn like a food label: a framed box, a heavy rule
/// under the header and under the energy row. The value columns grow with
/// the text size. When a label no longer fits beside them without breaking
/// a word, the whole table puts labels and title on lines of their own, with
/// the columns under them. Without a per-100 column the eaten column takes
/// its width too.
class EatLabelTable extends StatelessWidget {
  /// Creates the label table.
  const new({
    required this.rows,
    this.eatenHeader,
    this.per100Header,
    super.key,
  });

  /// Nutrient rows, energy first.
  final List<NutritionFactsRow> rows;

  /// Header of the eaten column; without it the column has no header.
  final String? eatenHeader;

  /// Header of the per-100 column. The column is hidden when null.
  final String? per100Header;

  @override
  Widget build(BuildContext context) => EatFramedBox(
    child: LayoutBuilder(
      builder: (context, constraints) => _table(context, constraints.maxWidth),
    ),
  );

  Widget _table(BuildContext context, double maxWidth) {
    final colors = FoodLabelColors.of(context);
    final title = AppLocalizations.of(context)!.eatPageNutritionTitle;
    // Values and their headers use tabular figures, so digits line up.
    final headerStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      fontFamily: AppFonts.geist,
      fontFeatures: const [FontFeature.tabularFigures()],
      fontWeight: FontWeight.w500,
      color: colors.muted,
    );
    final columns = _measure(context, maxWidth, title, headerStyle);
    // Without any header the title has no cells beside or under it.
    final headers = eatenHeader == null && per100Header == null
        ? const <Widget>[]
        : columns.cells(
            per100Text: per100Header,
            per100Style: headerStyle,
            eatenText: _headerText(context, columns.eaten, headerStyle),
            eatenStyle: headerStyle,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EatLabelTitle(
          text: title,
          trailing: columns.stacked ? const <Widget>[] : headers,
          below: columns.stacked && headers.isNotEmpty
              ? _StackedCells(width: columns.stackedWidth, cells: headers)
              : null,
        ),
        for (final (index, row) in rows.indexed)
          _LabelRow(
            row: row,
            columns: columns,
            bottom: _bottomRule(colors, index),
          ),
      ],
    );
  }

  // A number and its unit never part, whatever the amount. A header of two
  // parts, such as "1 Portion · 70 g", that needs two lines breaks at its
  // dot, which goes.
  String _headerText(BuildContext context, double width, TextStyle? style) {
    final text = keepNumbersWithUnits(eatenHeader ?? '');
    return measureTextWidth(context, text, style) > width
        ? text.replaceFirst(' · ', '\n')
        : text;
  }

  EatLabelColumns _measure(
    BuildContext context,
    double maxWidth,
    String title,
    TextStyle? headerStyle,
  ) => EatLabelColumns.measure(
    context,
    maxWidth: maxWidth,
    title: title,
    titleStyle: EatLabelTitle.styleOf(context),
    rows: rows,
    eatenHeader: eatenHeader,
    per100Header: per100Header,
    headerStyle: headerStyle,
    figureStyle: context.graphitRegularNumberOn(
      _figureStyle(context, isPart: false),
    ),
    nameStyle: (row) => _nameStyle(context, row),
    per100Style: (row) => _valueStyle(context, row),
    eatenStyle: (row) =>
        context.graphitRegularNumberOn(_valueStyle(context, row)),
  );

  BorderSide _bottomRule(FoodLabelColors colors, int index) {
    if (index == rows.length - 1) {
      return BorderSide.none;
    }
    if (index == 0) {
      return BorderSide(color: colors.ink, width: AppFoodLabel.labelEnergyRule);
    }
    if (rows[index + 1].isPart) {
      return BorderSide(color: colors.rule);
    }
    return BorderSide(color: colors.ink);
  }
}

Color _rowColor(BuildContext context, NutritionFactsRow row) {
  final colors = FoodLabelColors.of(context);
  return row.accent ?? (row.isPart ? colors.muted : colors.ink);
}

// Names in regular text.
TextStyle? _nameStyle(BuildContext context, NutritionFactsRow row) {
  final textTheme = Theme.of(context).textTheme;
  return (row.isPart ? textTheme.bodySmall : textTheme.bodyMedium)?.copyWith(
    color: _rowColor(context, row),
    fontWeight: row.isPart
        ? FontWeight.w400
        : row.accent == null
        ? FontWeight.w500
        : FontWeight.w600,
  );
}

// Values in tabular figures.
TextStyle? _figureStyle(BuildContext context, {required bool isPart}) {
  final textTheme = Theme.of(context).textTheme;
  return (isPart ? textTheme.labelSmall : textTheme.bodySmall)?.copyWith(
    fontFamily: AppFonts.geist,
    fontFeatures: const [FontFeature.tabularFigures()],
    fontWeight: FontWeight.w400,
  );
}

TextStyle? _valueStyle(BuildContext context, NutritionFactsRow row) =>
    _figureStyle(
      context,
      isPart: row.isPart,
    )?.copyWith(color: _rowColor(context, row));

class _LabelRow extends StatelessWidget {
  const new({required this.row, required this.columns, required this.bottom});

  final NutritionFactsRow row;
  final EatLabelColumns columns;
  final BorderSide bottom;

  @override
  Widget build(BuildContext context) {
    final base = _valueStyle(context, row);
    final label = Text(row.label, style: _nameStyle(context, row));
    final values = columns.cells(
      per100Text: row.per100,
      per100Style: base,
      eatenText: row.eaten,
      eatenStyle: context.graphitRegularNumberOn(base),
    );

    return DecoratedBox(
      decoration: BoxDecoration(border: Border(bottom: bottom)),
      child: Padding(
        padding: EdgeInsets.only(
          left: row.isPart ? AppSpacing.md : 0,
          top: row.isPart ? AppSpacing.xxs : AppSpacing.xs,
          bottom: row.isPart ? AppSpacing.xxs : AppSpacing.xs,
        ),
        child: columns.stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label,
                  _StackedCells(width: columns.stackedWidth, cells: values),
                ],
              )
            : Row(
                children: [
                  Expanded(child: label),
                  ...values,
                ],
              ),
      ),
    );
  }
}

// The cells of a stacked table on their own line, at the end of it. Only
// when the columns are wider than the table, at very large text sizes, they
// shrink to fit, so no number breaks and nothing overflows.
class _StackedCells extends StatelessWidget {
  const new({required this.width, required this.cells});

  final double width;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: SizedBox(
      width: width,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(mainAxisSize: MainAxisSize.min, children: cells),
      ),
    ),
  );
}
