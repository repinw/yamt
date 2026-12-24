import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_item_matcher.dart';
import 'package:yamt/features/inventory/application/manual_product_recent_items_service.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart'
    hide InventoryReceiptManualProductAction;
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_item_row/inventory_item_candidate_swap_flow.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate_item.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/scanner/data/adapters/'
    'yamt_receipt_manual_product_picker.dart';
import 'package:yamt/features/scanner/domain/models/product_candidate.dart';

import '../../../inventory/support/generic_food_ways_support.dart';
import '../../../scanner/acceptance/share_harness.dart';

InventoryItem _blank() => InventoryItem.create(
  id: 'item-1',
  name: '',
  entryDate: DateTime.utc(2026, 12, 22),
  storeName: 'Manual',
  quantity: 1,
);

Future<InventoryItem> _plain(
  Map<String, Object?> server,
  String name, {
  double grams = 1000,
}) async => (await plainFoodResult(
  server,
  name: name,
  amount: GenericFoodMeasure(grams),
)).item;

InventoryItem _aiFood() {
  const per100 = GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
    per100Kcal: 160,
    per100SaturatedFat: 1,
    per100Carbs: 25,
    per100Sugar: 2,
    per100Fat: 4,
    per100Protein: 5,
    per100Salt: 1,
  );
  const estimate = FoodEstimate(
    name: 'Teller Nudeln',
    portionGrams: 400,
    kcalLean: 500,
    kcalRich: 900,
    per100: per100,
    ingredients: [],
  );
  final item = InventoryItem.create(
    id: 'ai-1',
    name: 'Teller Nudeln',
    entryDate: DateTime.utc(2026, 12, 22),
    storeName: 'Manual',
    quantity: 1,
    weight: '400 g',
    nutrition: per100,
    aiEstimated: true,
  ).withDerivedAmount();
  return item.copyWith(
    productSnapshot: item.productSnapshot.copyWith(
      aiEstimate: const SavedFoodEstimate(
        estimate: estimate,
        level: FoodEstimateLevel.normal,
        description: '',
      ),
    ),
  );
}

InventoryReceiptManualProductController _controller(
  ProviderContainer container,
  InventoryItem item, {
  bool replacesPlainFood = false,
}) => container.read(
  inventoryReceiptManualProductControllerProvider(
    InventoryReceiptManualProductConfig(
      item: item,
      replacesPlainFood: replacesPlainFood,
    ),
  ).notifier,
);

ProviderContainer _container() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container;
}

OffProductSearchResult get _langkornreis =>
    langkornreisFromSearch().selectedProduct!;

/// The result of the editor as the page hands it over.
InventoryReceiptManualProductResult _result(
  InventoryReceiptManualProductSavePayload payload,
) => InventoryReceiptManualProductResult(
  item: payload.item,
  action: InventoryReceiptManualProductAction.addToInventory,
  selectedProduct: payload.selectedProduct,
  selectedGlobalFoodItemId: payload.selectedGlobalFoodItemId,
  requiresGlobalPersistence: payload.requiresGlobalPersistence,
  globalPackageWeight: payload.globalPackageWeight,
);

void _expectNoPlainFood(InventoryItem item) {
  expect(item.genericFood, isNull, reason: 'no plain food');
  expect(item.asGenericFood, isNull);
  expect(item.icon, isNot(const ItemIcon.given('reis')));
  expect(item.icon, isNot(const ItemIcon.given('apfel')));
}

void main() {
  group('a recent plain food picked in the editor', () {
    test(
      'stays a plain food, private, no AI estimate, shares nothing',
      () async {
        final apfel = await _plain(serverApfel, 'Apfel');
        final controller = _controller(_container(), _blank())
          ..applyRecentItem(apfel);

        final payload = controller.buildSavePayload();

        expect(payload, isNotNull);
        final item = payload!.item;
        expect(item.genericFood, isNotNull);
        expect(item.icon, const ItemIcon.given('apfel'));
        expect(item.staysPrivate, isTrue);
        expect(item.aiEstimated, isFalse);
        expect(item.productSnapshot.aiEstimate, isNull);
        expect(payload.requiresGlobalPersistence, isFalse);
      },
    );

    test('on a receipt line it is a plain food and writes no alias', () async {
      final apfel = await _plain(serverApfel, 'Apfel');
      final payload = (_controller(
        _container(),
        _blank(),
      )..applyRecentItem(apfel)).buildSavePayload()!;

      final candidate = YamtReceiptManualProductPicker.mapResultToCandidate(
        _result(payload),
      );
      final rig = ShareRig();
      final threw = await rig.saveWith(candidate);

      expect(candidate.source, CandidateSource.plainFood);
      expect(threw, isFalse);
      expect(rig.save.item('Apfel').genericFood, isNotNull);
      expect(rig.save.aliases.written, isEmpty);
      expect(rig.catalog, isEmpty);
      expect(rig.barcodes.calls, isEmpty);
    });

    test('control: a typed product on the same receipt line writes an '
        'alias', () async {
      final rig = ShareRig();

      await rig.saveWith(typedProduct(barcode: exampleBarcode));

      expect(rig.save.aliases.written, isNotEmpty);
    });
  });

  group('a brand product picked for a plain food ends the plain food', () {
    Future<InventoryItem> reis() => _plain(serverReisRoh, 'Reis, roh');

    test('picked in the editor', () async {
      final controller = _controller(_container(), await reis())
        ..applyScannedProduct(_langkornreis);

      final payload = controller.buildSavePayload();

      expect(payload, isNotNull);
      _expectNoPlainFood(payload!.item);
      expect(payload.item.aiEstimated, isFalse);
      expect(payload.item.staysPrivate, isFalse);
      expect(payload.item.name, 'Langkornreis');
      expect(
        payload.selectedProduct,
        isNotNull,
        reason: 'shared as any picked product',
      );
      expect(payload.requiresGlobalPersistence, isTrue);
    });

    test('a recent brand item picked in the editor', () async {
      final brand = langkornreisFromSearch().item.withDerivedAmount();
      final controller = _controller(_container(), await reis())
        ..applyRecentItem(brand);

      final payload = controller.buildSavePayload();

      expect(payload, isNotNull);
      _expectNoPlainFood(payload!.item);
      expect(payload.item.staysPrivate, isFalse);
    });

    test('picked through the direct search result', () async {
      final controller = _controller(_container(), await reis());

      final payload = controller.buildDirectSearchResultPayload(
        product: _langkornreis,
        action: InventoryReceiptManualProductAction.addToInventory,
      );

      expect(payload, isNotNull);
      _expectNoPlainFood(payload!.item);
      expect(payload.item.aiEstimated, isFalse);
      expect(payload.item.staysPrivate, isFalse);
      expect(payload.selectedProduct, isNotNull);
      expect(payload.requiresGlobalPersistence, isTrue);
    });

    for (final way in ['editor', 'direct', 'recent brand item']) {
      test(
        'the swap request of such a result has no plain food ($way)',
        () async {
          final controller = _controller(_container(), await reis());
          final payload = switch (way) {
            'direct' => controller.buildDirectSearchResultPayload(
              product: _langkornreis,
              action: InventoryReceiptManualProductAction.addToInventory,
            )!,
            'editor' =>
              (controller..applyScannedProduct(_langkornreis))
                  .buildSavePayload()!,
            _ =>
              (controller..applyRecentItem(
                    langkornreisFromSearch().item.withDerivedAmount(),
                  ))
                  .buildSavePayload()!,
          };

          final request =
              buildInventoryItemCandidateSwapRequestFromManualResult(
                result: _result(payload),
                matcher: GlobalFoodItemMatcher(),
              );

          expect(request.plainFood, isNull);
        },
      );
    }
  });

  group('no product picked, only the name or the values edited', () {
    test('a new name keeps the plain food', () async {
      final apfel = await _plain(serverApfel, 'Apfel');
      final controller = _controller(_container(), apfel)
        ..updateNameText('Boskop');

      final item = controller.buildSavePayload()!.item;

      expect(item.name, 'Boskop');
      expect(item.genericFood, isNotNull);
      expect(item.icon, const ItemIcon.given('apfel'));
    });

    test('new values keep the plain food', () async {
      final apfel = await _plain(serverApfel, 'Apfel');
      final controller = _controller(_container(), apfel)..updateKcalText('52');

      final payload = controller.buildSavePayload()!;

      expect(payload.item.nutrition?.per100Kcal, 52);
      expect(payload.item.genericFood, isNotNull);
      expect(payload.item.icon, const ItemIcon.given('apfel'));
    });
  });

  group('a recent AI food and a plain food replace each other', () {
    test('a plain food replaced by a recent AI food', () async {
      final controller = _controller(
        _container(),
        await _plain(serverReisRoh, 'Reis, roh'),
      )..applyRecentItem(_aiFood());

      final item = controller.buildSavePayload()!.item;

      _expectNoPlainFood(item);
      expect(item.aiEstimated, isTrue);
    });

    test('an AI food replaced by a recent plain food', () async {
      final controller = _controller(_container(), _aiFood())
        ..applyRecentItem(await _plain(serverApfel, 'Apfel'));

      final payload = controller.buildSavePayload()!;

      expect(payload.item.genericFood, isNotNull);
      expect(payload.item.icon, const ItemIcon.given('apfel'));
      expect(payload.item.aiEstimated, isFalse);
      expect(payload.item.productSnapshot.aiEstimate, isNull);
      expect(payload.requiresGlobalPersistence, isFalse);
    });
  });

  group(
    'the piece weight of a plain food is not the one of a picked product',
    () {
      Future<InventoryItem> apfelInPieces() async => (await plainFoodResult(
        serverApfel,
        name: 'Apfel',
        amount: const GenericFoodPieces(6, 125),
      )).item;

      OffProductSearchResult withServing(double grams) =>
          OffProductSearchResult(
            code: _langkornreis.code,
            name: _langkornreis.name,
            score: 1,
            brand: _langkornreis.brand,
            packageWeight: _langkornreis.packageWeight,
            nutrition: _langkornreis.nutrition,
            servingSize: '${grams.round()} g',
            servingQuantity: grams,
            servingQuantityUnit: 'g',
          );

      InventoryReceiptManualProductSavePayload viaEditor(
        InventoryItem item,
        OffProductSearchResult product,
      ) => (_controller(
        _container(),
        item,
      )..applyScannedProduct(product)).buildSavePayload()!;

      InventoryReceiptManualProductSavePayload viaDirect(
        InventoryItem item,
        OffProductSearchResult product,
      ) => _controller(_container(), item).buildDirectSearchResultPayload(
        product: product,
        action: InventoryReceiptManualProductAction.addToInventory,
      )!;

      final ways =
          <
            (
              String,
              InventoryReceiptManualProductSavePayload Function(
                InventoryItem,
                OffProductSearchResult,
              ),
            )
          >[('editor', viaEditor), ('direct search result', viaDirect)];

      for (final (way, build) in ways) {
        test('a product without a serving gets no 125 g ($way)', () async {
          final payload = build(await apfelInPieces(), _langkornreis);

          expect(payload.item.servingQuantity, isNot(125));
        });

        test('a serving of the picked product stays ($way)', () async {
          final payload = build(await apfelInPieces(), withServing(30));

          expect(payload.item.servingQuantity, 30);
        });

        test('the serving of an ordinary item stays as today ($way)', () {
          final ordinary = _blank().copyWith(
            servingSize: '40 g',
            servingQuantity: 40,
            servingQuantityUnit: 'g',
          );

          final payload = build(ordinary, _langkornreis);

          expect(payload.item.servingQuantity, 40);
        });
      }
    },
  );

  group('the serving of the item that the search page opened with', () {
    // What a swap sends for "Apfel", 6 Stück of 125 g.
    Future<InventoryItem> swappedApfel() async => (await plainFoodResult(
      serverApfel,
      name: 'Apfel',
      amount: const GenericFoodPieces(6, 125),
    )).item.asOtherFood();

    InventoryItem ordinaryEggs() => InventoryItem.create(
      id: 'eggs-1',
      name: 'Eier',
      entryDate: DateTime.utc(2026, 12, 22),
      storeName: 'Manual',
      quantity: 1,
      weight: '10 Stück',
      servingQuantity: 60,
      servingQuantityUnit: 'g',
      nutrition: _aiFood().nutrition,
    ).withDerivedAmount();

    /// A food of "Zuletzt" counted in Stück, without a catalog id and without
    /// a weight of one piece.
    InventoryItem recentRolls() => InventoryItem.create(
      id: 'recent-rolls',
      name: 'Brötchen',
      entryDate: DateTime.utc(2026, 12, 20),
      storeName: 'Manual',
      quantity: 1,
      weight: '4 Stück',
      nutrition: _aiFood().nutrition,
    ).withDerivedAmount();

    final entries =
        <String, void Function(InventoryReceiptManualProductController)>{
          'typed in grams': (controller) => controller
            ..updateNameText('Apfelmus')
            ..updateWeightAmount('710')
            ..updateWeightUnit(InventoryAmountUnit.gram),
          'typed in pieces': (controller) => controller
            ..updateNameText('Braeburn')
            ..updateWeightAmount('6')
            ..updateWeightUnit(InventoryAmountUnit.piece),
          'picked without its own': (controller) =>
              controller.applyScannedProduct(_langkornreis),
          'picked from the recent items without its own': (controller) =>
              controller.applyRecentItem(recentRolls()),
        };

    for (final MapEntry(key: way, value: enter) in entries.entries) {
      final keptOfPlain = way == 'typed in pieces' ? 125 : null;

      test('$way: ${keptOfPlain ?? 'no'} g of a replaced plain food', () async {
        final controller = _controller(
          _container(),
          await swappedApfel(),
          replacesPlainFood: true,
        );
        enter(controller);

        final item = controller.buildSavePayload()!.item;

        expect(item.servingQuantity, keptOfPlain);
      });

      test('$way: an ordinary item keeps its 60 g', () {
        final controller = _controller(_container(), ordinaryEggs());
        enter(controller);

        final item = controller.buildSavePayload()!.item;

        expect(item.servingQuantity, 60);
      });
    }

    test('the form still shows the 125 g', () async {
      final controller = _controller(
        _container(),
        await swappedApfel(),
        replacesPlainFood: true,
      );

      expect(controller.state.pieceWeightText, '125');
    });
  });

  group('other builders of an item end a plain food', () {
    test(
      'buildFoodEstimateItem on a plain food leaves no plain food',
      () async {
        const estimate = FoodEstimate(
          name: 'Teller Nudeln',
          portionGrams: 400,
          kcalLean: 500,
          kcalRich: 900,
          per100: GlobalFoodNutrition(
            qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
            per100Kcal: 160,
          ),
          ingredients: [],
        );

        final item = buildFoodEstimateItem(
          baseItem: await _plain(serverApfel, 'Apfel'),
          estimate: estimate,
          level: FoodEstimateLevel.normal,
          grams: 200,
          description: '',
        );

        _expectNoPlainFood(item);
        expect(item.aiEstimated, isTrue);
      },
    );

    test('inventoryItemFromBarcodeCandidate on a plain food leaves no plain '
        'food', () async {
      final item = inventoryItemFromBarcodeCandidate(
        baseItem: await _plain(serverApfel, 'Apfel'),
        globalFoodItem: GlobalFoodItem.create(
          id: 'g-1',
          name: 'Langkornreis',
          now: DateTime.utc(2026, 12, 22),
          brand: 'Ja!',
        ),
        barcode: '4000000000024',
      );

      _expectNoPlainFood(item);
      expect(item.name, 'Langkornreis');
      expect(item.staysPrivate, isFalse);
    });
  });
}
