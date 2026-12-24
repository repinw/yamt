import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/domain/cook_food_words.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// The one line of [lines] whose food is called [name]: what the line names
/// without its amount and measure is the same words, not case sensitive
/// ("Salz" for "1 Prise Salz", not for "Meersalz" or "Salz, Pfeffer"). A line
/// with a swap in [swaps] (`CookRun.swaps`) is called by it, and by its old
/// food only while no line has that ([cookLinesSwappedFrom]). `null` when none
/// or several are.
CookRunLine? cookLineNamed(
  String name,
  Iterable<CookRunLine> lines, {
  Map<String, String> swaps = const {},
}) {
  final wanted = name.toLowerCase();
  List<CookRunLine> called(String? Function(CookRunLine line) nameOf) => [
    for (final line in lines)
      if (nameOf(line)?.toLowerCase() == wanted) line,
  ];
  var named = called((line) => swaps[line.id] ?? _wholeName(line.text));
  if (named.isEmpty) {
    final old = cookLinesSwappedFrom(name, lines, swaps);
    named = called(
      (line) => old.contains(line.id) ? _wholeName(line.text) : null,
    );
  }
  return named.length == 1 ? named.single : null;
}

/// The ids of the lines of [lines] that [name] means by the food their own
/// text names, though [swaps] gave them another one: [name] is whole words of
/// that old food, and no line of [lines] has them in its name now.
Set<String> cookLinesSwappedFrom(
  String name,
  Iterable<CookRunLine> lines,
  Map<String, String> swaps,
) {
  final said = cookFoodWords(name);
  bool has(String food) => said.every(cookFoodWords(food).toSet().contains);
  if (said.isEmpty ||
      lines.any((line) => has(swaps[line.id] ?? _wholeName(line.text)))) {
    return const {};
  }
  return {
    for (final line in lines)
      if (swaps.containsKey(line.id) && has(_wholeName(line.text))) line.id,
  };
}

// All [text] names, without its amount and measure.
String _wholeName(String text) {
  final read = readCookLineText(const TemplateIngredientParser(), text);
  if (read != null) return read.name;
  final food = cookTextForMatch(text);
  return cookTextMeasure(food)?.food ?? food;
}
