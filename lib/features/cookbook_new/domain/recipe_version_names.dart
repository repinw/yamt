/// What saving a new version from a sheet that stays open came to.
enum RecipeVersionSaveResult {
  /// The version is saved.
  saved,

  /// Another version took the name meanwhile.
  nameTaken,

  /// The save was refused.
  failed,
}

/// The name a new version starts with: [label] of the smallest number above
/// the count of [names], the recipe's own versions, that none of them has.
String nextRecipeVersionName(
  List<String> names,
  String Function(int number) label,
) {
  var number = names.length + 1;
  while (recipeVersionNameTaken(label(number), names, reserved: const [])) {
    number++;
  }
  return label(number);
}

/// Whether [name] is one of [names] or of the [reserved] names, whatever the
/// letter case and the spaces around it. [except] is the name of the version
/// that is changed, which does not block itself.
bool recipeVersionNameTaken(
  String name,
  List<String> names, {
  required List<String> reserved,
  String? except,
}) {
  final key = _key(name);
  if (except != null && key == _key(except)) return false;
  return [...names, ...reserved].any((other) => _key(other) == key);
}

String _key(String name) => name.trim().toLowerCase();
