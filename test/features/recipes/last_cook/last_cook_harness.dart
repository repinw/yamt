// Shared setup of the acceptance tests of the last cooking of a recipe
// (lib/features/cookbook_new/CRITERIA.md, LK1 to LK9). This is the ONLY file
// that names the public parts of the stage; the test files use what it
// offers. The names are chosen by the tester where the build plan
// (bauplan-1-letztes-kochen.md) leaves them open:
//
//   lib/features/recipes/domain/recipe_last_cook.dart
//     RecipeLastCook({recipeId, versionId?, cookedAt, cookingId,
//       runPortions?, meals, total (NutritionFacts, null = unknown),
//       steps (List<String>, stored `steps`), basePortions (int?, stored
//       `base_portions`; null = empty), lines})
//       .fromJson / .toJson (strict), .perPortion (NutritionFacts)
//     RecipeLastCookMeal({mealId, portions, inPieces})
//     RecipeLastCookLine({text, index? (1-based), amount?, unit?
//       (TemplateIngredientUnit), food?, state? (RecipeLastCookLineState),
//       original? (stored `original`), swappedTo? (stored `swapped_to`)})
//     enum RecipeLastCookLineState { taken, omitted, notWeighed }
//   lib/features/recipes/data/recipe_last_cook_repository.dart
//     RecipeLastCookRepository({required HouseholdDataScope? scope})
//       Stream<List<RecipeLastCook>> watchAll()   (each document opened on
//         its own, unreadable ones skipped and logged)
//       Future<RecipeLastCook?> own({recipeId, String? versionId})
//       Future<void> save(RecipeLastCook)   (writes through firestore.batch(),
//         commitBatchInBackground, one document per recipe and version)
//       Future<List<RecipeLastCook>> deleteOfRecipe(String recipeId)
//       Future<void> restore(List<RecipeLastCook>)
//   lib/features/recipes/application/recipe_last_cook_service.dart
//     RecipeLastCookService({required repository, required DateTime Function()
//       clock}): record({recipeId, run, meals}), changePortions({mealId,
//       portions}). Both never throw and never wait for the server.
//   firestore location: households/{id}/recipe_last_cooks/{docId}, `payload`
//     only; payload keys of lines: `lines` with `state`.
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/data/sealed_collection.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_component.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/newest_last_cook.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../../helpers/failing_firestore.dart';
import '../cook_run_fixtures.dart';

export '../cook_run_fixtures.dart';
export '../cook_run_version_fixtures.dart' show cookRunWith;

/// The collection of the last cookings in the household "h1".
const lastCooksPath = 'households/h1/recipe_last_cooks';

/// A food of a cooking with the nutrients of 100 g taken in full (so the
/// values are also the totals the food gives). A null value is a value the
/// food's label does not give.
class Food {
  /// Creates a food.
  const new(
    this.itemId,
    this.name, {
    this.kcal = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat,
    this.saturatedFat,
    this.sugar,
    this.fiber,
    this.salt,
  });

  /// The Vorrat item the food comes from.
  final String itemId;

  /// The food's name.
  final String name;

  /// The kcal.
  final double kcal;

  /// The protein.
  final double protein;

  /// The carbs.
  final double carbs;

  /// The fat; null when the label lacks it.
  final double? fat;

  /// The saturated fat; null when the label lacks it.
  final double? saturatedFat;

  /// The sugar; null when the label lacks it.
  final double? sugar;

  /// The fiber; null when the label lacks it.
  final double? fiber;

  /// The salt; null when the label lacks it.
  final double? salt;
}

/// A meal of a finished cooking made of [foods]. Its id is `<cookingId>-<pot>`.
PreparedMeal cookedMeal(
  String id, {
  required int portions,
  required List<Food> foods,
  bool inPieces = false,
}) {
  final components = <PreparedMealComponent>[];
  for (final food in foods) {
    final item = InventoryItem.create(
      id: food.itemId,
      name: food.name,
      entryDate: DateTime.utc(2026, 12),
      storeName: 'Store',
      quantity: 1,
      initialAmount: 1000,
      currentAmount: 1000,
      amountUnit: InventoryAmountUnit.gram,
      nutrition: GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: food.kcal,
        per100Protein: food.protein,
        per100Carbs: food.carbs,
        per100Fat: food.fat,
        per100SaturatedFat: food.saturatedFat,
        per100Sugar: food.sugar,
        per100Fiber: food.fiber,
        per100Salt: food.salt,
      ),
    );
    components.add(
      PreparedMealComponent(
        inventoryItemId: food.itemId,
        name: food.name,
        brand: null,
        imageUrl: null,
        usedAmount: 100,
        usedUnit: InventoryAmountUnit.gram,
        totalKcal: food.kcal,
        totalProtein: food.protein,
        totalCarbs: food.carbs,
        totalFat: food.fat ?? 0,
        sourceItemSnapshot: item,
      ),
    );
  }
  double sum(double Function(PreparedMealComponent) of) =>
      components.fold(0, (a, c) => a + of(c));
  return PreparedMeal(
    id: id,
    name: 'Meal $id',
    totalPortions: portions,
    remainingPortions: portions,
    totalKcal: sum((c) => c.totalKcal),
    totalProtein: sum((c) => c.totalProtein),
    totalCarbs: sum((c) => c.totalCarbs),
    totalFat: sum((c) => c.totalFat),
    createdAt: DateTime.utc(2026, 12, 20),
    updatedAt: DateTime.utc(2026, 12, 20),
    components: components,
    servedInPieces: inPieces ? true : null,
  );
}

/// A finished cooking of the recipe "linsensuppe" for [portions] portions
/// that started at [startedAt].
CookRun recipeRun({
  int portions = 4,
  DateTime? startedAt,
  String recipeId = 'linsensuppe',
  List<CookRunLine>? lines,
}) => buildCookRun(
  id: 'recipe-$recipeId',
  recipeId: recipeId,
  portions: portions,
  startedAt: startedAt,
  lines: lines,
);

/// A finished free cooking; [toCookbook] is "Ins Kochbuch".
CookRun freeRun({required bool toCookbook, DateTime? startedAt}) => CookRun(
  id: 'free-1',
  kind: CookRunKind.free,
  step: CookRunStep.portion,
  recipeId: null,
  name: 'Pfanne',
  imageAssetId: null,
  imageUrl: null,
  basePortions: 1,
  portions: 1,
  steps: const [],
  startedBy: 'uid-1',
  startedByName: 'Ada',
  startedAt: startedAt ?? cookRunStart,
  lines: [cookLine('l0')],
  pots: null,
  withGuide: false,
  guideStep: 0,
  timers: const [],
  meals: const [],
  toCookbook: toCookbook,
  droppedItemIds: const [],
);

/// The id of the meal of the pot [pot] of [run].
String mealIdOf(CookRun run, String pot) => '${run.cookingId}-$pot';

/// A Firestore whose batches go to the "server" only when the test lets
/// them: they can hang (no network) or be refused.
class ServerFirestore extends FailingFirestore {
  /// While set, a commit waits for it.
  Completer<void>? gate;

  /// While set, a commit fails with it after the gate.
  FirebaseException? refuse;

  /// How many batches were committed (started).
  int commits = 0;

  @override
  WriteBatch batch() => _GatedBatch(this, super.batch());
}

class _GatedBatch implements WriteBatch {
  new(this._server, this._inner);

  final ServerFirestore _server;
  final WriteBatch _inner;

  @override
  Future<void> commit() async {
    _server.commits++;
    await _server.gate?.future;
    if (_server.refuse case final error?) throw error;
    await _inner.commit();
  }

  @override
  void delete(DocumentReference document) => _inner.delete(document);

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) =>
      _inner.set(document, data, options);

  @override
  void update<T>(DocumentReference<T> document, T data) =>
      _inner.update(document, data);
}

/// The household of one test.
class LastCookHarness {
  new _(this.firestore, this.cipher, this.now) {
    repository = RecipeLastCookRepository(
      scope: (householdId: 'h1', firestore: firestore, cipher: cipher),
    );
    service = RecipeLastCookService(repository: repository, clock: () => now);
  }

  /// Opens the household with a fresh key.
  static Future<LastCookHarness> open({ServerFirestore? firestore}) async =>
      LastCookHarness._(
        firestore ?? ServerFirestore(),
        PayloadCipher(await PayloadCipher.newDataKey()),
        DateTime.utc(2026, 12, 23, 12),
      );

  /// The database.
  final ServerFirestore firestore;

  /// The household key.
  final PayloadCipher cipher;

  /// The time of the next write.
  DateTime now;

  /// The repository under test.
  late final RecipeLastCookRepository repository;

  /// The service under test.
  late final RecipeLastCookService service;

  SealedCollection get _sealed =>
      SealedCollection(firestore.collection(lastCooksPath), cipher: cipher);

  /// Lets background writes land.
  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await pumpEventQueue();
    }
  }

  /// Records a cooking that ended with "Fertig".
  Future<void> record(
    CookRun run,
    List<PreparedMeal> meals, {
    String? recipeId,
  }) async {
    await service.record(
      recipeId: recipeId ?? run.recipeId!,
      run: run,
      meals: meals,
    );
    await settle();
  }

  /// Every readable last cooking.
  Future<List<RecipeLastCook>> all() =>
      repository.watchAll().first.timeout(const Duration(seconds: 5));

  /// The last cooking of [recipeId] (newest), or null.
  Future<RecipeLastCook?> newest(String recipeId) async => (await repository
      .watchAll()
      .map(newestLastCookPerRecipe)
      .first)[recipeId];

  /// The own last cooking of [recipeId] and [versionId] (null = original).
  Future<RecipeLastCook?> own(String recipeId, [String? versionId]) =>
      repository.own(recipeId: recipeId, versionId: versionId);

  /// How many documents the collection holds, readable or not.
  Future<int> documentCount() async =>
      (await firestore.collection(lastCooksPath).get()).docs.length;

  /// The raw stored documents have only the encrypted `payload`.
  Future<List<Map<String, dynamic>>> rawDocuments() async => [
    for (final doc in (await firestore.collection(lastCooksPath).get()).docs)
      doc.data(),
  ];

  /// Opens the stored document of [recipeId] (payload key `recipe_id`),
  /// lets [change] edit its JSON, and stores it again under the same id,
  /// sealed with [sealedWith] (the household key by default).
  Future<void> tamper(
    String recipeId,
    void Function(Map<String, dynamic> json) change, {
    PayloadCipher? sealedWith,
  }) async {
    final docs = (await firestore.collection(lastCooksPath).get()).docs;
    for (final doc in docs) {
      final json = await _sealed.open(doc);
      if (json?['recipe_id'] != recipeId) continue;
      change(json!);
      final sealer = sealedWith == null
          ? _sealed
          : SealedCollection(
              firestore.collection(lastCooksPath),
              cipher: sealedWith,
            );
      await doc.reference.set(await sealer.seal(doc.id, json));
      return;
    }
    throw StateError('no stored last cooking of $recipeId');
  }

  /// A last cooking of [recipeId] and [versionId] cooked at [cookedAt] with
  /// [kcal] in total for [portions] portions in one meal.
  RecipeLastCook model(
    String recipeId, {
    required DateTime cookedAt,
    String? versionId,
    double kcal = 700,
    int portions = 1,
    String cookingId = 'c1',
    List<String> steps = const [],
    int? basePortions,
    List<RecipeLastCookLine> lines = const [],
  }) => RecipeLastCook(
    recipeId: recipeId,
    versionId: versionId,
    cookedAt: cookedAt,
    cookingId: cookingId,
    runPortions: portions,
    meals: [
      RecipeLastCookMeal(
        mealId: '$cookingId-m',
        portions: portions,
        inPieces: false,
      ),
    ],
    total: NutritionFacts(kcal: kcal),
    steps: steps,
    basePortions: basePortions,
    lines: lines,
  );

  /// Saves [last] through the repository and waits until it landed.
  Future<void> save(RecipeLastCook last) async {
    await repository.save(last);
    await settle();
  }
}

/// A line of the recipe with real text, as the cook sees it.
CookRunLine textLine(
  String id,
  String text, {
  CookLineOrigin origin = CookLineOrigin.recipe,
  LineSettlement settlement = const LineOpen(),
  int? amount,
  TemplateIngredientUnit? unit,
  int? weighed,
  List<String> addedItemIds = const [],
}) => CookRunLine(
  id: id,
  text: text,
  origin: origin,
  conversion: null,
  amount: amount,
  amountPortions: amount == null ? null : 4,
  amountUnit: unit,
  settlement: settlement,
  weighed: weighed,
  potId: null,
  addedItemIds: addedItemIds,
);

/// What a line of a last cooking keeps, as plain values.
typedef KeptLine = ({
  String text,
  int? index,
  int? amount,
  String? unit,
  String? food,
  String? state,
});

/// The lines of [last] as plain values.
List<KeptLine> keptLines(RecipeLastCook last) => [
  for (final line in last.lines)
    (
      text: line.text,
      index: line.index,
      amount: line.amount,
      unit: line.unit?.name,
      food: line.food,
      state: line.state?.name,
    ),
];

/// Values of [last] per portion as plain numbers (null = unknown).
Map<String, double?> perPortion(RecipeLastCook last) {
  final p = last.perPortion;
  return {
    'kcal': p.kcal,
    'protein': p.protein,
    'carbs': p.carbs,
    'fat': p.fat,
    'saturatedFat': p.saturatedFat,
    'sugar': p.sugar,
    'fiber': p.fiber,
    'salt': p.salt,
  };
}
