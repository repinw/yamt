/// A semicolon, or a comma that does not stand between two digits ("0,5").
final _separator = RegExp('[;]|(?<![0-9]),|,(?![0-9])');

// Brackets with no brackets inside them.
final _bracketed = RegExp(r'\([^()]*\)|\[[^\[\]]*\]');

final _startsWithAmount = RegExp(r'^\s*[0-9¼½¾⅓⅔⅕⅖⅗⅘⅙⅚⅛⅜⅝⅞]');

// A word with a capital first letter and a small one, as a food is written and
// a unit such as "EL" is not.
final _capitalWord = RegExp(r'(?<!\p{L})\p{Lu}[\p{Lu}-]*\p{Ll}', unicode: true);

final _startsSmall = RegExp(r'^\s*\p{Ll}', unicode: true);

/// The ingredient lines that the typed [text] holds: it splits at every
/// semicolon and comma outside brackets. A comma does not split between two
/// digits, which is a decimal comma ("0,5 l Milch"), nor where it adds how the
/// food is: the part before begins with an amount and names its food with a
/// capital letter, and the part after begins with a small letter
/// ("300 g Paprika, rote"). Each line is trimmed; empty ones are left out. No
/// word decides anything.
List<String> splitIngredientInput(String text) {
  // What stands in brackets is blanked out, so nothing there splits or counts.
  var outside = text;
  while (outside.contains(_bracketed)) {
    outside = outside.replaceAllMapped(
      _bracketed,
      (match) => ' ' * match[0]!.length,
    );
  }
  final lines = <String>[];
  var start = 0;
  for (final separator in _separator.allMatches(outside)) {
    final before = outside.substring(start, separator.start);
    final addsToFood =
        separator[0] == ',' &&
        _startsWithAmount.hasMatch(before) &&
        _capitalWord.hasMatch(before) &&
        _startsSmall.hasMatch(outside.substring(separator.end));
    if (addsToFood) continue;
    lines.add(text.substring(start, separator.start));
    start = separator.end;
  }
  lines.add(text.substring(start));
  return [
    for (final line in lines)
      if (line.trim().isNotEmpty) line.trim(),
  ];
}
