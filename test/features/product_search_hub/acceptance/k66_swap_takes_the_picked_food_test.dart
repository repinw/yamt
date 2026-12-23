// K66 (proposal): in "Produkt wechseln" a picked product or recent food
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
import 'r3_rows_helpers.dart';
import 'round2_harness.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _codeA = '4000000000017';
const _codeB = '4000000000024';
const _oldImage = 'https://example.com/haferflocken.jpg';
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
}) => OffProductSearchResult(
  code: _codeB,
  name: 'Skyr',
  brand: 'Milbona',
  packageWeight: '500 g',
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

/// What "Produkt wechseln" for the old item handed back.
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
  expect(swap.result, isNotNull, reason: 'the page handed a food back');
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

  searchTest('K66: "Produkt wechseln", a tap on the hit Skyr Milbona (63 kcal, '
      "code B): the form shows the hit's values and barcode, not 370 and A", (
    tester,
  ) async {
    await _openForm(tester, hits: [_skyr(nutrition: _skyrValues)]);

    expect(_values(tester), {
      'kcal': '63',
      'fat': '0.2',
      'carbs': '4',
      'protein': '11',
      'barcode': _codeB,
    });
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
      sourceItem: _old(),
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
      sourceItem: _old(),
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
      'fat': '0.2',
      'carbs': '4',
      'protein': '11',
      'barcode': _codeB,
    });
  });

  group('guards', () {
    searchTest('K66: "Selbst eintragen" in "Produkt wechseln" keeps the '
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
