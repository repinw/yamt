import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_creation.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_editing.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_from_vorlage.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_mutation_models.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_writer.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_activity_event.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'prepared_meal_cooking_service.g.dart';

const _logName = 'PreparedMealCookingService';

/// The service that puts a Vorlage in the pot and finishes or discards a
/// meal in the pot.
@riverpod
PreparedMealCookingService preparedMealCookingService(Ref ref) {
  return PreparedMealCookingService(
    mealRepository: ref.watch(preparedMealRepositoryProvider),
    inventoryRepository: ref.watch(inventoryItemRepositoryProvider),
    stockRepository: ref.watch(mealStockRepositoryProvider),
    actor: ref.watch(inventoryActivityActorProvider),
    clock: ref.watch(clockProvider),
  );
}

/// Puts a Vorlage in the pot as a Vorrat meal and marks it as cooked later.
///
/// Foods with a Vorrat item take their amount from it; the others stay open
/// on the meal until the user fills them. The meal stays in the pot
/// until [PreparedMealCookingService.finishCooking].
class PreparedMealCookingService {
  /// Creates the service.
  const new({
    required this._mealRepository,
    required this._inventoryRepository,
    required this._stockRepository,
    required this._actor,
    required this._clock,
  });

  final PreparedMealRepository _mealRepository;
  final InventoryItemRepository _inventoryRepository;
  final MealStockRepository _stockRepository;
  final InventoryActivityActor? _actor;
  final DateTime Function() _clock;

  /// Puts a meal from the Vorlage [vorlage] for [portions] portions in the
  /// pot, with the amounts of [foods] taken from their Vorrat items; what
  /// they cannot supply stays open on the meal. A repository failure is
  /// rethrown; then nothing is written.
  Future<PreparedMealCreationResult> cookVorlage({
    required PreparedMeal vorlage,
    required int portions,
    required List<VorlageFood> foods,
  }) => PreparedMealCreation(writer: _writer).createPreparedMealFromVorlage(
    vorlage: vorlage,
    totalPortions: portions,
    foods: foods,
    inventoryRepository: _inventoryRepository,
  );

  /// Marks the meal [mealId] as cooked: it makes [totalPortions] portions, or
  /// pieces when [servedInPieces], and [potTareWeight] and [finalNetWeight]
  /// are set when the cook weighed the pot. A non-empty [name] renames the
  /// meal. Portions eaten so far keep their share. Returns the cooked meal.
  /// Throws when the meal is gone or no longer in the pot.
  Future<PreparedMeal> finishCooking({
    required String mealId,
    required int totalPortions,
    required bool servedInPieces,
    required int? potTareWeight,
    required int? finalNetWeight,
    String? name,
  }) async {
    final meals = await _mealRepository.readAllForChange();
    final meal = meals.firstWhere(
      (meal) => meal.id == mealId,
      orElse: () => throw StateError('Meal $mealId is gone.'),
    );
    if (!meal.isInPot) {
      // Another device already marked it as cooked.
      throw StateError('Meal $mealId is not in the pot.');
    }
    final newName = name?.trim() ?? '';
    final cooked = meal.copyWith(
      name: newName.isEmpty ? meal.name : newName,
      totalPortions: totalPortions,
      remainingPortions: meal.remainingRatio * totalPortions,
      potTareWeight: potTareWeight,
      finalNetWeight: finalNetWeight,
      servedInPieces: servedInPieces ? true : null,
      inPot: null,
      updatedAt: _clock(),
    );
    final saved = await _mealRepository.save(cooked);
    if (!saved) {
      throw StateError('Meal $mealId could not be saved.');
    }
    return cooked;
  }

  /// Discards the meal [mealId] before its "Gekocht" step: its foods go
  /// back to the Vorrat, the ones added only for this meal are deleted, and
  /// the meal is deleted. Throws when the meal is
  /// gone, already cooked, or the write fails.
  Future<void> discard(String mealId) async {
    final meals = await _mealRepository.readAllForChange();
    final meal = meals.firstWhere(
      (meal) => meal.id == mealId,
      orElse: () => throw StateError('Meal $mealId is gone.'),
    );
    if (!meal.isInPot) {
      throw StateError('Meal $mealId is not in the pot.');
    }
    final discarded = await PreparedMealEditing(writer: _writer)
        .unbundlePreparedMeal(
          mealId: mealId,
          inventoryRepository: _inventoryRepository,
          deletedItemIds: {
            for (final component in meal.components)
              if (component.isAddedForMeal) component.inventoryItemId,
          },
        );
    if (!discarded) {
      throw StateError('Meal $mealId could not be discarded.');
    }
  }

  PreparedMealWriter get _writer => PreparedMealWriter(
    meals: _mealRepository,
    stock: _stockRepository,
    actor: _actor,
    clock: _clock,
    logName: _logName,
    newMealsInPot: true,
  );
}
