import 'package:collection/collection.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_import_reading.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';

/// One product of an import as the user checks it before it goes on the
/// list.
class ShoppingImportRow {
  /// Compares [line] with the [items] of the list. A product that is still to
  /// buy on the list starts unselected.
  factory of(ShoppingImportLine line, List<ShoppingListItem> items) {
    final product = shoppingProductOf(line.name, null);
    final listed = items.where(
      (item) =>
          item.isOpen &&
          shoppingEntryMatches(
            shoppingProductOf(item.normalizedName, null),
            product,
          ),
    );
    final listedQuantity = listed.isEmpty
        ? null
        : listed.map((item) => item.quantity).sum;
    return ShoppingImportRow._(
      line: line,
      listedQuantity: listedQuantity,
      isSelected: listedQuantity == null,
    );
  }

  const new _({
    required this.line,
    required this.listedQuantity,
    required this.isSelected,
  });

  /// The product as read, with the name the user gave it.
  final ShoppingImportLine line;

  /// How many of it are still to buy on the list, or null when it is not on
  /// the list. The import adds its quantity on top.
  final int? listedQuantity;

  /// Whether it goes on the list.
  final bool isSelected;

  ShoppingImportRow _toggled() => ShoppingImportRow._(
    line: line,
    listedQuantity: listedQuantity,
    isSelected: !isSelected,
  );
}

/// The products of an import before they go on the list, and the lines the
/// reader passed over.
class ShoppingImportReview {
  /// Checks every line of [reading] against the [items] of the list.
  factory of(ShoppingImportReading reading, List<ShoppingListItem> items) =>
      ShoppingImportReview._(
        rows: [
          for (final line in reading.lines) ShoppingImportRow.of(line, items),
        ],
        skipped: reading.skipped,
      );

  const new _({required this.rows, required this.skipped});

  /// The products, in the order of the list.
  final List<ShoppingImportRow> rows;

  /// The lines that are not a product, as written.
  final List<String> skipped;

  /// The lines that go on the list.
  List<ShoppingImportLine> get selectedLines => [
    for (final row in rows)
      if (row.isSelected) row.line,
  ];

  /// This review with the row at [index] selected or unselected.
  ShoppingImportReview toggled(int index) =>
      _withRow(index, rows[index]._toggled());

  /// This review with the product at [index] called [name]. The row is
  /// compared with [items] again, as if it had been read so.
  ShoppingImportReview renamed(
    int index,
    String name,
    List<ShoppingListItem> items,
  ) => _withRow(
    index,
    ShoppingImportRow.of(rows[index].line.withName(name.trim()), items),
  );

  ShoppingImportReview _withRow(int index, ShoppingImportRow row) =>
      ShoppingImportReview._(
        rows: [...rows.sublist(0, index), row, ...rows.sublist(index + 1)],
        skipped: skipped,
      );
}
