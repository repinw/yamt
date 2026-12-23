import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// The one line of [lines] whose food is called [name]: what the line names
/// without its amount and measure is the same words, not case sensitive
/// ("Salz" for "1 Prise Salz", not for "Meersalz" or "Salz, Pfeffer").
/// `null` when none or several are.
CookRunLine? cookLineNamed(String name, Iterable<CookRunLine> lines) {
  final wanted = name.toLowerCase();
  final named = [
    for (final line in lines)
      if (_wholeName(line.text).toLowerCase() == wanted) line,
  ];
  return named.length == 1 ? named.single : null;
}

// All [text] names, without its amount and measure.
String _wholeName(String text) {
  final read = readCookLineText(const TemplateIngredientParser(), text);
  if (read != null) return read.name;
  final food = cookTextForMatch(text);
  return cookTextMeasure(food)?.food ?? food;
}
