import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_product_matcher.dart';

/// Aggregated purchase and stock facts for one product.
class InventoryReplenishment {
  /// Creates replenishment facts.
  const new({
    required this.name,
    required this.brand,
    required this.purchaseCount,
    required this.isLowStock,
    required this.isOutOfStock,
    required this.latest,
    required this.stockedLast,
  });

  /// Product name.
  final String name;

  /// The brand of the food; null when its packs have several brands or none.
  final String? brand;

  /// Distinct receipts within the history window.
  final int purchaseCount;

  /// At most a quarter of one pack remains across all batches.
  final bool isLowStock;

  /// Whether no stock remains across any batch.
  final bool isOutOfStock;

  /// Most recent purchase or consumption.
  final DateTime latest;

  /// The pack of the food that was stocked last, used up or not. A food with
  /// several packs of different images shows this pack's image (a placeholder
  /// rule, K89).
  final InventoryItem stockedLast;
}

/// Evaluates stock across all batches and purchases from the last 180 days.
/// A food is one product whatever the brand of its packs: its packs, its
/// receipts and its purchases add up. A food counts as used up only when no
/// pack of any brand is left (K76: this rule is the coordinator's proposal,
/// not yet confirmed by the user).
List<InventoryReplenishment> inventoryReplenishment(
  List<InventoryItem> items,
  DateTime now,
) {
  final groups = _groupProducts(items, now);
  final results =
      groups
          .map((group) => _summarize(group, now))
          .where((item) => item.isLowStock || item.purchaseCount >= 2)
          .toList()
        ..sort(_compare);
  return results;
}

/// Whether the food of [item] is low in [items]: the same rule as the
/// suggestion "Fast leer", at most a quarter of one pack across all packs of
/// the food of any brand, and also when nothing of it is left. An item that
/// never was stock ([InventoryItem.neverStocked]) is not low.
bool isInventoryFoodLow(
  List<InventoryItem> items,
  InventoryItem item,
  DateTime now,
) => inventoryShortage(items, item, now) != null;

/// How little of a food is left.
enum InventoryShortage {
  /// At most a quarter of one pack.
  runningLow,

  /// Nothing of any pack.
  empty,
}

/// How little of the food of [item] is left in [items], or null while it is
/// not low ([isInventoryFoodLow]).
InventoryShortage? inventoryShortage(
  List<InventoryItem> items,
  InventoryItem item,
  DateTime now,
) {
  if (item.neverStocked) return null;
  final group = _groupProducts(
    items,
    now,
  ).where((group) => _matchesGroup(group, item)).firstOrNull;
  if (group == null) return InventoryShortage.empty;
  final facts = _summarize(group, now);
  if (!facts.isLowStock) return null;
  return facts.isOutOfStock
      ? InventoryShortage.empty
      : InventoryShortage.runningLow;
}

List<List<InventoryItem>> _groupProducts(
  List<InventoryItem> items,
  DateTime now,
) {
  final groups = <List<InventoryItem>>[];
  for (final item in items) {
    if (!_canSuggest(item, now)) continue;
    _addToMatchingGroups(groups, item);
  }
  return groups;
}

bool _canSuggest(InventoryItem item, DateTime now) =>
    !item.neverStocked &&
    !item.isReviewOnly &&
    item.name.trim().isNotEmpty &&
    !item.entryDate.isAfter(now);

void _addToMatchingGroups(
  List<List<InventoryItem>> groups,
  InventoryItem item,
) {
  final matches = groups.where((group) => _matchesGroup(group, item)).toList();
  if (matches.isEmpty) {
    groups.add([item]);
    return;
  }
  matches.first.add(item);
  for (final group in matches.skip(1)) {
    matches.first.addAll(group);
    groups.remove(group);
  }
}

bool _matchesGroup(List<InventoryItem> group, InventoryItem candidate) =>
    group.any((item) => isSameInventoryFood(item, candidate));

/// Whether [a] and [b] are packs of one food, the way the Vorrat groups them
/// for "Fast leer".
bool isSameInventoryFood(InventoryItem a, InventoryItem b) =>
    InventoryProductMatcher.matches(a.name, b.name);

/// The brand that all of [items] share, else null.
String? _commonBrand(List<InventoryItem> items) {
  final brands = {for (final item in items) item.brand?.trim().toLowerCase()};
  return brands.length == 1 ? items.first.brand : null;
}

InventoryReplenishment _summarize(List<InventoryItem> items, DateTime now) {
  items.sort((a, b) => b.entryDate.compareTo(a.entryDate));
  final latest = items
      .map((item) => item.lastConsumedAt ?? item.entryDate)
      .reduce((a, b) => a.isAfter(b) ? a : b);
  final packs = items.fold<double>(
    0,
    (sum, item) => sum + _remainingPacks(item),
  );
  return InventoryReplenishment(
    name: items.first.name.trim(),
    brand: _commonBrand(items),
    purchaseCount: _receipts(items, now).length,
    isLowStock:
        packs <= 0.25 &&
        !latest.isBefore(now.subtract(const Duration(days: 60))),
    isOutOfStock: packs == 0,
    latest: latest,
    stockedLast: items.first,
  );
}

Set<String> _receipts(List<InventoryItem> items, DateTime now) => items
    .where(
      (item) =>
          (item.receiptId?.trim().isNotEmpty ?? false) &&
          !(item.receiptDate ?? item.entryDate).isAfter(now) &&
          !(item.receiptDate ?? item.entryDate).isBefore(
            now.subtract(const Duration(days: 180)),
          ),
    )
    .map((item) => item.receiptId!)
    .toSet();

double _remainingPacks(InventoryItem item) {
  if (item.usesAmountProgress) {
    return (item.currentAmount /
            item.initialAmount *
            item.effectiveInitialQuantity)
        .clamp(0, double.infinity);
  }
  return item.quantity.clamp(0, double.infinity).toDouble();
}

int _compare(InventoryReplenishment a, InventoryReplenishment b) {
  if (a.isLowStock != b.isLowStock) return a.isLowStock ? -1 : 1;
  final frequency = b.purchaseCount.compareTo(a.purchaseCount);
  if (frequency != 0) return frequency;
  final recency = b.latest.compareTo(a.latest);
  return recency != 0 ? recency : a.name.compareTo(b.name);
}
