import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/application/shopping_suggestions.dart';
import 'package:yamt/features/shoppinglist/data/shopping_list_repository.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_line_split.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

part 'shopping_list_names_service.g.dart';

/// Puts products on the shopping list by name for later features.
class ShoppingListNamesService {
  /// Creates the service that writes through the shopping list repository.
  const new(this._repository);

  final ShoppingListRepository _repository;

  static const _addition = ShoppingListAddition();
  static const _uuid = Uuid();

  /// The products on the list now, read fresh, so it works also when no
  /// page shows the list.
  Future<Set<ShoppingListItemMatchKey>> listedKeys() async =>
      computeActiveShoppingListItemKeys(await _repository.readAll());

  /// Whether the product [name] of [brand] is on the household list and
  /// still to buy. An entry without a brand covers every brand of its name.
  Future<bool> isListed(String name, String? brand) async =>
      isSuggestionAlreadyListed([
        for (final item in await _repository.readAll())
          if (!item.isPrivate) item,
      ], ShoppingSuggestion(name: name, brand: brand));

  /// Puts one of the product called [name] on the list, as it is written.
  /// Joins an entry of the same name and brand that is still to buy. Throws
  /// when the list cannot be read or written.
  Future<void> add(String name, {String? brand}) async {
    final input = _addition.parseAddItemInput(
      name: name,
      brand: brand,
      quantity: 1,
      estimatedUnitPrice: 0,
    );
    if (input == null) return;
    final saved = await _repository.saveAll(
      _addition.mergeAddedItem(
        previousItems: await _repository.readAll(),
        input: input,
        generatedId: _uuid.v4(),
      ),
    );
    if (!saved) {
      throw StateError('The shopping list could not be saved.');
    }
  }

  /// Adds the [names] in one write for [source], the cook run or meal that
  /// asks (none: nothing counts as asked before), each as the catalog calls
  /// it ([shoppingCatalogNameOf]). A recipe line like "1 mittlere Zwiebel"
  /// goes on as "Zwiebeln" with the amount as its note, "2 Zwiebeln" as two
  /// ([splitShoppingLine]). The line joins an entry of the same name that is
  /// still to buy: its quantity goes on top and its note grows, so two
  /// recipes add up. A line is left out when
  /// [source] put it on the list already, so asking twice does not double it,
  /// and when it has no note and its name is listed. Throws when the list
  /// cannot be read or written, so a failed read never replaces the list.
  Future<void> addMissing(Iterable<String> names, {String? source}) async {
    final items = await _repository.readAll();
    final open = {
      for (final item in items)
        if (item.isOpen && !item.isPrivate) item.normalizedName: item,
    };
    final inputs = [
      for (final line in names.map(splitShoppingLine))
        ?_input(line, open, source),
    ];
    if (inputs.isEmpty) {
      return;
    }
    final saved = await _repository.saveAll(
      inputs.fold<List<ShoppingListItem>>(
        items,
        (list, input) => _addition.mergeAddedItem(
          previousItems: list,
          input: input,
          generatedId: _uuid.v4(),
        ),
      ),
    );
    if (!saved) {
      throw StateError('The shopping list could not be saved.');
    }
  }

  ShoppingListAddInput? _input(
    ShoppingLineSplit line,
    Map<String, ShoppingListItem> open,
    String? source,
  ) {
    final name = shoppingCatalogNameOf(line.name);
    final listed = open[name.toLowerCase()];
    final note = line.note;
    if (listed != null && (note == null || listed.sources.contains(source))) {
      return null;
    }
    return _addition.parseAddItemInput(
      name: name,
      note: note,
      quantity: line.quantity,
      estimatedUnitPrice: 0,
      source: source,
    );
  }
}

/// The service on the household's shopping list.
@riverpod
ShoppingListNamesService shoppingListNamesService(Ref ref) =>
    ShoppingListNamesService(ref.watch(shoppingListRepositoryProvider));
