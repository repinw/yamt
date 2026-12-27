import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Whether the user set text larger than the default size.
///
/// The dashboard tiles and the budget card look as they always did at the
/// default size; only larger text makes them drop what does not fit whole.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1;

/// The style that `Text` and `Text.rich` put at the root of their paragraph:
/// the default text style of [context], bold when the Bold Text setting is
/// on.
TextStyle rootTextStyle(BuildContext context) {
  final base = DefaultTextStyle.of(context).style;
  return MediaQuery.boldTextOf(context)
      ? base.copyWith(fontWeight: FontWeight.bold)
      : base;
}

/// Width of [span] set on one line as `Text.rich` sets it, at the text scale
/// of [context] and in the default text style it would inherit there.
///
/// The Bold Text setting makes only the inherited style bold, so a span
/// with a font weight of its own keeps it. For `Text(text, style: style)`
/// use [measureTextWidth], where the setting wins over the style.
double measureLineWidth(
  BuildContext context,
  InlineSpan span, {
  TextScaler? textScaler,
}) {
  final painter = _painter(context, span, maxLines: 1, textScaler: textScaler)
    ..layout();
  try {
    return painter.width;
  } finally {
    painter.dispose();
  }
}

/// Width of [text] in [style] set on one line as `Text(text, style: style)`
/// sets it, with the Bold Text setting applied. [textScaler] replaces the
/// scaler of [context] for text that is set with a scaler of its own.
double measureTextWidth(
  BuildContext context,
  String text,
  TextStyle? style, {
  TextScaler? textScaler,
}) => measureLineWidth(
  context,
  _plainSpan(context, text, style),
  textScaler: textScaler,
);

/// Distance from the top of [text] set on one line in [style] to its
/// baseline, as `Text(text, style: style)` sets it.
double measureTextAscent(BuildContext context, String text, TextStyle? style) {
  final painter = _painter(
    context,
    _plainSpan(context, text, style),
    maxLines: 1,
  )..layout();
  try {
    return painter.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  } finally {
    painter.dispose();
  }
}

/// Height of one line of [text] in [style] as `Text(text, style: style)` sets
/// it, at the text scale of [context] or of [textScaler].
double measureTextHeight(
  BuildContext context,
  String text,
  TextStyle? style, {
  TextScaler? textScaler,
}) {
  final painter = _painter(
    context,
    _plainSpan(context, text, style),
    maxLines: 1,
    textScaler: textScaler,
  )..layout();
  try {
    return painter.height;
  } finally {
    painter.dispose();
  }
}

/// Height of [text] in [style] as `Text(text, style: style)` sets it over as
/// many lines as [maxWidth] needs.
double measureWrappedTextHeight(
  BuildContext context,
  String text,
  TextStyle? style, {
  required double maxWidth,
}) {
  final painter = TextPainter(
    text: TextSpan(
      style: rootTextStyle(context),
      children: [_plainSpan(context, text, style)],
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout(maxWidth: maxWidth);
  try {
    return painter.height;
  } finally {
    painter.dispose();
  }
}

/// Width of the longest word of [text] in [style], as `Text` sets it.
double measureWidestWord(BuildContext context, String text, TextStyle? style) =>
    text
        .split(' ')
        .fold(
          0,
          (width, word) =>
              math.max(width, measureTextWidth(context, word, style)),
        );

/// Whether [text] set in [style] fits [maxWidth] by [maxHeight] in at most
/// [maxLines] lines without breaking inside a word.
///
/// A word wider than [maxWidth] fails, which `maxLines` and an ellipsis
/// alone cannot prevent: the text breaks it across lines. [textScaler]
/// replaces the scaler of [context].
bool textFitsWholeWords(
  BuildContext context,
  String text,
  TextStyle? style, {
  required double maxWidth,
  double maxHeight = double.infinity,
  int maxLines = 1,
  TextScaler? textScaler,
}) {
  final whole = _painter(
    context,
    _plainSpan(context, text, style),
    maxLines: maxLines,
    textScaler: textScaler,
  )..layout(maxWidth: maxWidth);
  try {
    if (whole.didExceedMaxLines || whole.height > maxHeight) return false;
    // A word that does not fit [maxWidth] breaks across lines, which the
    // line count above does not show when lines are left over.
    for (final word in text.split(' ')) {
      if (measureTextWidth(context, word, style, textScaler: textScaler) >
          maxWidth) {
        return false;
      }
    }
    return true;
  } finally {
    whole.dispose();
  }
}

/// Tells how wide and how high a text is in one line, in the given style and
/// at [textScaler], else at the text size of the phone, and in bold when the
/// phone draws text bold. Call the returned `dispose` when done.
({
  double Function(String text) width,
  double Function(String text) height,
  VoidCallback dispose,
})
lineMeasure(BuildContext context, TextStyle? style, {TextScaler? textScaler}) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: textScaler ?? MediaQuery.textScalerOf(context),
    maxLines: 1,
  );
  var full = DefaultTextStyle.of(context).style.merge(style);
  if (MediaQuery.boldTextOf(context)) {
    full = full.copyWith(fontWeight: FontWeight.bold);
  }
  void layOut(String text) => painter
    ..text = TextSpan(text: text, style: full)
    ..layout();
  return (
    width: (text) {
      layOut(text);
      return painter.width;
    },
    height: (text) {
      layOut(text);
      return painter.height;
    },
    dispose: painter.dispose,
  );
}

/// The span of `Text(text, style: style)`: the Bold Text setting is merged
/// into [style] and wins over its font weight.
TextSpan _plainSpan(BuildContext context, String text, TextStyle? style) =>
    TextSpan(
      text: text,
      style: MediaQuery.boldTextOf(context)
          ? style?.copyWith(fontWeight: FontWeight.bold)
          : style,
    );

TextPainter _painter(
  BuildContext context,
  InlineSpan span, {
  required int maxLines,
  TextScaler? textScaler,
}) {
  return TextPainter(
    text: TextSpan(style: rootTextStyle(context), children: [span]),
    textDirection: Directionality.of(context),
    textScaler: textScaler ?? MediaQuery.textScalerOf(context),
    maxLines: maxLines,
  );
}
