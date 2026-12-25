import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/data/food_estimate_repository.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../product_search_hub/support/fake_product_search_sources.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import 'vorbereiten_harness.dart';

// Data of the tests of "Welches nimmst du?" (see p13_pick_harness.dart).

/// A plain food of the server: values per 100 g.
class PlainFood {
  /// Creates the plain food.
  const new(
    this.id,
    this.name, {
    this.cooked = false,
    this.kcal = 350,
    this.fat = 0.6,
    this.carbs = 78,
    this.protein = 7,
    this.salt = 0.0,
    this.saturated = 0.1,
    this.sugars = 0.1,
    this.icon = 'reis',
    this.portionName = '1 Portion',
    this.portionAmount = 55.0,
  });

  /// The id the server gives it.
  final String id;

  /// The name shown, such as "Reis, roh".
  final String name;

  /// Whether the server gives its form as cooked.
  final bool cooked;

  /// kcal per 100 g.
  final double kcal;

  /// Fat per 100 g.
  final double fat;

  /// Carbs per 100 g.
  final double carbs;

  /// Protein per 100 g.
  final double protein;

  /// Salt per 100 g.
  final double salt;

  /// Saturated fat per 100 g.
  final double saturated;

  /// Sugars per 100 g.
  final double sugars;

  /// The name of its drawn icon.
  final String icon;

  /// The name of its one portion.
  final String portionName;

  /// What its one portion holds, in g.
  final double portionAmount;
}

/// A brand hit of the product search.
class BrandHit {
  /// Creates the hit.
  const new(
    this.id,
    this.name, {
    this.size = '1 kg',
    this.brand,
    this.ml = false,
    this.pieceGrams,
  });

  /// The id of the hit.
  final String id;

  /// The name shown.
  final String name;

  /// The package size shown.
  final String size;

  /// The brand, if the hit has one.
  final String? brand;

  /// Whether the server gives the values per 100 ml (a drink; its [size]
  /// then reads such as "1 l").
  final bool ml;

  /// The weight of one piece in g that the hit carries (a serving of that
  /// weight), when the pack is counted in pieces ("30 Stk."); null when the
  /// server does not know it.
  final double? pieceGrams;
}

/// What the servers were asked in one test; the fakes behind
/// [pickSearchOverrides] write into it.
class PickQueries {
  /// The words that went to the search for plain foods or brands.
  final names = <String>[];

  /// The names that went to the AI estimate.
  final estimates = <String>[];

  /// While set and not completed, the estimate waits (the sheet shows that
  /// it works).
  Completer<void>? estimateGate;
}

/// What the servers answer in one test.
class PickSeams {
  /// Creates the answers.
  const new({
    this.plainFoods = const [],
    this.brandHits = const [],
    this.plainFails = false,
    this.estimateFails = false,
    this.offline = false,
    this.searchFails = false,
    this.queries,
  });

  /// The plain foods of the server for the typed word or the line.
  final List<PlainFood> plainFoods;

  /// The brand hits for every search.
  final List<BrandHit> brandHits;

  /// Whether the server for plain foods fails.
  final bool plainFails;

  /// Whether "Mit KI schätzen" fails.
  final bool estimateFails;

  /// Whether the phone has no connection.
  final bool offline;

  /// Whether the product search fails while I type.
  final bool searchFails;

  /// Where the fakes note what they were asked.
  final PickQueries? queries;
}

/// The plain food as the search server sends it. A name "Reis, roh" is the
/// name "Reis" with the note "roh"; a cooked food has the note "gekocht".
Map<String, Object?> plainFoodJson(PlainFood plain) {
  final parts = plain.name.split(', ');
  return {
    'id': plain.id,
    'name': parts.first,
    'note': parts.length > 1 ? parts.last : null,
    'icon': plain.icon,
    'basis': 'g',
    'nutrition': {
      'energy_kcal': plain.kcal,
      'fat': plain.fat,
      'saturated_fat': plain.saturated,
      'carbohydrates': plain.carbs,
      'sugars': plain.sugars,
      'proteins': plain.protein,
      'salt': plain.salt,
    },
    'portions': [
      {
        'id': 'portion',
        'name': plain.portionName,
        'amount': plain.portionAmount,
        'counted': false,
      },
    ],
  };
}

GenericFood _plain(PlainFood plain) =>
    GenericFood.fromJson(plainFoodJson(plain));

// The plain-food lookup of the search server for the line of the window.
class _Plain implements GenericFoodRepository {
  const new(this.seams);

  final PickSeams seams;

  @override
  Future<GenericFood?> loadFood(List<String> names) async {
    seams.queries?.names.addAll(names);
    await Future<void>.delayed(Duration.zero);
    if (seams.plainFails || seams.offline) throw StateError('no answer');
    final foods = seams.plainFoods;
    if (foods.isEmpty) return null;
    // The server answers with the form the line names ("Reis (roh)").
    final named = foods.where((food) {
      final parts = food.name.split(', ');
      return parts.length > 1 &&
          names.any((name) => name.toLowerCase().contains(parts.last));
    });
    return _plain(named.isEmpty ? foods.first : named.first);
  }
}

// The AI estimate; it waits for the gate of the test when there is one.
class _Estimates implements FoodEstimateRepository {
  const new(this.seams);

  final PickSeams seams;

  @override
  Future<FoodEstimate> loadEstimate({
    required String description,
    required List<FoodEstimatePhoto> photos,
  }) async {
    seams.queries?.estimates.add(description);
    await seams.queries?.estimateGate?.future;
    await Future<void>.delayed(Duration.zero);
    if (seams.estimateFails || seams.offline) throw StateError('no answer');
    return FoodEstimate(
      name: description,
      portionGrams: 100,
      kcalLean: 90,
      kcalRich: 110,
      per100: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
        per100Kcal: 999,
        per100Protein: 77,
        per100Carbs: 66,
        per100Fat: 55,
      ),
      ingredients: const [],
    );
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

// The product search; it notes the words it was asked for.
class _Off extends FakeOffProductSearchRepository {
  new(this.seams)
    : super(
        results: [
          for (final hit in seams.brandHits)
            OffProductSearchResult(
              code: hit.id,
              name: hit.name,
              score: 1,
              brand: hit.brand,
              packageWeight: hit.size.isEmpty ? null : hit.size,
              servingQuantity: hit.pieceGrams,
              servingQuantityUnit: hit.pieceGrams == null ? null : 'g',
              per100Ml: hit.ml,
              nutrition: const GlobalFoodNutrition(
                qualityStatus: GlobalFoodNutritionQualityStatus.verified,
                per100Kcal: 120,
                per100Fat: 1,
                per100Carbs: 20,
                per100Protein: 5,
              ),
            ),
        ],
        genericFoods: {
          for (final order in GenericFoodOrder.values)
            order: [for (final food in seams.plainFoods) _plain(food)],
        },
        fails: seams.searchFails,
      );

  final PickSeams seams;

  @override
  Future<List<OffProductSearchResult>> search({
    required String query,
    String? store,
    String? brand,
    String? weight,
    int limit = 15,
    bool isReceiptLine = false,
    String? readableName,
  }) {
    seams.queries?.names.add(query);
    return super.search(
      query: query,
      store: store,
      brand: brand,
      weight: weight,
      limit: limit,
      isReceiptLine: isReceiptLine,
      readableName: readableName,
    );
  }
}

/// The overrides that put the fakes of the search (plain food server, brand
/// search, catalog, AI estimate, connectivity) behind [seams].
List<Override> pickSearchOverrides(PickSeams seams) => [
  genericFoodRepositoryProvider.overrideWithValue(_Plain(seams)),
  offProductSearchRepositoryProvider.overrideWithValue(_Off(seams)),
  globalFoodItemRepositoryProvider.overrideWithValue(
    FakeGlobalFoodItemRepository(fails: seams.searchFails),
  ),
  foodEstimateRepositoryProvider.overrideWithValue(_Estimates(seams)),
  deviceOfflineProvider.overrideWith((ref) => Stream.value(seams.offline)),
];

/// A Vorrat item with its own macros per 100 g, as a Vorrat row shows them.
InventoryItem macroFood(
  String id,
  String name,
  int amount, {
  double kcal = 350,
  double fat = 0.9,
  double carbs = 77,
  double protein = 7.5,
  InventoryAmountUnit unit = InventoryAmountUnit.gram,
  DateTime? entry,
  String? barcode,
}) => InventoryItem.create(
  id: id,
  name: name,
  barcode: barcode,
  entryDate: entry ?? DateTime.utc(2026, 10),
  storeName: 'Store',
  quantity: 1,
  initialAmount: amount,
  currentAmount: amount,
  amountUnit: unit,
  nutrition: GlobalFoodNutrition(
    qualityStatus: GlobalFoodNutritionQualityStatus.verified,
    per100Kcal: kcal,
    per100Fat: fat,
    per100Carbs: carbs,
    per100Protein: protein,
  ),
);

/// The Vorrat food [id] that came from the plain food [plain], kept under
/// [name] (the plain food's own name without it), as a plain food for a
/// recipe line is kept (#967).
InventoryItem plainFoodItem(
  String id,
  PlainFood plain,
  int amount, {
  String? name,
}) => genericFoodResult(
  baseItem: macroFood(id, plain.name, amount),
  food: _plain(plain),
  name: name ?? plain.name,
  amount: GenericFoodMeasure(amount.toDouble()),
  action: InventoryReceiptManualProductAction.addToInventory,
).item.copyWith(id: id);

/// A recipe line of the one test, open.
CookRun runOf(List<CookRunLine> lines, {int portions = 4}) =>
    vorbereitenRun(lines, portions: portions);

/// One open line.
CookRun oneLine(String text) => runOf([textLine('l', text)]);

/// Another cooking "Risotto" of the household that takes [takes] from the
/// Vorrat; [step] `paused` is a cooking that waits for the shopping, and
/// [startedBy] another member's phone.
CookRun risotto(
  Map<String, int> takes, {
  CookRunStep step = CookRunStep.cook,
  String startedBy = 'uid-1',
  String id = 'recipe-t2',
}) => CookRun.fromJson({
  ...buildCookRun(
    id: id,
    recipeId: 't2',
    step: step,
    pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
    steps: const ['Alles zugeben.'],
    lines: [
      textLine('x', '240 g Reis', amount: 240, settlement: assigned(takes)),
    ],
  ).toJson(),
  'name': 'Risotto',
  'started_by': startedBy,
});
