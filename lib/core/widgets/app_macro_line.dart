import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Kcal with protein, carbs and fat in one line: "120 kcal · E 3 · K 12 ·
/// F 4".
///
/// The kcal show rounded, the macros with up to one decimal in the locale. The
/// numbers of the three macros show in their fixed colours; the letters and
/// the dots keep the text colour. No pill, box or border.
///
/// The line wraps only between its groups, so "120 kcal", "E 3", "K 12" and
/// "F 4" never split. A line never starts or ends with a dot: where the line
/// wraps, the dot at the break does not show. A group wider than the line
/// stands alone on its line.
class AppMacroLine extends StatelessWidget {
  /// Creates the line for one food, meal or day.
  const new({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.kcalText,
    super.key,
  });

  /// Energy in kcal.
  final double kcal;

  /// Protein in grams.
  final double protein;

  /// Carbohydrates in grams.
  final double carbs;

  /// Fat in grams.
  final double fat;

  /// The kcal as text, such as "≈ 120 kcal" for an estimate; `null` for
  /// "120 kcal".
  final String? kcalText;

  @override
  Widget build(BuildContext context) {
    final layout = _MacroLayout(
      groups: _groups(context),
      textStyle: Theme.of(context).textTheme.bodyMedium,
      defaultStyle: rootTextStyle(context),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
      locale: Localizations.localeOf(context),
    );
    return _MacroLineBox(
      layout: layout,
      child: LayoutBuilder(
        builder: (context, constraints) =>
            Text.rich(layout.compose(constraints.maxWidth)),
      ),
    );
  }

  // Kcal and the three macros, each of them one group that never splits.
  List<InlineSpan> _groups(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accents = MetricAccentColors.of(context);
    final numberStyle = context.graphitNumberStyle;
    final format = NumberFormat(
      '#,##0.#',
      Localizations.localeOf(context).toLanguageTag(),
    );
    final macros = [
      (l10n.diaryDashboardMacroProteinShort, protein, accents.protein),
      (l10n.diaryDashboardMacroCarbsShort, carbs, accents.carbs),
      (l10n.diaryDashboardMacroFatShort, fat, accents.fat),
    ];
    return [
      TextSpan(
        text: keepTogether(kcalText ?? l10n.commonKcalValue(kcal.round())),
        style: numberStyle,
      ),
      for (final (letter, grams, color) in macros)
        TextSpan(
          children: [
            TextSpan(text: '$letter$noBreakSpace'),
            TextSpan(
              text: format.format(grams),
              style: numberStyle.copyWith(color: color),
            ),
          ],
        ),
    ];
  }
}

// The dot between two groups of one line; it never wraps, so the explicit line
// break is the only place where the line wraps between groups.
const _separator = TextSpan(text: '$noBreakSpace·$noBreakSpace');

// What a macro line sets and how: the groups, the styles and the text
// settings that decide the lines. Two layouts with the same inputs compose the
// same text, so the render object keeps the first one and its cache.
@immutable
class _MacroLayout {
  new({
    required this.groups,
    required this.textStyle,
    required this.defaultStyle,
    required this.textScaler,
    required this.textDirection,
    required this.locale,
  });

  final List<InlineSpan> groups;
  final TextStyle? textStyle;
  final TextStyle defaultStyle;
  final TextScaler textScaler;
  final TextDirection textDirection;
  final Locale locale;

  // The text composed for a width; a few widths are asked again and again
  // while the cards measure.
  final _composed = <double, TextSpan>{};

  @override
  bool operator ==(Object other) =>
      other is _MacroLayout &&
      listEquals(groups, other.groups) &&
      textStyle == other.textStyle &&
      defaultStyle == other.defaultStyle &&
      textScaler == other.textScaler &&
      textDirection == other.textDirection &&
      locale == other.locale;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(groups),
    textStyle,
    defaultStyle,
    textScaler,
    textDirection,
    locale,
  );

  TextPainter _painter(List<InlineSpan> line) => TextPainter(
    text: TextSpan(
      style: defaultStyle,
      children: [TextSpan(style: textStyle, children: line)],
    ),
    textDirection: textDirection,
    textScaler: textScaler,
    locale: locale,
  );

  // The groups in lines no wider than [width]: a line takes the next group
  // while it still fits on one line, else the group starts a new one.
  TextSpan compose(double width) =>
      _composed.putIfAbsent(width, () => _compose(width));

  TextSpan _compose(double width) {
    final lines = [
      <InlineSpan>[groups.first],
    ];
    for (final group in groups.skip(1)) {
      final joined = [...lines.last, _separator, group];
      final test = _painter(joined)..layout(maxWidth: width);
      final fits = test.computeLineMetrics().length == 1;
      test.dispose();
      fits ? lines.last = joined : lines.add([group]);
    }
    return TextSpan(
      style: textStyle,
      children: [
        for (final (index, line) in lines.indexed) ...[
          if (index > 0) const TextSpan(text: '\n'),
          ...line,
        ],
      ],
    );
  }

  // The painter of the text composed for [composeWidth], laid out in
  // [layoutWidth]; the caller disposes it.
  TextPainter laidOut(double composeWidth, double layoutWidth) =>
      _painter([compose(composeWidth)])..layout(maxWidth: layoutWidth);

  // The size of the text composed for [composeWidth], laid out in
  // [layoutWidth].
  Size measure(double composeWidth, double layoutWidth) {
    final text = laidOut(composeWidth, layoutWidth);
    final size = text.size;
    text.dispose();
    return size;
  }
}

// The box around the `LayoutBuilder` of the line. A `LayoutBuilder` has no
// intrinsic sizes, but the cards in the cookbook ask for them
// (`IntrinsicHeight`), so this box answers them itself from the text that
// [_MacroLayout] lays out.
class _MacroLineBox extends SingleChildRenderObjectWidget {
  const new({required this.layout, required super.child});

  final _MacroLayout layout;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMacroLineBox(layout);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderMacroLineBox).macroLayout = layout;
  }
}

class _RenderMacroLineBox extends RenderProxyBox {
  new(this._layout);

  _MacroLayout _layout;

  _MacroLayout get macroLayout => _layout;

  set macroLayout(_MacroLayout value) {
    if (value == _layout) return;
    _layout = value;
    markNeedsLayout();
  }

  // Every group on its own line: the widest group.
  @override
  double computeMinIntrinsicWidth(double height) =>
      _layout.measure(0, double.infinity).width;

  // All groups on one line.
  @override
  double computeMaxIntrinsicWidth(double height) =>
      _layout.measure(double.infinity, double.infinity).width;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _layout.measure(width, width).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _layout.measure(width, width).height;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _layout.measure(constraints.maxWidth, constraints.maxWidth),
  );

  // The baseline of the first line, as the paragraph inside answers it.
  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final text = _layout.laidOut(constraints.maxWidth, constraints.maxWidth);
    final distance = text.computeDistanceToActualBaseline(baseline);
    text.dispose();
    return distance;
  }
}
