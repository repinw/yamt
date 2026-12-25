import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/application/diary_entry_food_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_serving_suggestion_service.dart';
import 'package:yamt/features/inventory/data/'
    'global_food_serving_suggestion_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';
import 'package:yamt/features/inventory/domain/'
    'global_food_serving_suggestion.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

// The portions of the food of a diary entry or plan: read, saved and deleted
// for the food that the entry's Vorrat item, else its name and brand, tell
// (K140, K147).

class _Items extends Mock implements InventoryItemRepository {}

class _Servings implements GlobalFoodServingSuggestionRepository {
  final saved = <({String fingerprint, double amount, String label})>[];
  final deleted = <({String fingerprint, String label})>[];
  final read = <String>[];
  ({String? globalId, ConsumedUnit unit, DateTime at})? lastSave;
  Object? failure;
  List<ServingSizeSuggestion> own = const [];

  @override
  Future<List<ServingSizeSuggestion>> readOwnPortions({
    required String foodFingerprint,
  }) async {
    if (failure != null) throw failure!;
    read.add(foodFingerprint);
    return own;
  }

  @override
  Future<void> saveOwnPortion({
    required String foodFingerprint,
    required double amount,
    required ConsumedUnit unit,
    required String label,
    required DateTime savedAt,
    String? globalFoodItemId,
  }) async {
    if (failure != null) throw failure!;
    saved.add((fingerprint: foodFingerprint, amount: amount, label: label));
    lastSave = (globalId: globalFoodItemId, unit: unit, at: savedAt);
  }

  @override
  Future<void> deleteOwnPortion({
    required String foodFingerprint,
    required String label,
  }) async {
    if (failure != null) throw failure!;
    deleted.add((fingerprint: foodFingerprint, label: label));
  }

  @override
  Future<GlobalFoodServingSuggestionSet> readSuggestions({
    required String foodFingerprint,
    String? globalFoodItemId,
    int limit = 5,
  }) async => const GlobalFoodServingSuggestionSet.empty();

  @override
  Future<void> recordSelection({
    required String foodFingerprint,
    required double amount,
    required double totalAmount,
    required ConsumedUnit unit,
    required DateTime selectedAt,
    String? globalFoodItemId,
    String? label,
    bool share = true,
  }) async {}
}

final _now = DateTime(2026, 12, 12, 12);

CalorieEntry _entry({String? sourceItemId, String? brand = 'Kölln'}) =>
    CalorieEntry.create(
      id: 'e1',
      userId: 'user-1',
      name: 'Haferflocken',
      brand: brand,
      mealType: MealType.breakfast,
      consumedAmount: 60,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 372,
      per100Protein: 13,
      per100Carbs: 59,
      per100Fat: 7,
      loggedAt: _now,
      createdAt: _now,
      updatedAt: _now,
      sourceInventoryItemId: sourceItemId,
    );

InventoryItem _item(String id, {String name = 'Hafer Bio', String? globalId}) =>
    InventoryItem.create(
      id: id,
      name: name,
      entryDate: DateTime(2026, 11),
      storeName: 'Aldi',
      quantity: 1,
      initialAmount: 500,
      currentAmount: 500,
      amountUnit: InventoryAmountUnit.gram,
      globalFoodItemId: globalId,
    );

void main() {
  late _Items items;
  late _Servings servings;
  late DiaryEntryFoodService service;

  setUp(() {
    items = _Items();
    servings = _Servings();
    service = DiaryEntryFoodService(
      items: items,
      servings: InventoryServingSuggestionService(servings),
      now: () => _now,
    );
  });

  group('readItem', () {
    test('finds the Vorrat item the entry came from', () async {
      when(() => items.readAllForChange())
          .thenAnswer((_) async => [_item('other'), _item('hafer')]);

      final item = await service.readItem(_entry(sourceItemId: 'hafer'));

      expect(item?.id, 'hafer');
    });

    test('is null when the item is gone', () async {
      when(() => items.readAllForChange())
          .thenAnswer((_) async => [_item('other')]);

      expect(await service.readItem(_entry(sourceItemId: 'hafer')), isNull);
    });

    test('is null, and reads nothing, for an entry from no item', () async {
      expect(await service.readItem(_entry()), isNull);
      expect(await service.readItem(_entry(sourceItemId: '  ')), isNull);
      verifyNever(() => items.readAllForChange());
    });

    test('a failed read reaches the caller', () async {
      when(() => items.readAllForChange()).thenThrow(StateError('offline'));

      expect(
        service.readItem(_entry(sourceItemId: 'hafer')),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('the food is told by the item, else by the entry', () {
    test('with an item: the fingerprint of the item', () async {
      final item = _item('hafer', globalId: 'off-hafer');
      await service.readOwnPortions(entry: _entry(), item: item);
      await service.savePortion(
        entry: _entry(),
        item: item,
        label: 'Schüssel',
        amount: 250,
      );
      await service.deletePortion(
        entry: _entry(),
        item: item,
        label: 'Schüssel',
      );

      expect(servings.read.single, item.resolvedFoodFingerprint);
      expect(servings.saved.single.fingerprint, item.resolvedFoodFingerprint);
      expect(servings.deleted.single.fingerprint, item.resolvedFoodFingerprint);
      expect(servings.lastSave?.globalId, 'off-hafer');
    });

    test('without an item: the name and brand of the entry', () async {
      final fingerprint = computeFoodFingerprint(
        name: 'Haferflocken',
        brand: 'Kölln',
      );
      await service.readOwnPortions(entry: _entry(), item: null);
      await service.savePortion(
        entry: _entry(),
        item: null,
        label: 'Schüssel',
        amount: 250,
      );
      await service.deletePortion(
        entry: _entry(),
        item: null,
        label: 'Schüssel',
      );

      expect(servings.read.single, fingerprint);
      expect(servings.saved.single.fingerprint, fingerprint);
      expect(servings.deleted.single.fingerprint, fingerprint);
      expect(servings.lastSave?.globalId, isNull);
    });
  });

  test('readOwnPortions hands on what the user named', () async {
    servings.own = const [
      ServingSizeSuggestion(
        amount: 250,
        unit: ConsumedUnit.grams,
        label: 'Schüssel',
      ),
    ];

    final portions = await service.readOwnPortions(entry: _entry(), item: null);

    expect(portions.single.label, 'Schüssel');
  });

  test('savePortion saves the label and amount in the unit of the entry, '
      'at the time of now', () async {
    await service.savePortion(
      entry: _entry(),
      item: null,
      label: 'Schüssel',
      amount: 250,
    );

    expect(servings.saved.single.label, 'Schüssel');
    expect(servings.saved.single.amount, 250);
    expect(servings.lastSave?.unit, ConsumedUnit.grams);
    expect(servings.lastSave?.at, _now);
  });

  test('a failure of read, save or delete reaches the caller', () async {
    servings.failure = StateError('no connection');

    expect(
      service.readOwnPortions(entry: _entry(), item: null),
      throwsA(isA<StateError>()),
    );
    expect(
      service.savePortion(
        entry: _entry(),
        item: null,
        label: 'Schüssel',
        amount: 250,
      ),
      throwsA(isA<StateError>()),
    );
    expect(
      service.deletePortion(entry: _entry(), item: null, label: 'Schüssel'),
      throwsA(isA<StateError>()),
    );
  });
}
