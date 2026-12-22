import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'manual_product_recent_items_service.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_item_repository_contract.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../support/generic_food_server_examples.dart';

class _Vorrat extends FakeInventoryItemRepository
    implements InventoryItemRecentManualReader {
  new(super.items);

  @override
  bool get supportsLimitedRecentManualReads => true;

  @override
  Future<List<InventoryItem>> readRecentManualItems({
    required int limit,
  }) async => items.where((item) => item.isManuallyAdded).take(limit).toList();
}

/// A plain food eaten on [day] in [amount], as the Vorrat holds it after a
/// restart.
Future<InventoryItem> _eaten(
  String id,
  Map<String, Object?> server, {
  required String name,
  required GenericFoodAmount amount,
  required int day,
}) async {
  final result = genericFoodResult(
    baseItem: InventoryItem.create(
      id: id,
      name: '',
      entryDate: DateTime.utc(2026, 12, day),
      storeName: '',
      quantity: 1,
    ),
    food: await genericFoodFromServer(server),
    name: name,
    amount: amount,
    action: InventoryReceiptManualProductAction.eatNow,
  );
  final eaten = result.item.copyWith(
    lastConsumedAt: DateTime.utc(2026, 12, day, 12),
  );
  return InventoryItem.fromJson(
    jsonDecode(jsonEncode(eaten.toJson())) as Map<String, dynamic>,
  );
}

Future<List<InventoryItem>> _zuletzt(List<InventoryItem> stored) =>
    ManualProductRecentItemsService(_Vorrat(stored)).readRecentItems();

void main() {
  test('GF4: Apfel, Milch and Reis roh eaten once are three rows, last '
      'eaten first', () async {
    final recent = await _zuletzt([
      await _eaten(
        'a',
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(90),
        day: 20,
      ),
      await _eaten(
        'm',
        serverMilch,
        name: 'Milch, 3,5 % Fett',
        amount: const GenericFoodMeasure(200),
        day: 21,
      ),
      await _eaten(
        'r',
        serverReisRoh,
        name: 'Reis, roh',
        amount: const GenericFoodMeasure(100),
        day: 22,
      ),
    ]);

    expect(recent.map((item) => item.name), [
      'Reis, roh',
      'Milch, 3,5 % Fett',
      'Apfel',
    ]);
  });

  test('GF4: Apfel eaten three times on two days, with other amounts, is one '
      'row', () async {
    final recent = await _zuletzt([
      await _eaten(
        'a1',
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(90),
        day: 20,
      ),
      await _eaten(
        'a2',
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(165),
        day: 21,
      ),
      await _eaten(
        'a3',
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(1, 125),
        day: 21,
      ),
    ]);

    expect(recent.where((item) => item.name == 'Apfel'), hasLength(1));
  });

  test('GF4: Apfel eaten once is one row', () async {
    final recent = await _zuletzt([
      await _eaten(
        'a',
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(90),
        day: 20,
      ),
    ]);

    expect(recent.map((item) => item.name), ['Apfel']);
  });

  test('GF4: the row gives the plain food back with unit, portions with '
      'counted and icon, without a request', () async {
    final recent = await _zuletzt([
      await _eaten(
        'a',
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodMeasure(90),
        day: 20,
      ),
      await _eaten(
        'm',
        serverMilch,
        name: 'Milch, 3,5 % Fett',
        amount: const GenericFoodMeasure(200),
        day: 21,
      ),
      await _eaten(
        'r',
        serverReisRoh,
        name: 'Reis, roh',
        amount: const GenericFoodMeasure(100),
        day: 22,
      ),
    ]);

    final byName = {for (final item in recent) item.name: item.asGenericFood!};
    final apfel = byName['Apfel']!;
    expect(apfel.id, 'apfel');
    expect(apfel.name, 'Apfel');
    expect(apfel.icon, 'apfel');
    expect(apfel.unit, InventoryAmountUnit.gram);
    expect(apfel.nutrition.per100Kcal, 58);
    expect(portionSummary(apfel.portions), [
      ('small', '1 Stück, klein', 90.0, true),
      ('medium', '1 Stück, mittel', 125.0, true),
      ('large', '1 Stück, groß', 165.0, true),
    ]);
    final milch = byName['Milch, 3,5 % Fett']!;
    expect(milch.unit, InventoryAmountUnit.milliliter);
    expect(portionSummary(milch.portions), [
      ('glass_small', '1 Glas, klein', 150.0, false),
      ('glass', '1 Glas', 200.0, false),
    ]);
    final reis = byName['Reis, roh']!;
    expect(reis.icon, 'reis');
    expect(portionSummary(reis.portions), [
      ('portion', '1 Portion', 55.0, false),
    ]);
  });

  test('GF4: an item that is no plain food gives no plain food back', () {
    final ordinary = InventoryItem.create(
      id: 'o',
      name: 'Apfel',
      entryDate: DateTime.utc(2026, 12, 20),
      storeName: '',
      quantity: 1,
      brand: 'Vergro',
    );

    expect(ordinary.asGenericFood, isNull);
    expect(ordinary.genericFood, isNull);
  });
}
