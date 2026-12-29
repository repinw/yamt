import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/application/calorie_overview_revision_provider.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/calories/domain/calorie_nutrient_details.dart';
import 'package:yamt/features/calories/domain/combined_calorie_entry.dart';
import 'package:yamt/features/inventory/application/prepared_meal_diary_entry.dart';
import 'package:yamt/features/inventory/data/prepared_meal_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/domain/eat_meal_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_exceptions.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'recipe_plan_take_service.g.dart';

/// The portions, or pieces, the cook took from one `meal`.
typedef TakenMeal = ({PreparedMeal meal, int portions});

/// The nutrients of all of [taken] together; one that a meal lacks is
/// unknown.
NutritionFacts takenMealFacts(List<TakenMeal> taken) {
  final facts = [
    for (final (:meal, :portions) in taken)
      EatMealNutrition.ofPreparedMeal(
        meal,
        portions / meal.totalPortions,
      ).total,
  ];
  return NutritionFacts.fromNutrients(
    (nutrient) => facts.every((f) => nutrient.of(f) != null)
        ? facts.map((f) => nutrient.of(f)!).sum
        : null,
  );
}

// The values of [facts] that are only a minimum, because a food of a meal in
// [taken] does not list them.
Set<Nutrient> _takenAtLeast(List<TakenMeal> taken, NutritionFacts facts) => {
  for (final (:meal, :portions) in taken)
    ...EatMealNutrition.ofPreparedMeal(
      meal,
      portions / meal.totalPortions,
    ).incomplete.where((nutrient) => nutrient.of(facts) != null),
};

/// The take service.
@riverpod
RecipePlanTakeService recipePlanTakeService(Ref ref) => RecipePlanTakeService(
  plans: ref.watch(plannedEntryRepositoryProvider),
  mealStore: ref.watch(preparedMealCalorieEntryCommitStoreProvider),
  saver: ref.watch(calorieEntrySaverProvider),
  overviewRevision: ref.watch(calorieOverviewRevisionProvider.notifier),
  clock: ref.watch(clockProvider),
);

/// Turns a recipe plan of a cooking with several meals, or a meal in pieces,
/// into one diary entry of what the cook took.
class RecipePlanTakeService {
  /// Creates the service.
  const new({
    required this._plans,
    required this._mealStore,
    required this._saver,
    required this._overviewRevision,
    required this._clock,
  });

  final PlannedEntryRepository _plans;
  final PreparedMealCalorieEntryCommitStore? _mealStore;
  final CalorieEntrySaver _saver;
  final CalorieOverviewRevision _overviewRevision;
  final DateTime Function() _clock;

  /// Eats [taken], which must not be empty, for [plan] on its day, in
  /// [mealType] or else its own meal, and takes it from the meals in one
  /// write. Throws when nothing was saved; the plan then stays as it was. A
  /// plan without a meal needs [mealType].
  Future<CalorieEntry> accept(
    CalorieEntry plan,
    List<TakenMeal> taken, {
    MealType? mealType,
  }) async {
    final eaten = plan.copyWith(mealType: mealType);
    if (eaten.isWithoutMeal) {
      throw PlanAcceptFailedException('The plan ${plan.id} has no meal.');
    }
    final entry = _entry(eaten, taken);
    final store = _mealStore;
    // The plan goes first, so the diary never counts it twice.
    await _plans.deletePlannedEntry(plan.id);
    try {
      if (store == null ||
          !await _saver(
            entry,
            persistEntry: (entry) =>
                store.commitEntryAndPreparedMeal(entry: entry),
          )) {
        throw PlanAcceptFailedException('The plan ${plan.id} was not eaten.');
      }
      return entry;
    } on Object {
      await _plans.savePlannedEntry(plan);
      rethrow;
    } finally {
      _overviewRevision.markChanged();
    }
  }

  CalorieEntry _entry(CalorieEntry plan, List<TakenMeal> taken) {
    final now = _clock();
    if (taken case [final only]) {
      final entry = buildConsumedPreparedMealCalorieEntry(
        meal: only.meal,
        consumedPortions: only.portions,
        mealType: plan.mealType,
        now: _clock,
        nextEntryId: const Uuid().v4,
        loggedDay: plan.loggedAt,
        estimated: plan.nutritionEstimated,
      );
      if (entry == null) {
        throw PlanAcceptFailedException('The meal ${only.meal.id} is empty.');
      }
      return entry;
    }
    final facts = takenMealFacts(taken);
    final details = CalorieNutrientDetails(
      per100SaturatedFat: facts.saturatedFat,
      per100PolyunsaturatedFat: facts.polyunsaturatedFat,
      per100Sugar: facts.sugar,
      per100Fiber: facts.fiber,
      per100Salt: facts.salt,
      atLeast: _takenAtLeast(taken, facts),
    );
    return buildCombinedCalorieEntry(
      id: const Uuid().v4(),
      userId: '',
      mealType: plan.mealType,
      loggedAt: loggedAtOnDay(plan.loggedAt, now: now),
      now: now,
      imageUrl: plan.imageUrl,
      nutrientDetails: details.hasAnyValue ? details : null,
      components: [for (final one in taken) _component(one)],
    ).copyWith(
      name: plan.name,
      imageAssetId: plan.imageAssetId,
      nutritionEstimated: plan.nutritionEstimated,
    );
  }

  static CalorieEntryBundleComponent _component(TakenMeal one) {
    final (:meal, :portions) = one;
    final facts = takenMealFacts([one]);
    return CalorieEntryBundleComponent(
      name: meal.name,
      imageUrl: meal.imageUrl,
      amountLabel: '$portions ×',
      totalKcal: facts.kcal ?? 0,
      totalProtein: facts.protein ?? 0,
      totalCarbs: facts.carbs ?? 0,
      totalFat: facts.fat ?? 0,
      sourcePreparedMealId: meal.id,
      sourcePortions: portions,
    );
  }
}
