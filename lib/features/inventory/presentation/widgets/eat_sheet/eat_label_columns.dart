import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_food_label_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/l10n/app_localizations.dart';

// The longest usual values of four digits before the comma: a whole number,
// such as an energy, and grams with two or one decimals.
const _reserveWhole = 8888;
const _reserveGrams = 888.88;
const _reserveLargeGrams = 8888.8;

/// Column widths and arrangement of a food label table, measured from its
/// texts, so that no number and no word of a label breaks.
class EatLabelColumns {
  const new _({
    required this.per100,
    required this.eaten,
    required this.stacked,
    required this.stackedWidth,
  });

  /// Measures the texts of a table of [maxWidth]. A column is as wide as
  /// usual or as its widest unbreakable part, whichever is larger. The
  /// header of the per-100 column, such as "Je 100 g", counts as one part.
  /// The eaten column also holds long values in [figureStyle], so the table
  /// stays as it is while the amount changes.
  factory measure(
    BuildContext context, {
    required double maxWidth,
    required String title,
    required TextStyle? titleStyle,
    required List<NutritionFactsRow> rows,
    required String eatenHeader,
    required String? per100Header,
    required TextStyle? headerStyle,
    required TextStyle? figureStyle,
    required TextStyle? Function(NutritionFactsRow row) nameStyle,
    required TextStyle? Function(NutritionFactsRow row) per100Style,
    required TextStyle? Function(NutritionFactsRow row) eatenStyle,
  }) => _Measurer.use(context, (measurer) {
    final per100 = per100Header == null
        ? null
        : _per100Width(measurer, [
            (keepTogether(per100Header), headerStyle),
            for (final row in rows)
              if (row.per100 case final value?) (value, per100Style(row)),
          ]);
    final eaten = _eatenWidth(
      measurer.widestPart([
        for (final row in rows) (row.eaten, eatenStyle(row)),
        ..._headerAndReserve(context, eatenHeader, headerStyle, figureStyle),
      ]),
      alone: per100 == null,
    );
    return EatLabelColumns._arranged(
      per100,
      eaten,
      measurer: measurer,
      maxWidth: maxWidth,
      title: (title, titleStyle),
      rows: rows,
      nameStyle: nameStyle,
    );
  });

  // Stacks the table when a word of the title or of a label no longer fits
  // beside the columns.
  factory _arranged(
    double? per100,
    double eaten, {
    required _Measurer measurer,
    required double maxWidth,
    required (String, TextStyle?) title,
    required List<NutritionFactsRow> rows,
    required TextStyle? Function(NutritionFactsRow row) nameStyle,
  }) {
    final width = _columnsWidth(per100, eaten);
    return EatLabelColumns._(
      per100: per100,
      eaten: eaten,
      stacked: !_fitBeside(measurer, maxWidth - width, [
        (title.$1, title.$2, 0),
        for (final row in rows)
          (row.label, nameStyle(row), _indent(row.isPart)),
      ]),
      // The narrowest line, an indented one, sets the width of all.
      stackedWidth: math.min(
        width,
        maxWidth - _indent(rows.any((row) => row.isPart)),
      ),
    );
  }

  /// Width of the per-100 column, or null without one.
  final double? per100;

  /// Width of the eaten column.
  final double eaten;

  /// Whether each label and the title stand on a line of their own, with the
  /// columns under them.
  final bool stacked;

  /// Width of each line of columns in a stacked table. It is the same for
  /// all lines, so columns wider than the table shrink by the same factor.
  final double stackedWidth;

  /// The texts of one line of the table in their columns.
  List<Widget> cells({
    required String? per100Text,
    required TextStyle? per100Style,
    required String eatenText,
    required TextStyle? eatenStyle,
  }) => [
    if (per100 case final width?) ...[
      SizedBox(
        width: width,
        child: Text(
          per100Text ?? '',
          textAlign: TextAlign.end,
          style: per100Style,
        ),
      ),
      const SizedBox(width: AppFoodLabel.labelColumnGap),
    ],
    SizedBox(
      width: eaten,
      child: Text(eatenText, textAlign: TextAlign.end, style: eatenStyle),
    ),
  ];
}

double _indent(bool isPart) => isPart ? AppSpacing.md : 0;

// Whether no word of the title and the labels, each with its indent, is
// wider than the room beside the columns.
bool _fitBeside(
  _Measurer measurer,
  double room,
  List<(String, TextStyle?, double)> texts,
) => texts.every(
  (text) => measurer.longestWord(text.$1, text.$2) <= room - text.$3,
);

double _per100Width(_Measurer measurer, List<(String, TextStyle?)> texts) =>
    _withGap(AppFoodLabel.per100Column, measurer.widestPart(texts));

// The column next to the labels keeps a gap to them when it grows.
double _withGap(double usual, double part) =>
    math.max(usual, part + AppFoodLabel.labelColumnGap);

// Without a per-100 column the eaten column takes its width and the gap.
double _eatenWidth(double part, {required bool alone}) => alone
    ? _withGap(
        AppFoodLabel.per100Column +
            AppFoodLabel.labelColumnGap +
            AppFoodLabel.eatenColumn,
        part,
      )
    : math.max(AppFoodLabel.eatenColumn, part);

// The width of the columns together, with the gap between two.
double _columnsWidth(double? per100, double eaten) =>
    eaten + (per100 == null ? 0 : per100 + AppFoodLabel.labelColumnGap);

// The eaten header, and what the column keeps room for while the amount
// changes.
List<(String, TextStyle?)> _headerAndReserve(
  BuildContext context,
  String header,
  TextStyle? headerStyle,
  TextStyle? figureStyle,
) => [
  (header, headerStyle),
  for (final value in _longValues(context)) (value, figureStyle),
  for (final amount in _longAmounts(context, header)) (amount, headerStyle),
];

// Values that no usual amount exceeds, as the table formats them.
List<String> _longValues(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final number = _numberFormat(context);
  return [
    '${number.format(_reserveWhole)} ${l10n.caloriesUnitKilojoule}',
    '${number.format(_reserveWhole)} ${l10n.caloriesUnitKcal}',
    '${number.format(_reserveGrams)} ${l10n.caloriesUnitGram}',
    '${number.format(_reserveLargeGrams)} ${l10n.caloriesUnitGram}',
  ];
}

// For a header that holds an amount, such as "200 g", the longest usual one.
List<String> _longAmounts(BuildContext context, String header) {
  final l10n = AppLocalizations.of(context)!;
  final number = _numberFormat(context);
  return [
    for (final unit in [l10n.caloriesUnitGram, l10n.caloriesUnitMilliliter])
      if (header.contains(RegExp('\\d\\s${RegExp.escape(unit)}\\b')))
        '${number.format(_reserveWhole)} $unit',
  ];
}

NumberFormat _numberFormat(BuildContext context) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag())
      ..maximumFractionDigits = 2;

/// Measures texts as [Text] lays them out.
class _Measurer {
  new(BuildContext context)
    : _defaultStyle = DefaultTextStyle.of(context).style,
      _isBold = MediaQuery.boldTextOf(context),
      _painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      );

  final TextStyle _defaultStyle;
  final bool _isBold;
  final TextPainter _painter;

  /// Runs [measure] with a measurer for [context], then disposes it.
  static T use<T>(BuildContext context, T Function(_Measurer) measure) {
    final measurer = _Measurer(context);
    try {
      return measure(measurer);
    } finally {
      measurer._painter.dispose();
    }
  }

  /// Width of the widest part of [text] that has no line break in it.
  double longestWord(String text, TextStyle? style) {
    final merged = _defaultStyle.merge(style);
    _painter
      ..text = TextSpan(
        text: text,
        style: _isBold ? merged.copyWith(fontWeight: FontWeight.bold) : merged,
      )
      ..layout();
    return _painter.minIntrinsicWidth.ceilToDouble();
  }

  /// The longest word of all [texts], a number and its unit being one word.
  double widestPart(List<(String, TextStyle?)> texts) => texts.fold(
    0,
    (widest, text) =>
        math.max(widest, longestWord(keepNumbersWithUnits(text.$1), text.$2)),
  );
}
