import 'package:material_ui/material_ui.dart';

/// The first letter of [name] in upper case, or an empty string when [name]
/// has none.
String initialOf(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '';
  return trimmed.characters.first.toUpperCase();
}
