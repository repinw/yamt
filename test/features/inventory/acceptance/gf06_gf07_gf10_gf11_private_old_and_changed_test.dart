import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';

import '../support/generic_food_server_examples.dart';

InventoryItem _base() => InventoryItem.create(
  id: 'item-1',
  name: '',
  entryDate: DateTime.utc(2026, 12, 22),
  storeName: '',
  quantity: 1,
);

Future<InventoryItem> _plainFood(Map<String, Object?> server) async =>
    genericFoodResult(
      baseItem: _base(),
      food: await genericFoodFromServer(server),
      name: 'Apfel',
      amount: const GenericFoodMeasure(90),
      action: InventoryReceiptManualProductAction.addToInventory,
    ).item;

void main() {
  test('GF6: a plain food stays private', () async {
    final item = await _plainFood(serverApfel);

    expect(item.staysPrivate, isTrue);
  });

  test('GF7: a plain food is no AI estimate', () async {
    final item = await _plainFood(serverApfel);

    expect(item.aiEstimated, isFalse);
  });

  test('GF6/GF7: an AI estimate stays private and an ordinary product '
      'does not', () {
    final ordinary = InventoryItem.create(
      id: 'o',
      name: 'Apfel',
      entryDate: DateTime.utc(2026, 12, 22),
      storeName: '',
      quantity: 1,
      brand: 'Vergro',
    );

    expect(ordinary.staysPrivate, isFalse);
    expect(ordinary.copyWith(aiEstimated: true).staysPrivate, isTrue);
  });

  test('GF11: an item saved before this version reads as before and is no '
      'plain food', () {
    final saved = <String, dynamic>{
      'id': 'old-1',
      'global_food_item_id': 'g-1',
      'product_snapshot': {
        'name': 'Apfel',
        'brand': 'Vergro',
        'image_url': 'https://example.com/a.jpg',
        'nutrition': {'quality_status': 'verified', 'per_100_kcal': 52.0},
      },
      'entry_date': DateTime.utc(2026, 11).toIso8601String(),
      'store_name': 'Aldi',
      'quantity': 1,
      'never_stocked': false,
    };

    final item = InventoryItem.fromJson(saved);

    expect(item.genericFood, isNull);
    expect(item.asGenericFood, isNull);
    expect(item.staysPrivate, isFalse);
    expect(item.name, 'Apfel');
    expect(item.brand, 'Vergro');
    expect(item.imageUrl, 'https://example.com/a.jpg');
    expect(item.toJson()['product_snapshot'], isNot(contains('generic_food')));
  });

  test('GF11: an AI estimate saved before is still a KI food', () {
    final saved = <String, dynamic>{
      'id': 'old-2',
      'global_food_item_id': 'g-2',
      'product_snapshot': {'name': 'Teller Nudeln'},
      'entry_date': DateTime.utc(2026, 11).toIso8601String(),
      'store_name': '',
      'quantity': 1,
      'ai_estimated': true,
      'never_stocked': false,
    };

    final item = InventoryItem.fromJson(saved);

    expect(item.aiEstimated, isTrue);
    expect(item.genericFood, isNull);
    expect(item.staysPrivate, isTrue);
  });

  test('GF11: an old food does not turn into a plain food because of its '
      'name', () {
    final sameName = InventoryItem.create(
      id: 'o',
      name: 'Apfel',
      entryDate: DateTime.utc(2026, 11),
      storeName: '',
      quantity: 1,
    );

    final reread = InventoryItem.fromJson(
      jsonDecode(jsonEncode(sameName.toJson())) as Map<String, dynamic>,
    );

    expect(reread.genericFood, isNull);
    expect(reread.staysPrivate, isFalse);
  });

  test('GF10: the item keeps the values it was saved with when the list '
      'changes later', () async {
    final saved = await _plainFood(serverApfel);
    final changedList = <String, Object?>{
      ...serverApfel,
      'nutrition': {
        ...(serverApfel['nutrition']! as Map<String, Object?>),
        'energy_kcal': 60.0,
      },
    };

    final newPick = await _plainFood(changedList);
    final reread = InventoryItem.fromJson(
      jsonDecode(jsonEncode(saved.toJson())) as Map<String, dynamic>,
    );

    expect(reread.nutrition!.per100Kcal, 58);
    expect(newPick.nutrition!.per100Kcal, 60);
  });
}
