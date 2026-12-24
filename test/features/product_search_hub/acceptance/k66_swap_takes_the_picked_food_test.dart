// K66 (proposal): in "Produkt ersetzen" a picked product or recent food
// replaces the old item entirely. Name and brand were already the hit's; the
// values, the barcode and the picture must be its too, so that neither the
// form, nor what the page hands back, nor the catalog write of the swap
// carries the old item's data under the new product.
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show EditableText, Key;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'global_food_item_matcher.dart';
import 'package:yamt/features/inventory/data/off_product_search_result.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_stock_changes.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/'
    'inventory_item_row/inventory_item_candidate_swap_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';

import '../support/fake_product_search_sources.dart';
import '../support/fake_search_vorrat.dart';
import 'collect_scenario.dart';
import 'k33_server_hit_support.dart';
import 'r3_rows_helpers.dart';
import 'round2_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _codeA = '4000000000017';
const _codeB = '4000000000024';
const _oldImage = 'https://example.com/haferflocken.jpg';
const _recentImage = 'https://example.com/skyr-recent.jpg';
const _oldCategory = 'Getreide';
const _hitImage = 'https://example.com/skyr.jpg';

GlobalFoodNutrition _oats() => label(kcal: 370, fat: 7, carbs: 58, protein: 13);

/// The Vorrat item that is swapped: Haferflocken, 370 kcal, code A, a picture.
InventoryItem _old() => vorratFood(
  'Haferflocken',
  brand: 'Kölln',
  barcode: _codeA,
  weight: '500 g',
  nutrition: _oats(),
).copyWith(imageUrl: _oldImage);

OffProductSearchResult _skyr({
  GlobalFoodNutrition? nutrition,
  String? imageUrl = _hitImage,
  String? packageWeight = '500 g',
}) => OffProductSearchResult(
  code: _codeB,
  name: 'Skyr',
  brand: 'Milbona',
  packageWeight: packageWeight,
  score: 1,
  nutrition: nutrition,
  imageUrl: imageUrl,
);

final GlobalFoodNutrition _skyrValues = label(
  kcal: 63,
  fat: 0.2,
  carbs: 4,
  protein: 11,
);

String _field(WidgetTester tester, String key) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

Map<String, String> _values(WidgetTester tester) => {
  'kcal': _field(tester, 'receipt_review_manual_kcal_field'),
  'fat': _field(tester, 'receipt_review_manual_fat_field'),
  'carbs': _field(tester, 'receipt_review_manual_carbs_field'),
  'protein': _field(tester, 'receipt_review_manual_protein_field'),
  'barcode': _field(tester, 'receipt_review_manual_barcode_field'),
};

/// What "Produkt ersetzen" for the old item handed back.
class _Swap {
  new(this.popped);

  final Future<Object?> popped;
  InventoryReceiptManualProductResult? result;
}

Future<_Swap> _openForm(
  WidgetTester tester, {
  required List<OffProductSearchResult> hits,
  List<InventoryItem> recent = const [],
  String? tapRow = 'Milbona',
  ProductSearchHubRouteArgs? args,
}) async {
  final routes = PushedRoutes();
  await openCollecting(
    tester,
    args ??
        ProductSearchHubRouteArgs.selection(
          item: _old(),
          replacesProduct: true,
        ),
    off: FakeOffProductSearchRepository(results: hits),
    vorrat: recent,
    routes: routes,
  );
  final swap = _Swap(routes.pushed.last.popped);
  unawaited(
    swap.popped.then((value) {
      if (value is InventoryReceiptManualProductResult) swap.result = value;
    }),
  );
  if (tapRow != null) {
    await typeSearch(tester, tapRow == 'Milbona' ? 'Skyr' : tapRow);
    await tester.tap(
      find
          .descendant(
            of: rowWith(tapRow),
            matching: find.textContaining(tapRow),
          )
          .first,
    );
    await settle(tester);
  }
  return swap;
}

Future<void> _save(WidgetTester tester, _Swap swap) async {
  await _tapSave(tester);
  expect(swap.result, isNotNull, reason: 'the page handed a food back');
}

Future<void> _tapSave(WidgetTester tester) async {
  // What the form asks for besides what the hit brings.
  for (final key in [
    'receipt_review_manual_saturated_fat_field',
    'receipt_review_manual_sugar_field',
    'receipt_review_manual_salt_field',
    'receipt_review_manual_kcal_field',
    'receipt_review_manual_fat_field',
    'receipt_review_manual_carbs_field',
    'receipt_review_manual_protein_field',
  ]) {
    if (_field(tester, key).isEmpty) {
      await tester.enterText(find.byKey(Key(key)), '0');
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
  await tester.ensureVisible(
    find.byKey(const Key('receipt_review_manual_save_button')),
  );
  await tester.tap(find.byKey(const Key('receipt_review_manual_save_button')));
  await settle(tester);
}

/// Every way the values, code and picture differ from the hit's, so that a
/// failure names them all.
List<String> _skyrDiffs({
  required GlobalFoodNutrition? nutrition,
  required String? barcode,
  required String? imageUrl,
}) => [
  if (nutrition?.per100Kcal != 63) 'kcal ${nutrition?.per100Kcal}',
  if (nutrition?.per100Fat != 0.2) 'fat ${nutrition?.per100Fat}',
  if (nutrition?.per100Carbs != 4) 'carbs ${nutrition?.per100Carbs}',
  if (nutrition?.per100Protein != 11) 'protein ${nutrition?.per100Protein}',
  if (barcode != _codeB) 'barcode $barcode',
  if (imageUrl != _hitImage) 'picture $imageUrl',
];

void _expectSkyr(InventoryItem item, {required String where}) {
  expect(
    _skyrDiffs(
      nutrition: item.nutrition,
      barcode: item.normalizedBarcode,
      imageUrl: item.imageUrl,
    ),
    isEmpty,
    reason: '$where differs from the hit',
  );
}

void main() {
  setUp(() {
    // The picture of a food asks for a cache folder.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
  });

  searchTest('K66: "Produkt ersetzen", a tap on the hit Skyr Milbona (63 kcal, '
      "code B): the form shows the hit's values and barcode, not 370 and A", (
    tester,
  ) async {
    await _openForm(tester, hits: [_skyr(nutrition: _skyrValues)]);

    expect(_values(tester), {
      'kcal': '63',
      'fat': '0,2',
      'carbs': '4',
      'protein': '11',
      'barcode': _codeB,
    });
    // The hit's picture starts the image cache's timer.
    await tester.pump(const Duration(seconds: 11));
  });

  searchTest('K66: after saving the form, what the page hands back is the '
      'hit with its values, its code and its picture', (tester) async {
    final swap = await _openForm(tester, hits: [_skyr(nutrition: _skyrValues)]);
    await _save(tester, swap);

    expect(swap.result!.item.name, 'Skyr');
    expect(swap.result!.item.brand, 'Milbona');
    _expectSkyr(swap.result!.item, where: 'handed back');
    expect(swap.result!.selectedProduct?.code, _codeB);
  });

  searchTest('K66: the swap request (the catalog write and the code that '
      "gets assigned) has the hit's values under code B", (tester) async {
    final swap = await _openForm(tester, hits: [_skyr(nutrition: _skyrValues)]);
    await _save(tester, swap);

    final container = ProviderScope.containerOf(
      tester.element(find.byKey(openPageButtonKey)),
    );
    final request = buildInventoryItemCandidateSwapRequestFromManualResult(
      result: swap.result!,
      matcher: container.read(globalFoodItemMatcherProvider),
    );
    final product = request.resolvedProduct;
    expect(
      _skyrDiffs(
        nutrition: product.nutrition,
        barcode: product.barcode,
        imageUrl: product.imageUrl,
      ),
      isEmpty,
      reason: 'the catalog product differs from the hit',
    );
  });

  searchTest("K66: the Vorrat item after the swap has the hit's values, "
      'code and picture', (tester) async {
    final swap = await _openForm(tester, hits: [_skyr(nutrition: _skyrValues)]);
    await _save(tester, swap);

    final container = ProviderScope.containerOf(
      tester.element(find.byKey(openPageButtonKey)),
    );
    final request = buildInventoryItemCandidateSwapRequestFromManualResult(
      result: swap.result!,
      matcher: container.read(globalFoodItemMatcherProvider),
    );
    final swapped = buildSwappedItem(
      sourceItem: _old(),
      resolvedProduct: request.resolvedProduct,
      weight: request.weight,
      canReferenceGlobalItem: false,
    );
    expect(swapped.name, 'Skyr');
    _expectSkyr(swapped, where: 'Vorrat item');
  });

  searchTest('K66: a hit without values: the value fields are empty, not '
      '370', (tester) async {
    await _openForm(tester, hits: [_skyr()]);

    final values = _values(tester);
    for (final key in ['kcal', 'fat', 'carbs', 'protein']) {
      expect(values[key], isEmpty, reason: '$key stays empty');
    }
    expect(values['barcode'], _codeB);
  });

  searchTest('K66: a hit without a picture: the old picture is not kept', (
    tester,
  ) async {
    final swap = await _openForm(
      tester,
      hits: [_skyr(nutrition: _skyrValues, imageUrl: null)],
    );
    await _save(tester, swap);

    expect(swap.result!.item.imageUrl, isNot(_oldImage));
  });

  searchTest('K66: a food picked from "Zuletzt": the form shows its values '
      'and barcode, not 370 and A', (tester) async {
    await _openForm(
      tester,
      hits: const [],
      recent: [
        vorratFood(
          'Skyr',
          brand: 'Milbona',
          manual: true,
          barcode: _codeB,
          nutrition: _skyrValues,
        ).copyWith(imageUrl: _hitImage),
      ],
    );

    expect(_values(tester), {
      'kcal': '63',
      'fat': '0,2',
      'carbs': '4',
      'protein': '11',
      'barcode': _codeB,
    });
  });

  group('category, picture, size and piece weight', () {
    InventoryItem oldWithCategory() => _old().copyWith(category: _oldCategory);

    Future<_Swap> pickSkyrWithCategory(WidgetTester tester) async {
      final swap = await _openForm(
        tester,
        hits: [_skyr(nutrition: _skyrValues)],
        args: ProductSearchHubRouteArgs.selection(
          item: oldWithCategory(),
          replacesProduct: true,
        ),
      );
      await _save(tester, swap);
      await tester.pump(const Duration(seconds: 11));
      return swap;
    }

    searchTest('K66: the old category "Getreide" is not on the item the '
        'page hands back', (tester) async {
      final swap = await pickSkyrWithCategory(tester);

      expect(swap.result!.item.category, isNot(_oldCategory));
    });

    searchTest('K66: the old category "Getreide" is not in the catalog '
        'product of the swap request', (tester) async {
      final swap = await pickSkyrWithCategory(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(openPageButtonKey)),
      );
      final request = buildInventoryItemCandidateSwapRequestFromManualResult(
        result: swap.result!,
        matcher: container.read(globalFoodItemMatcherProvider),
      );

      expect(request.resolvedProduct.category, isNot(_oldCategory));
    });

    searchTest('K66: the old category "Getreide" is not on the Vorrat item '
        'after the swap', (tester) async {
      final swap = await pickSkyrWithCategory(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(openPageButtonKey)),
      );
      final request = buildInventoryItemCandidateSwapRequestFromManualResult(
        result: swap.result!,
        matcher: container.read(globalFoodItemMatcherProvider),
      );
      final swapped = buildSwappedItem(
        sourceItem: oldWithCategory(),
        resolvedProduct: request.resolvedProduct,
        weight: request.weight,
        canReferenceGlobalItem: false,
      );

      expect(swapped.category, isNot(_oldCategory));
    });

    for (final ownPicture in [true, false]) {
      searchTest(
        'K66: a food from "Zuletzt" ${ownPicture ? 'with' : 'without'} '
        'its own picture: the handed back item has '
        '${ownPicture ? 'that picture' : 'no picture'}, never the old one '
        'or the old category',
        (tester) async {
          final recent = vorratFood(
            'Skyr',
            brand: 'Milbona',
            manual: true,
            barcode: _codeB,
            nutrition: _skyrValues,
          );
          final swap = await _openForm(
            tester,
            hits: const [],
            recent: [
              if (ownPicture)
                recent.copyWith(imageUrl: _recentImage)
              else
                recent,
            ],
            args: ProductSearchHubRouteArgs.selection(
              item: oldWithCategory(),
              replacesProduct: true,
            ),
          );
          // A food from "Zuletzt" has no package size (K54): the cook types it.
          await tester.enterText(
            find.byKey(const Key('receipt_review_manual_weight_field')),
            '500',
          );
          await tester.pump(const Duration(milliseconds: 100));
          await _save(tester, swap);
          await tester.pump(const Duration(seconds: 11));

          expect(
            swap.result!.item.imageUrl,
            ownPicture ? _recentImage : isNull,
            reason: 'the old picture was $_oldImage',
          );
          expect(swap.result!.item.category, isNot(_oldCategory));
        },
      );
    }

    searchTest('K66: a hit without a package size: the size field is empty, '
        'saving asks for it, and 400 g is what the item has', (tester) async {
      final swap = await _openForm(
        tester,
        hits: [_skyr(nutrition: _skyrValues, packageWeight: null)],
      );
      expect(
        _field(tester, 'receipt_review_manual_weight_field'),
        isEmpty,
        reason: 'not the old 500',
      );

      await _tapSave(tester);
      expect(swap.result, isNull, reason: 'saving asks for the size');

      await tester.enterText(
        find.byKey(const Key('receipt_review_manual_weight_field')),
        '400',
      );
      await tester.pump(const Duration(milliseconds: 100));
      await _save(tester, swap);
      await tester.pump(const Duration(seconds: 11));

      expect(swap.result!.item.weight, '400 g');
    });

    searchTest('K66 (K33 A4): a hit whose size from the server is "1pcs" '
        'without a weight: the size field is empty, not "1 Stück" and not the '
        'old 500 g; saving asks for it, and 400 g is what the item has', (
      tester,
    ) async {
      final lasagne = serverHit(
        name: 'Skyr',
        brand: 'Milbona',
        weight: '1pcs',
        code: _codeB,
        values: const {
          'energy-kcal_100g': 63,
          'fat_100g': 0.2,
          'carbohydrates_100g': 4,
          'proteins_100g': 11,
        },
      );
      final swap = await _openForm(tester, hits: [lasagne]);
      expect(
        _field(tester, 'receipt_review_manual_weight_field'),
        isEmpty,
        reason: 'not "1", not the old 500',
      );

      await _tapSave(tester);
      expect(swap.result, isNull, reason: 'saving asks for the size');

      await tester.enterText(
        find.byKey(const Key('receipt_review_manual_weight_field')),
        '400',
      );
      await tester.pump(const Duration(milliseconds: 100));
      await _save(tester, swap);
      await tester.pump(const Duration(seconds: 11));

      expect(swap.result!.item.weight, '400 g');
    });

    searchTest('K66: an old item in pieces with a piece weight: a hit without '
        'a serving does not carry the old piece weight', (tester) async {
      final pieces = vorratFood(
        'Haferflocken',
        brand: 'Kölln',
        barcode: _codeA,
        weight: '500 g',
        nutrition: _oats(),
        unit: InventoryAmountUnit.piece,
        left: 3,
        quantity: 3,
        serving: 30,
      );
      final swap = await _openForm(
        tester,
        hits: [_skyr(nutrition: _skyrValues)],
        args: ProductSearchHubRouteArgs.selection(
          item: pieces,
          replacesProduct: true,
        ),
      );
      await _save(tester, swap);
      await tester.pump(const Duration(seconds: 11));

      final item = swap.result!.item;
      expect(
        [item.servingSize, item.servingQuantity, item.servingQuantityUnit],
        everyElement(isNull),
        reason: 'the old piece weight was 30 g',
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byKey(openPageButtonKey)),
      );
      final request = buildInventoryItemCandidateSwapRequestFromManualResult(
        result: swap.result!,
        matcher: container.read(globalFoodItemMatcherProvider),
      );
      expect(request.resolvedProduct.servingQuantity, isNull);
      expect(request.resolvedProduct.servingSize, isNull);
    });
  });

  group('guards', () {
    searchTest('K66: "Selbst eintragen" in "Produkt ersetzen" keeps the '
        'values and code of the item being edited', (tester) async {
      await _openForm(tester, hits: const [], tapRow: null);
      await tester.tap(find.byKey(ownActionKey));
      await settle(tester);

      expect(_values(tester), {
        'kcal': '370',
        'fat': '7',
        'carbs': '58',
        'protein': '13',
        'barcode': _codeA,
      });
    });

    searchTest('K66: a receipt line keeps the values it has and its weight '
        'when a hit without a package size is picked', (tester) async {
      final line = vorratFood(
        'HAFERFL ZART',
        weight: '250 g',
        nutrition: _oats(),
      );
      await _openForm(
        tester,
        hits: [
          OffProductSearchResult(
            code: _codeB,
            name: 'Haferflocken',
            brand: 'Kölln',
            score: 1,
            nutrition: _skyrValues,
          ),
        ],
        args: ProductSearchHubRouteArgs.selection(item: line),
        tapRow: 'Kölln',
      );

      expect(_values(tester)['kcal'], '370', reason: "the line's values");
      expect(
        _field(tester, 'receipt_review_manual_weight_field'),
        '250',
        reason: "the line's weight",
      );
    });

    searchTest("K66: a receipt line without values takes the hit's", (
      tester,
    ) async {
      final line = vorratFood(
        'HAFERFL ZART',
        weight: '250 g',
      ).copyWith(nutrition: null);
      await _openForm(
        tester,
        hits: [
          OffProductSearchResult(
            code: _codeB,
            name: 'Haferflocken',
            brand: 'Kölln',
            score: 1,
            nutrition: _skyrValues,
          ),
        ],
        args: ProductSearchHubRouteArgs.selection(item: line),
        tapRow: 'Kölln',
      );

      expect(_values(tester)['kcal'], '63');
      expect(_field(tester, 'receipt_review_manual_weight_field'), '250');
    });
  });
}
