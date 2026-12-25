import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_calculator.dart';

/// The package math of the eat page, in inventory units.
extension InventoryItemEatAmounts on InventoryItemEatCalculator {
  /// Size of one package: the calculator's package, else the product's
  /// package weight in the stock unit, or null without one.
  int? get packageSize {
    if (packageAmount case final package?) {
      return package;
    }
    final parsed = const InventoryAmountParser().tryParse(
      rawWeight: item.weight,
      quantity: 1,
    );
    return parsed?.unit == inventoryAmountUnit && inventoryAmountScale == 1
        ? parsed!.amount
        : null;
  }
}
