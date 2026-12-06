import 'package:material_ui/material_ui.dart';

/// The first letter of [name] in upper case, or an empty string when [name]
/// has none.
String initialOf(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '';
  return trimmed.characters.first.toUpperCase();
}

/// [word] with its first letter in upper case. The first letter is a whole
/// grapheme, so a letter written with a combining accent keeps one accent.
String capitalizeFirst(String word) {
  if (word.isEmpty) return word;
  final first = word.characters.first;
  return '${first.toUpperCase()}${word.substring(first.length)}';
}
