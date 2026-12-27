import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/german_hyphenation_patterns.dart';
import 'package:yamt/core/utils/syllable_splitter.dart';
import 'package:yamt/core/utils/text_measure.dart';

/// The one splitter of the app, with the German break patterns.
final germanSyllables = SyllableSplitter(germanHyphenationPatterns);

/// The lines of the names wrapped last: a list draws the same names again at
/// every change, and each wrap lays text out several times.
final _wrapped =
    <
      (String, double, bool, TextStyle, TextScaler, bool, TextDirection),
      List<String>
    >{};
const _wrappedMost = 1000;

/// The lines of [name] in [width] as [SyllableSplitter.linesOf] wraps them,
/// measured as `Text(name, style: style)` sets text in [context].
List<String> syllableLines(
  BuildContext context,
  String name, {
  required double width,
  required TextStyle? style,
  bool allLines = false,
}) {
  final key = (
    name,
    width,
    allLines,
    DefaultTextStyle.of(context).style.merge(style),
    MediaQuery.textScalerOf(context),
    MediaQuery.boldTextOf(context),
    Directionality.of(context),
  );
  if (_wrapped.length >= _wrappedMost) _wrapped.clear();
  return _wrapped[key] ??= () {
    final measure = lineMeasure(context, style);
    final lines = germanSyllables.linesOf(
      name,
      width: width,
      measure: measure.width,
      allLines: allLines,
    );
    measure.dispose();
    return lines;
  }();
}
