// K30, K32, K53 (review 2026-12-25): a plus that still looks up its food (the
// barcode of a brand hit in the Vorrat, S37) is not lost: while the lookup
// runs the collection cannot be saved or planned, and saving over the
// controller starts nothing. When the lookup ends, with packs, without or
// with an error, it works again.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_same_food_service.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_food_builders.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';

import '../../acceptance/search_hub_scenario.dart';

const _code = '4000000000017';

ProductSearchRow _hitRow() => productSearchBrandRows(
  [hit('Skyr', brand: 'Milbona', code: _code, nutrition: fullLabel(63))],
  query: 'Skyr',
  milliliterFoods: const {},
).single;

CollectedFood _apfel() => collectedStockFood('apfel|', [
  vorratFood('Apfel'),
], const CollectedMeasure(90, InventoryAmountUnit.gram));

/// A service whose answer the test holds back.
class _HeldService extends Fake implements InventorySameFoodService {
  final answers = <Completer<List<InventoryItem>>>[];

  int get asked => answers.length;

  /// The answer of the first lookup.
  Completer<List<InventoryItem>> get answer => answers.first;

  @override
  Future<List<InventoryItem>> loadPacksWithBarcode(String? barcode) {
    final answer = Completer<List<InventoryItem>>();
    answers.add(answer);
    return answer.future;
  }
}

void main() {
  late _HeldService service;
  late ProviderContainer container;
  late ProductSearchCollectionController controller;

  ProductSearchCollection collection() =>
      container.read(productSearchCollectionControllerProvider);

  setUp(() {
    service = _HeldService();
    container = ProviderContainer(
      overrides: [inventorySameFoodServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);
    container.listen(productSearchCollectionControllerProvider, (_, _) {});
    controller = container.read(
      productSearchCollectionControllerProvider.notifier,
    )..collect(_apfel());
  });

  test('K30: before any lookup the collection can be saved and planned', () {
    expect(collection().canSave, isTrue);
    expect(collection().canPlan, isTrue);
  });

  test('K30: while the lookup of a plus runs it cannot be saved or planned, '
      'and saving starts nothing', () async {
    final lookup = controller.stockPacks(_hitRow());
    await Future<void>.delayed(Duration.zero);

    expect(service.asked, 1, reason: 'the lookup runs');
    expect(collection().canSave, isFalse);
    expect(collection().canPlan, isFalse);
    final saved = <String>[];
    final result = await controller.save((food) async {
      saved.add(food.key);
      return true;
    });
    final planned = await controller.save((food) async {
      saved.add(food.key);
      return true;
    }, asPlan: true);

    expect(result, isNull, reason: 'nothing was started');
    expect(planned, isNull, reason: 'nothing was planned');
    expect(saved, isEmpty);
    expect(collection().foods, hasLength(1), reason: 'the food stays');

    service.answer.complete(const []);
    await lookup;
  });

  test('K30: when the lookup ends, saving works and takes every food that '
      'joined', () async {
    final lookup = controller.stockPacks(_hitRow());
    await Future<void>.delayed(Duration.zero);
    service.answer.complete(const []);
    final packs = await lookup;
    controller.collect(
      collectedStockFood('skyr|', [
        vorratFood('Skyr'),
      ], const CollectedMeasure(150, InventoryAmountUnit.gram)),
    );

    expect(packs, isEmpty);
    expect(collection().canSave, isTrue);
    expect(collection().canPlan, isTrue);
    final saved = <String>[];
    final result = await controller.save((food) async {
      saved.add(food.key);
      return true;
    });

    expect(result, isTrue);
    expect(saved, ['apfel|', 'skyr|'], reason: 'both foods are saved');
  });

  test('K30: when the lookup fails, the button works again and the Vorrat '
      'counts as unread (S58)', () async {
    final lookup = controller.stockPacks(_hitRow());
    await Future<void>.delayed(Duration.zero);
    expect(collection().canSave, isFalse, reason: 'while it runs');
    service.answer.completeError(StateError('Vorrat cannot be read'));

    expect(await lookup, isEmpty);
    expect(collection().canSave, isTrue);
    expect(collection().canPlan, isTrue);
    expect(collection().isStockUnread, isTrue);
  });

  test('K30: two lookups at once: the button works again only when both '
      'ended', () async {
    final first = controller.stockPacks(_hitRow());
    await Future<void>.delayed(Duration.zero);
    final another = controller.stockPacks(_hitRow());
    await Future<void>.delayed(Duration.zero);
    expect(service.asked, 2);

    service.answers[0].complete(const []);
    await first;
    expect(collection().canSave, isFalse, reason: 'one still runs');

    service.answers[1].complete(const []);
    await another;
    expect(collection().canSave, isTrue);
  });
}
