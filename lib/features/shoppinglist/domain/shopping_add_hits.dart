import 'package:collection/collection.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_planned_meal.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

/// Most catalog products the tray offers for one query.
const shoppingAddCatalogHitLimit = 6;

/// A known product that matches what the user typed.
class ShoppingAddHit {
  /// Creates a hit.
  const new({
    required this.name,
    this.brand,
    this.isSaved = false,
    this.plannedFor,
    this.stock,
  });

  /// Product name.
  final String name;

  /// Optional brand.
  final String? brand;

  /// A favorite or a product with a schedule; those hits lead.
  final bool isSaved;

  /// The planned meal a suggestion is for, kept on the entry it adds.
  final ShoppingPlannedMeal? plannedFor;

  /// The Vorrat item a suggestion comes from, kept on the entry it adds.
  final ShoppingStockLink? stock;

  /// Identifies the product, whatever its spelling.
  String get key =>
      '${name.trim().toLowerCase()}|${brand?.trim().toLowerCase() ?? ''}';
}

/// The known products whose name matches [query]: saved products, the
/// suggestions, the entries ticked off, and up to
/// [shoppingAddCatalogHitLimit] products of [catalog] whose name no other hit
/// has. A name matches at its start, at the start of
/// a word, or, from three letters on, inside a word ("milch" in
/// "Vollmilch"); the better match comes first, saved products lead each
/// part, and shorter names come before longer ones, so "mi" offers "Milch"
/// before "Mini Mix". Products that are on the list and still to buy stay
/// out, whatever their brand. A
/// word of four letters or more is also read with one typo ("Mlich" offers
/// "Milch"); those hits come after the others. An empty [query] offers the
/// saved products, the suggestions and the ticked entries.
List<ShoppingAddHit> shoppingAddHits(
  String query, {
  required List<ShoppingListItem> items,
  required List<ShoppingSuggestion> suggestions,
  List<String> catalog = const [],
}) {
  final needle = query.trim().toLowerCase();
  final hits = <String, ShoppingAddHit>{};
  final listed = <ShoppingProduct>[];
  for (final item in items) {
    final hit = ShoppingAddHit(
      name: item.name,
      brand: item.brand,
      isSaved: true,
    );
    if (item.isOpen) {
      listed.add(shoppingProductOf(item.name, item.brand));
    } else if (item.isSaved) {
      hits[hit.key] = hit;
    }
  }
  bool isListed(ShoppingAddHit hit) {
    final product = shoppingProductOf(hit.name, hit.brand);
    return listed.any((entry) => shoppingEntryMatches(entry, product));
  }

  for (final suggestion in suggestions) {
    final hit = ShoppingAddHit(
      name: suggestion.name,
      brand: suggestion.brand,
      plannedFor: suggestion.plannedFor,
      stock: suggestion.stock,
    );
    hits.putIfAbsent(hit.key, () => hit);
  }
  // After the suggestions: of one product, the one that knows the stock stays.
  for (final item in items) {
    if (!item.isInCart) continue;
    final hit = ShoppingAddHit(
      name: item.name,
      brand: item.brand,
      stock: item.stock,
    );
    hits.putIfAbsent(hit.key, () => hit);
  }
  var catalogHits = 0;
  if (needle.isNotEmpty) {
    for (final known in catalog) {
      if (catalogHits == shoppingAddCatalogHitLimit) break;
      if (_matchOf(known, needle) == null) continue;
      final hit = ShoppingAddHit(name: known);
      final name = shoppingCatalogKey(known);
      if (hits.values.any((other) => shoppingCatalogKey(other.name) == name)) {
        continue;
      }
      hits[hit.key] = hit;
      catalogHits++;
    }
  }
  final matching = [
    for (final hit in hits.values)
      if (!isListed(hit) && _matchOf(hit.name, needle) != null) hit,
  ];
  if (needle.isEmpty) return matching;
  int rank(ShoppingAddHit hit) =>
      _matchOf(hit.name, needle)!.index * 2 + (hit.isSaved ? 0 : 1);
  // A stable sort keeps the order of equal hits.
  mergeSort(
    matching,
    compare: (a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : a.name.length.compareTo(b.name.length);
    },
  );
  final found = {for (final hit in matching) shoppingCatalogKey(hit.name)};
  return [
    ...matching,
    ..._typoHits(
      needle,
      [
        ...hits.values,
        for (final name in catalog) ShoppingAddHit(name: name),
      ].where(
        // A name that matches as typed is no typo hit, also one the catalog
        // limit left out.
        (hit) =>
            _matchOf(hit.name, needle) == null &&
            !isListed(hit) &&
            !found.contains(shoppingCatalogKey(hit.name)),
      ),
    ),
  ];
}

/// Shortest typed word that is read with a typo; a shorter one would match
/// almost anything.
const _typoMinLength = 4;

/// The [candidates] that [needle] matches with at most one typo per word
/// ("Mlich" for "Milch", "Banna" for "Bananen"), saved products first, then
/// the shorter names, one per name, at most [shoppingAddCatalogHitLimit].
List<ShoppingAddHit> _typoHits(
  String needle,
  Iterable<ShoppingAddHit> candidates,
) {
  final found = <String, ShoppingAddHit>{};
  for (final hit in candidates) {
    if (!_matchesWithTypos(hit.name, needle)) continue;
    // A saved or suggested product comes before the catalog one of its name.
    found.putIfAbsent(shoppingCatalogKey(hit.name), () => hit);
  }
  int rank(ShoppingAddHit hit) => hit.isSaved ? 0 : 1;
  final ranked = found.values.toList();
  mergeSort(
    ranked,
    compare: (a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : a.name.length.compareTo(b.name.length);
    },
  );
  return ranked.take(shoppingAddCatalogHitLimit).toList(growable: false);
}

/// Whether every word of [needle] is a word of [name] with at most one typo.
/// The last word may still be being typed, so it also matches the start of a
/// word.
bool _matchesWithTypos(String name, String needle) {
  List<String> wordsOf(String text) => [
    for (final word in text.toLowerCase().split(_wordStart))
      if (word.isNotEmpty) word,
  ];
  final words = wordsOf(name);
  final typed = wordsOf(needle);
  return typed.isNotEmpty &&
      typed.indexed.every(
        (entry) => words.any(
          (word) => _matchesWord(
            entry.$2,
            word,
            mayBeStart: entry.$1 == typed.length - 1,
          ),
        ),
      );
}

bool _matchesWord(String typed, String word, {required bool mayBeStart}) {
  if (mayBeStart ? word.startsWith(typed) : word == typed) return true;
  if (typed.length < _typoMinLength) return false;
  if (_isOneTypoApart(typed, word)) return true;
  if (!mayBeStart) return false;
  // The start of the word, as long as the typed text or one letter off.
  return [typed.length - 1, typed.length, typed.length + 1].any(
    (length) =>
        length < word.length &&
        _isOneTypoApart(typed, word.substring(0, length)),
  );
}

/// Whether [a] and [b] differ by one typo at most: one letter changed, missing
/// or too many, or two neighboring letters swapped.
bool _isOneTypoApart(String a, String b) {
  final gap = a.length - b.length;
  if (gap.abs() > 1) return false;
  var at = 0;
  while (at < a.length && at < b.length && a[at] == b[at]) {
    at++;
  }
  if (at == a.length && at == b.length) return true;
  if (gap > 0) return a.substring(at + 1) == b.substring(at);
  if (gap < 0) return a.substring(at) == b.substring(at + 1);
  if (a.substring(at + 1) == b.substring(at + 1)) return true;
  return at + 1 < a.length &&
      a[at] == b[at + 1] &&
      a[at + 1] == b[at] &&
      a.substring(at + 2) == b.substring(at + 2);
}

/// Where the typed text matches a name, the better place first.
enum _Match { nameStart, wordStart, insideWord }

/// Shortest typed text that may match inside a word ("milch" in
/// "Vollmilch"); shorter text matches there by chance ("mi" in "Yunmi").
const _insideWordMinLength = 3;

final _wordStart = RegExp(r'(^|[^\p{L}\p{N}])', unicode: true);

/// How [needle] matches [name], or null when it does not; an empty [needle]
/// matches every name at its start.
_Match? _matchOf(String name, String needle) {
  final lower = name.toLowerCase();
  if (lower.startsWith(needle)) return _Match.nameStart;
  for (final match in _wordStart.allMatches(lower)) {
    if (lower.startsWith(needle, match.end)) return _Match.wordStart;
  }
  return needle.length >= _insideWordMinLength && lower.contains(needle)
      ? _Match.insideWord
      : null;
}
