import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';

import '../../acceptance/search_hub_scenario.dart';

CollectedFood _food(String key, {double grams = 100, CollectedSource? source}) {
  return CollectedFood(
    key: key,
    name: key,
    amount: CollectedMeasure(grams, InventoryAmountUnit.gram),
    source:
        source ??
        CollectedNewFood(
          InventoryReceiptManualProductResult(
            item: InventoryItem.create(
              id: key,
              name: key,
              entryDate: DateTime.utc(2026, 12, 22),
              storeName: 'Aldi',
              quantity: 1,
            ),
            action: InventoryReceiptManualProductAction.eatNow,
          ),
        ),
  );
}

ProviderContainer _container() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container;
}

List<String> _keys(ProviderContainer container) => [
  for (final food
      in container.read(productSearchCollectionControllerProvider).foods)
    food.key,
];

void main() {
  late ProviderContainer container;
  late ProductSearchCollectionController controller;

  setUp(() {
    // The controller is read, never built by hand.
    container = _container()
      ..listen(productSearchCollectionControllerProvider, (_, _) {});
    controller = container.read(
      productSearchCollectionControllerProvider.notifier,
    );
  });

  ProductSearchCollection state() =>
      container.read(productSearchCollectionControllerProvider);

  group('collecting', () {
    test('starts empty and cannot save', () {
      expect(state().isEmpty, isTrue);
      expect(state().canSave, isFalse);
    });

    test('foods stand in the order they were collected', () {
      controller
        ..collect(_food('apfel'))
        ..collect(_food('reis'))
        ..collect(_food('brot'));
      expect(_keys(container), ['apfel', 'reis', 'brot']);
      expect(state().contains('reis'), isTrue);
      expect(state().additions, 3);
    });

    test('a food collected again takes its new amount in place (K29)', () {
      controller
        ..collect(_food('apfel', grams: 90))
        ..collect(_food('reis'))
        ..collect(_food('apfel', grams: 150));
      expect(_keys(container), ['apfel', 'reis']);
      expect(state().foods.first.measure, 150);
    });

    test('removing takes the food out and keeps the rest (K27)', () {
      controller
        ..collect(_food('apfel'))
        ..collect(_food('reis'))
        ..remove('apfel');
      expect(_keys(container), ['reis']);
      expect(state().contains('apfel'), isFalse);
      controller.remove('reis');
      expect(state().isEmpty, isTrue);
    });

    test('a new amount changes only that food (K26)', () {
      controller
        ..collect(_food('apfel', grams: 90))
        ..collect(_food('reis', grams: 160))
        ..changeAmount(
          'apfel',
          const CollectedMeasure(180, InventoryAmountUnit.gram),
        );
      expect(state().foods.map((f) => f.measure), [180, 160]);
    });

    test('day and meal are set apart and kept', () {
      controller
        ..changeWhen(loggedAt: DateTime(2026, 12, 20))
        ..changeWhen(mealType: MealType.dinner);
      expect(state().loggedAt, DateTime(2026, 12, 20));
      expect(state().mealType, MealType.dinner);
    });
  });

  group('when the foods can be saved (K30, S21)', () {
    test('an empty amount blocks the save', () {
      controller
        ..collect(_food('apfel'))
        ..collect(_food('reis', grams: 0));
      expect(state().canSave, isFalse);
      controller.changeAmount(
        'reis',
        const CollectedMeasure(160, InventoryAmountUnit.gram),
      );
      expect(state().canSave, isTrue);
    });

    test('an own pack over what is left blocks the save', () {
      controller.collect(
        _food(
          'skyr',
          grams: 150,
          source: CollectedStockFood([
            vorratFood('Skyr', left: 100, initial: 500),
          ]),
        ),
      );
      expect(state().canSave, isFalse);
      controller.changeAmount(
        'skyr',
        const CollectedMeasure(100, InventoryAmountUnit.gram),
      );
      expect(state().canSave, isTrue);
    });
  });

  group('saving (K30, K32)', () {
    test(
      'saves in the order collected; each saved food leaves at once',
      () async {
        controller
          ..collect(_food('apfel'))
          ..collect(_food('reis'))
          ..collect(_food('brot'));
        final saved = <String>[];
        final restAtSave = <List<String>>[];

        final result = await controller.save((food) async {
          saved.add(food.key);
          restAtSave.add(_keys(container));
          return true;
        });

        expect(result, isTrue);
        expect(saved, ['apfel', 'reis', 'brot']);
        expect(restAtSave.first, ['apfel', 'reis', 'brot']);
        expect(_keys(container), isEmpty);
        expect(state().isSaving, isFalse);
      },
    );

    test('stops at the first failure, the failed food and the rest stay '
        'collected with their amounts', () async {
      controller
        ..collect(_food('apfel', grams: 90))
        ..collect(_food('reis', grams: 160))
        ..collect(_food('brot', grams: 50));
      final tried = <String>[];

      final result = await controller.save((food) async {
        tried.add(food.key);
        return food.key != 'reis';
      });

      expect(result, isFalse);
      expect(tried, ['apfel', 'reis'], reason: 'brot is not tried');
      expect(_keys(container), ['reis', 'brot']);
      expect(state().foods.map((f) => f.measure), [160, 50]);
      expect(state().isSaving, isFalse);
    });

    test('a food that throws counts as failed and the retry saves only the '
        'rest', () async {
      controller
        ..collect(_food('apfel'))
        ..collect(_food('reis'));
      var fail = true;
      final written = <String>[];
      Future<bool> save(CollectedFood food) async {
        if (food.key == 'reis' && fail) throw StateError('write failed');
        written.add(food.key);
        return true;
      }

      expect(await controller.save(save), isFalse);
      expect(_keys(container), ['reis']);
      fail = false;
      expect(await controller.save(save), isTrue);
      expect(written, ['apfel', 'reis'], reason: 'each food once');
      expect(_keys(container), isEmpty);
    });

    test('a second save while one runs does nothing (K32)', () async {
      controller
        ..collect(_food('apfel'))
        ..collect(_food('reis'));
      final gate = Completer<bool>();
      var calls = 0;

      final first = controller.save((food) {
        calls++;
        return gate.future;
      });
      await Future<void>.delayed(Duration.zero);
      expect(state().isSaving, isTrue);
      expect(state().canSave, isFalse);

      final second = await controller.save((food) async {
        calls++;
        return true;
      });
      expect(second, isNull, reason: 'nothing was started');
      expect(calls, 1);

      gate.complete(true);
      expect(await first, isTrue);
      expect(calls, 2, reason: 'apfel and reis once each');
    });

    test('nothing to save, or not ready: nothing is started', () async {
      var calls = 0;
      Future<bool> save(CollectedFood food) async {
        calls++;
        return true;
      }

      expect(await controller.save(save), isNull);
      controller.collect(_food('apfel', grams: 0));
      expect(await controller.save(save), isNull);
      expect(calls, 0);
      expect(_keys(container), ['apfel']);
    });
  });
}
