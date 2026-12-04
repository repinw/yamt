/// A semicolon, or a comma that does not stand between two digits ("0,5").
final _separator = RegExp('[;]|(?<![0-9]),|,(?![0-9])');

/// The ingredient lines that the typed [text] holds: it splits at every
/// semicolon and at every comma except one between two digits, which is a
/// decimal comma ("0,5 l Milch"). Each line is trimmed; empty ones are left
/// out. No word decides anything.
List<String> splitIngredientInput(String text) => [
  for (final part in text.split(_separator))
    if (part.trim().isNotEmpty) part.trim(),
];
