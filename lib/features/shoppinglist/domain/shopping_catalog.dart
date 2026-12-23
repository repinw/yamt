import 'package:yamt/features/shoppinglist/domain/shopping_catalog_data.dart';

/// The products the app knows in the language with [languageCode], German
/// for every language but English, the more common ones of a kind first.
/// Of two names that differ only in a short ending ("Banane", "Bananen") the
/// first one stays.
List<String> shoppingCatalogIn(String languageCode) =>
    _catalogOf(languageCode).names;

/// The catalog name for [name]: the one that stays when [name] is a short
/// ending of it ("Zwiebel" is "Zwiebeln"), else [name] itself, trimmed.
String shoppingCatalogNameOf(String name) {
  final key = shoppingCatalogKey(name);
  for (final language in const ['de', 'en']) {
    final kept = _catalogOf(language).keptNames[key];
    if (kept != null) return kept;
  }
  return name.trim();
}

typedef _Catalog = ({List<String> names, Map<String, String> keptNames});

final _byLanguage = <String, _Catalog>{};

_Catalog _catalogOf(String languageCode) =>
    _byLanguage[languageCode == 'en' ? 'en' : 'de'] ??= _catalogIn(
      languageCode,
    );

_Catalog _catalogIn(String languageCode) {
  final names = <String>[];
  final keptNames = <String, String>{};
  for (final (:de, :en) in shoppingCatalogGroups) {
    for (final name in languageCode == 'en' ? en : de) {
      final kept = names.where((other) => _sameWord(other, name)).firstOrNull;
      if (kept != null) {
        keptNames[shoppingCatalogKey(name)] = kept;
        continue;
      }
      names.add(name);
    }
  }
  return (names: List.unmodifiable(names), keptNames: keptNames);
}

/// Whether [a] and [b] are one word in singular and plural.
bool _sameWord(String a, String b) {
  final x = shoppingCatalogKey(a);
  final y = shoppingCatalogKey(b);
  final (shorter, longer) = x.length <= y.length ? (x, y) : (y, x);
  return longer.startsWith(shorter) && longer.length - shorter.length <= 2 ||
      _umlautFree(x) == _umlautFree(y);
}

String _umlautFree(String word) =>
    word.replaceAll('ä', 'a').replaceAll('ö', 'o').replaceAll('ü', 'u');

/// [name] in the form the catalog compares: lower case, single spaces.
String shoppingCatalogKey(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
