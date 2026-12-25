import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// How the large name in the corner head of an eat page is set: its style,
/// and whether it stands below the picture at full width instead of [beside]
/// it.
///
/// A short name that fits on one line is larger. A word is never split: a
/// name whose longest word does not fit beside the picture gets smaller, and
/// then goes below it.
({TextStyle? style, bool isBelow}) eatCornerNameStyle(
  BuildContext context,
  String name, {
  required double beside,
  required double full,
}) {
  final text = Theme.of(context).textTheme;
  if (textFitsWholeWords(context, name, text.displayMedium, maxWidth: beside)) {
    return (style: text.displayMedium, isBelow: false);
  }
  final sizes = [text.headlineSmall, text.titleLarge];
  bool wholeWords(TextStyle? style, double width) => name
      .split(' ')
      .every((word) => measureTextWidth(context, word, style) <= width);
  for (final style in sizes) {
    if (wholeWords(style, beside)) return (style: style, isBelow: false);
  }
  for (final style in sizes) {
    if (wholeWords(style, full)) return (style: style, isBelow: true);
  }
  // A word longer than the whole line breaks anyway; the smallest size
  // keeps the breaks few.
  return (style: text.titleMedium, isBelow: true);
}
