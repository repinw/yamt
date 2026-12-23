// K53: what may be planned, and how a plan save runs.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';

import '../../acceptance/search_hub_scenario.dart';

CollectedFood _newFood(String key, {double grams = 100}) => CollectedFood(
  key: key,
  name: key,
  amount: CollectedMeasure(grams, InventoryAmountUnit.gram),
  source: CollectedNewFood(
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

CollectedFood _ownPack(double grams) => CollectedFood(
  key: 'skyr',
  name: 'Skyr',
  amount: CollectedMeasure(grams, InventoryAmountUnit.gram),
  source: CollectedStockFood([vorratFood('Skyr', left: 100, initial: 500)]),
);

void main() {
  late ProviderContainer container;
  late ProductSearchCollectionController controller;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(productSearchCollectionControllerProvider, (_, _) {});
    controller = container.read(
      productSearchCollectionControllerProvider.notifier,
    );
  });

  ProductSearchCollection state() =>
      container.read(productSearchCollectionControllerProvider);

  group('K53 canPlan', () {
    test('nothing collected: nothing to plan', () {
      expect(state().canPlan, isFalse);
    });

    test('an own pack above its stock may be planned, not saved', () {
      controller.collect(_ownPack(150));
      expect(state().canSave, isFalse, reason: 'the stock limits eating');
      expect(state().canPlan, isTrue, reason: 'a plan takes no stock');
    });

    test('an empty amount may not be planned', () {
      controller
        ..collect(_newFood('apfel'))
        ..collect(_newFood('reis', grams: 0));
      expect(state().canPlan, isFalse);
      controller.changeAmount(
        'reis',
        const CollectedMeasure(160, InventoryAmountUnit.gram),
      );
      expect(state().canPlan, isTrue);
    });
  });

  group('K53 save(asPlan:)', () {
    test(
      'plans an own pack above its stock, each food leaves at once',
      () async {
        controller
          ..collect(_ownPack(150))
          ..collect(_newFood('apfel'));
        final planned = <String>[];

        final result = await controller.save((food) async {
          planned.add(food.key);
          return true;
        }, asPlan: true);

        expect(result, isTrue);
        expect(planned, ['skyr', 'apfel']);
        expect(state().isEmpty, isTrue);
      },
    );

    test(
      'without asPlan the own pack above its stock starts nothing',
      () async {
        controller.collect(_ownPack(150));
        final result = await controller.save((food) async => true);
        expect(result, isNull);
        expect(state().foods, hasLength(1));
      },
    );

    test('an empty amount starts no plan', () async {
      controller.collect(_newFood('apfel', grams: 0));
      expect(await controller.save((food) async => true, asPlan: true), isNull);
      expect(state().foods, hasLength(1));
    });

    test('a failure stops, the rest stays, the retry plans only the rest '
        '(K32)', () async {
      controller
        ..collect(_newFood('apfel'))
        ..collect(_newFood('reis'))
        ..collect(_newFood('brot'));
      var fail = true;
      final written = <String>[];
      Future<bool> save(CollectedFood food) async {
        if (food.key == 'reis' && fail) return false;
        written.add(food.key);
        return true;
      }

      expect(await controller.save(save, asPlan: true), isFalse);
      expect([for (final f in state().foods) f.key], ['reis', 'brot']);
      fail = false;
      expect(await controller.save(save, asPlan: true), isTrue);
      expect(written, ['apfel', 'reis', 'brot']);
    });

    test('while it plans, a second plan starts nothing and nothing can be '
        'planned', () async {
      controller.collect(_newFood('apfel'));
      final gate = Completer<bool>();
      final first = controller.save((food) => gate.future, asPlan: true);
      await Future<void>.delayed(Duration.zero);

      expect(state().isSaving, isTrue);
      expect(state().canPlan, isFalse);
      expect(await controller.save((food) async => true, asPlan: true), isNull);
      gate.complete(true);
      expect(await first, isTrue);
    });
  });
}
