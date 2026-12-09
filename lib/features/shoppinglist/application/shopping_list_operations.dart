import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';

part 'shopping_list_operations.g.dart';

/// Defines shopping list add item typedef.
typedef ShoppingListAddItem<T> = Future<T> Function({
  required String name,
  String? brand,
  int quantity,
  double estimatedUnitPrice,
  ShoppingStockLink? stock,
});

/// Defines item data needed by shopping-list operations.
typedef ShoppingListSourceItem = ({
  String name,
  String? brand,
  int initialQuantity,
  double unitPrice,
});

/// Active product keys of the household list, for integrations that add
/// shopping entries there.
@riverpod
Set<String> activeShoppingListItemKeys(Ref ref) {
  final items = ref.watch(shoppingListControllerProvider).asData?.value;
  return computeActiveShoppingListItemKeys(items ?? []);
}

/// Whether an external product is already on the list.
@riverpod
bool sourceItemInActiveShoppingList(Ref ref, ShoppingListSourceItem item) =>
    isSourceItemInActiveShoppingList(
      item: item,
      activeItemKeys: ref.watch(activeShoppingListItemKeysProvider),
    );

/// Add source item to shopping list, tied to the Vorrat item [stock] if it
/// comes from one.
Future<T> addSourceItemToShoppingList<T>({
  required ShoppingListSourceItem item,
  required ShoppingListAddItem<T> addItem,
  ShoppingStockLink? stock,
}) {
  final quantity = _normalizeInventoryQuantityForShopping(item.initialQuantity);
  return addItem(
    name: item.name,
    brand: item.brand,
    quantity: quantity,
    estimatedUnitPrice: item.unitPrice,
    stock: stock,
  );
}

int _normalizeInventoryQuantityForShopping(int initialQuantity) {
  return initialQuantity > 0 ? initialQuantity : 1;
}

/// Normalize shopping list value.
String normalizeShoppingListValue(String value) {
  return value.trim().toLowerCase();
}

/// The names of the products still to buy on the household list. Other
/// features add to the household list, so an entry on the private list does
/// not count.
Set<String> computeActiveShoppingListItemKeys(List<ShoppingListItem> items) {
  return items
      .where((item) => item.isOpen && !item.isPrivate)
      .map((item) => normalizeShoppingListValue(item.normalizedName))
      .toSet();
}

/// Is source item in active shopping list: its name is, in any brand.
bool isSourceItemInActiveShoppingList({
  required ShoppingListSourceItem item,
  required Set<String> activeItemKeys,
}) {
  if (normalizeShoppingListValue(item.name).isEmpty) {
    return false;
  }
  final product = shoppingProductOf(item.name, item.brand);
  return activeItemKeys.any(
    (key) => shoppingEntryMatches(shoppingProductOf(key, null), product),
  );
}
