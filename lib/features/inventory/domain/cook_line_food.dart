import 'dart:math' show max;

import 'package:yamt/features/inventory/domain/ingredient_match_lexicon.dart';
import 'package:yamt/features/inventory/domain/ingredient_match_tokens.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/cook_line_text.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// The food a recipe line names, short: the capitalized words that start its
/// [cookLineFoodName] up to a comma or a small word, else that whole name.
/// "Schwarzer Pfeffer" for "1/2 TL Schwarzer Pfeffer", "Oregano" for "1 TL
/// Oregano getrocknet", "Butter" for "Butter zum Braten", "Salz" for "1 Prise
/// Salz", "rote linsen" for "200 g rote linsen". For the letter tile, the name
/// of free cooking and the Vorrat foods a line names.
String cookLineFood(String text) {
  final words = cookLineFoodName(text).split(',').first.trim().split(' ');
  final lead = words.takeWhile(_capitalized);
  return lead.isEmpty ? words.join(' ') : lead.join(' ');
}

/// The name of the food a line names, for asking which it is and searching
/// it: [cookLineFoodPhrase], and without small words while a capitalized word
/// follows them. "Schwarzer Pfeffer" for "1/2 TL Schwarzer Pfeffer",
/// "Frischkäse" for "100 g Frischkäse (Doppelrahmstufe)", "Zwiebel" for "1
/// mittlere Zwiebel", "rote linsen" for "200 g rote linsen", "flour" for "1
/// cup of flour", "Butter" for "Butter 100 g". [text] trimmed when nothing but
/// an amount and measure words is left ("200 g", "1 Prise").
String cookLineFoodName(String text) {
  var name = _foodPart(text);
  while (true) {
    final words = _withoutMeasure(name);
    if (words.every(_measureWord)) return text.trim();
    final capital = words.indexWhere(_capitalized);
    final next = words.skip(max(0, capital)).join(' ');
    if (next == name) return name;
    name = next;
  }
}

/// The name of the food of [line] in the cooking [run]: its swap
/// (`CookRun.swaps`) if there is one, else [cookLineFoodName] of its text.
String cookRunLineName(CookRun run, CookRunLine line) =>
    run.swapOf(line.id) ?? cookLineFoodName(line.text);

/// The text of [line] in the cooking [run], with its swap in place of the food
/// it names ([cookLineWithFood]).
String cookRunLineText(CookRun run, CookRunLine line) =>
    run.swapOf(line.id) == null
    ? line.text
    : cookLineWithFood(line.text, cookRunLineName(run, line));

/// [text] with [food] in place of the food it names ([cookLineFoodName]):
/// "800 g Chinakohl" for "800 g Spitzkohl". [food] alone when the text does
/// not hold that name as it stands.
String cookLineWithFood(String text, String food) {
  final old = cookLineFoodName(text);
  return text.contains(old) ? text.replaceFirst(old, food) : food;
}

/// The food a line names, as the cook reads it: [cookLineFoodPhrase], empty
/// when nothing but an amount and measure words is left ("200 g"). A recipe
/// line shows its drawn icon or letter for it (#967): "rote Paprika" for "1
/// rote Paprika".
String cookLineShownFood(String text) {
  final words = _withoutMeasure(_foodPart(text));
  if (words.every(_measureWord)) return '';
  final phrase = words.join(' ');
  // An amount the measure words do not cover, as in "ca. 500 g Hack" or "1-2
  // Zwiebeln", stays in front of the food; the short name drops it.
  return _digit.hasMatch(phrase) ? cookLineFoodName(text) : phrase;
}

/// The food of a recipe line as the icon server is asked for it, so that no
/// amount leaves the phone (#967): [cookLineFoodPhrase] without every number
/// and without a unit directly after a number. "Weizenmehl Type" for "500 g
/// Weizenmehl Type 405", "ca. Hackfleisch" for "ca. 500 g Hackfleisch"; empty
/// when no food is left.
String cookLineAskedFood(String text) {
  final kept = <String>[];
  var afterNumber = false;
  for (final word in cookLineFoodPhrase(text).split(' ')) {
    if (_digit.hasMatch(word)) {
      afterNumber = true;
      continue;
    }
    if (!(afterNumber && _unit(word))) kept.add(word);
    afterNumber = false;
  }
  return kept.every(_measureWord) ? '' : kept.join(' ');
}

/// The words of the food a line names, as they stand: [text] without
/// additions in brackets, up to its first comma (an amount or how it is cut,
/// "Öl, 30 g", "Zwiebel, fein gewürfelt"), without an amount at its end
/// ("Butter 100 g", "Mehl 200", "à 400 g"), and without its amount and the
/// measure words before its food (`stripIngredientMatchPrefix`,
/// [cookTextMeasure]) or an "of" after them. "rote Linsen" for "200 g rote
/// Linsen, gewaschen", where [cookLineFoodName] keeps only "Linsen".
String cookLineFoodPhrase(String text) =>
    _withoutMeasure(_foodPart(text)).join(' ');

/// The names the line [text] may mean, the fullest first and each once: all
/// it says beyond amount and measure, comma and brackets included ("Reis,
/// gekocht", "Reis (gekocht)"), its [cookLineFoodPhrase] ("saure Sahne") and
/// last [noun], the food the line asks for. For the plain-food list, which
/// takes the first name it knows (#967).
List<String> cookLineFoodReadings(String text, {required String noun}) {
  final whole = _withoutMeasure(normalizeCookLineText(text).trim())
      .join(' ')
      .replaceFirst(_trailingAmount, '');
  return {whole, cookLineFoodPhrase(text), noun}.toList();
}

String _foodPart(String text) {
  final name = normalizeCookLineText(
    text.replaceAll(_brackets, ' ').split(_partComma).first,
  ).trim();
  final amount = _trailingAmount.firstMatch(name);
  return amount == null || !_letter.hasMatch(name.substring(0, amount.start))
      ? name
      : name.substring(0, amount.start);
}

List<String> _withoutMeasure(String name) =>
    stripIngredientMatchPrefix(
          cookTextMeasure(name)?.food ?? name,
          fallbackIngredientMatchLexicon,
        )
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .skipWhile(_of)
        .toList();

final _brackets = RegExp(r'\([^)]*\)');
final _digit = RegExp(r'[\d¼½¾⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞]');

// An amount at the end of a name, also per pack ("Tomaten à 400 g"), but no
// type number ("Weizenmehl Type 405").
final _trailingAmount = RegExp(
  r'(?<!\btype?\s*)\s+(?:(?:je|à|á)\s*)?(?:\d+/\d+|\d+(?:[.,]\d+)?)\s*'
  r'(?:g|gr|gramm|kg|ml|cl|dl|l)?$',
  caseSensitive: false,
);
final _letter = RegExp('[a-zA-ZäöüÄÖÜß]');

// A comma that is no decimal comma ("1,5 kg").
final _partComma = RegExp(r'(?<!\d),|,(?!\d)');

bool _of(String word) => word.toLowerCase() == 'of';

// Whether [word] names only an amount or a measure, such as "g" or "Prise".
bool _measureWord(String word) => fallbackIngredientMatchLexicon.prefixTokens
    .contains(normalizeIngredientMatchText(word).replaceAll(' ', ''));

// Also a sign such as "%", which holds no letter.
bool _unit(String word) =>
    !_letter.hasMatch(word) ||
    _measureWord(word) ||
    cookTextStartsWithMeasure(word);

bool _capitalized(String word) =>
    word.isNotEmpty && word[0] != word[0].toLowerCase();
