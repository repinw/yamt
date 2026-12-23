import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';
import 'package:yamt/features/shoppinglist/application/shopping_suggestions.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_line_split.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_recipe_line.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

part 'shopping_list_names_service.g.dart';

/// Puts products on the shopping list by name for later features.
class ShoppingListNamesService {
  /// Creates the service that reads from [_repository] and writes through
  /// [_writer]; [_now] tells when a product was added.
  const new(this._repository, this._writer, {required this._now});

  final ShoppingListRepository _repository;
  final ShoppingListWriter _writer;
  final DateTime Function() _now;

  static const _addition = ShoppingListAddition();
  static const _uuid = Uuid();

  /// The products on the list now, read fresh, so it works also when no
  /// page shows the list.
  Future<Set<String>> listedKeys() async =>
      computeActiveShoppingListItemKeys(await _repository.readAll());

  /// Whether the product [name] is on the household list and still to buy,
  /// in any brand.
  Future<bool> isListed(String name) async => isSuggestionAlreadyListed([
    for (final item in await _repository.readAll())
      if (!item.isPrivate) item,
  ], ShoppingSuggestion(name: name));

  /// Puts one of the product called [name] on the list, as it is written,
  /// tied to the Vorrat item [stock] if it comes from one. Joins an entry of
  /// the same name, whatever its brand. Throws when the list cannot be read
  /// or written.
  Future<void> add(
    String name, {
    String? brand,
    ShoppingStockLink? stock,
  }) async {
    final input = _addition.parseAddItemInput(
      name: name,
      brand: brand,
      stock: stock,
      quantity: 1,
      estimatedUnitPrice: 0,
    );
    if (input == null) return;
    await _writer.edit(
      (stored) => _addition.mergeAddedItem(
        previousItems: stored,
        input: input,
        generatedId: _uuid.v4(),
        now: _now(),
      ),
    );
  }

  /// Adds the [names], lines of plain text, as [addMissingLines] does.
  Future<void> addMissing(
    Iterable<String> names, {
    String? source,
    String? recipe,
    Map<String, ItemIcon> icons = const {},
  }) => addMissingLines(
    [for (final name in names) (text: name, pieces: null)],
    source: source,
    recipe: recipe,
    icons: icons,
  );

  /// Adds the [lines] in one write for [source], the cook run or meal that
  /// asks (none: nothing counts as asked before), and for the recipe with the
  /// name [recipe], each as the catalog calls
  /// it ([shoppingCatalogNameOf]). A line with `pieces`
  /// goes on that many times, its amount in the text as the note:
  /// "1 mittlere Zwiebel" as one "Zwiebeln" with "1 mittlere". Any
  /// other line reads from its text: "2 Zwiebeln" goes on as two, "600 g
  /// Karotten" as one with the note "600 g" ([splitShoppingLine]). The line
  /// joins an entry of the same name that is still to buy: its quantity goes
  /// on top and its note grows, so two recipes add up. A line is left out
  /// when [source] put it on the list already, so asking twice does not
  /// double it; a line without a note raises the quantity of a listed entry
  /// as any other does. A line takes its drawn icon in [icons], by its text,
  /// along (#967); an entry that has one keeps it. Throws when the list cannot
  /// be read or written, so a failed read never replaces the list.
  Future<void> addMissingLines(
    Iterable<ShoppingRecipeLine> lines, {
    String? source,
    String? recipe,
    Map<String, ItemIcon> icons = const {},
  }) async {
    await _writer.edit((items) {
      final open = [
        for (final item in items)
          if (item.isOpen && !item.isPrivate) item,
      ];
      final inputs = [
        for (final line in lines)
          ?_input(line, open, source, recipe, icons[line.text]),
      ];
      if (inputs.isEmpty) return null;
      return _addition.mergeAddedItems(items, inputs, now: _now());
    });
  }

  ShoppingListAddInput? _input(
    ShoppingRecipeLine recipeLine,
    List<ShoppingListItem> open,
    String? source,
    String? recipe,
    ItemIcon? icon,
  ) {
    final line = splitShoppingLine(recipeLine.text);
    final name = shoppingCatalogNameOf(line.name);
    // By name only: this is a skip for lines the same source added, not an
    // "is listed" rule, so it stays outside `shoppingEntryMatches`. Any open
    // entry of the name counts, as the add may have raised another one.
    final asked = open.any(
      (item) =>
          item.normalizedName == name.toLowerCase() &&
          item.sources.contains(source),
    );
    if (asked) return null;
    return _addition.parseAddItemInput(
      name: name,
      note: line.note,
      quantity: recipeLine.pieces ?? line.quantity,
      estimatedUnitPrice: 0,
      source: source,
      recipe: recipe,
      icon: icon,
    );
  }
}

/// The service on the household's shopping list.
@riverpod
ShoppingListNamesService shoppingListNamesService(Ref ref) =>
    ShoppingListNamesService(
      ref.watch(shoppingListRepositoryProvider),
      ref.watch(shoppingListWriterProvider),
      now: ref.watch(clockProvider),
    );
