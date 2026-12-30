import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/ref_while_alive.dart';
import 'package:yamt/features/calories/application/calorie_entry_day_change.dart';
import 'package:yamt/features/calories/application/calorie_entry_saver.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_entry_amount_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_entry_delete_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_same_food_service.dart';
import 'package:yamt/features/inventory/domain/inventory_plan_pack.dart';

part 'diary_entry_change_controller.g.dart';

/// Saves, changes, and deletes logged diary entries. An entry that took
/// stock moves it with a changed amount and can give it back on delete.
@riverpod
class DiaryEntryChangeController extends _$DiaryEntryChangeController {
  @override
  FutureOr<void> build() {}

  /// Saves [entry].
  ///
  /// [previousDay] is the day the entry was logged on before; when it is
  /// earlier than the new day, the days from it on count as changed too.
  Future<bool> save(CalorieEntry entry, {DateTime? previousDay}) =>
      ref.whileAlive(calorieEntrySaverProvider, (saver) async {
        final dayChange = ref.read(calorieEntryDayChangeProvider);
        final saved = await saver(entry);
        if (saved &&
            previousDay != null &&
            previousDay.isBefore(entry.loggedAt)) {
          await dayChange(previousDay);
        }
        return saved;
      });

  /// Moves the eaten entries with [entryIds] to the meal [mealType]. Changes
  /// them as they are stored now, which may be newer than what the diary
  /// shows, and returns them as they were before, without those that are
  /// gone. When one of them cannot be read or saved, the others go back and
  /// this returns null.
  Future<List<CalorieEntry>?> moveToMeal(
    Iterable<String> entryIds,
    MealType mealType,
  ) async {
    final List<CalorieEntry> entries;
    try {
      entries = await _stored(entryIds);
    } on Object {
      // The repository logged why.
      return null;
    }
    final saved = await _saveInMeal(entries, mealType);
    return saved ? entries : null;
  }

  Future<List<CalorieEntry>> _stored(Iterable<String> entryIds) =>
      ref.whileAlive(
        calorieLogRepositoryProvider,
        (repository) async => [
          for (final id in entryIds)
            ?repository.cachedById(id) ?? await repository.getById(id),
        ],
      );

  Future<bool> _saveInMeal(List<CalorieEntry> entries, MealType mealType) =>
      ref.whileAlive(calorieEntrySaverProvider, (saver) async {
        final now = ref.read(clockProvider)();
        for (final (index, entry) in entries.indexed) {
          if (!await saver(
            entry.copyWith(mealType: mealType, updatedAt: now),
          )) {
            for (final moved in entries.take(index)) {
              await saver(moved);
            }
            return false;
          }
        }
        return true;
      });

  /// Saves all [entries] as they are. Returns false when one of them could
  /// not be saved.
  Future<bool> saveAll(List<CalorieEntry> entries) =>
      ref.whileAlive(calorieEntrySaverProvider, (saver) async {
        var saved = true;
        for (final entry in entries) {
          saved = await saver(entry) && saved;
        }
        return saved;
      });

  /// Saves [repeated], a food eaten again without taking stock.
  Future<bool> eatAgainWithoutStock(CalorieEntry repeated) => ref.whileAlive(
    inventorySameFoodServiceProvider,
    (service) => service.eatAgainWithoutStock(repeated),
  );

  /// The Vorrat packs that [entry]'s food can be eaten again from, in
  /// eating order.
  Future<List<InventoryPack>> loadPacksToRepeat(CalorieEntry entry) =>
      ref.whileAlive(
        inventorySameFoodServiceProvider,
        (service) => service.loadPacksToRepeat(entry),
      );

  /// Saves [repeated] with the stock of [pack]. Returns null when nothing
  /// was saved.
  Future<InventoryEatAgainResult?> eatAgain(
    CalorieEntry repeated,
    InventoryPack pack,
  ) => ref.whileAlive(
    inventorySameFoodServiceProvider,
    (service) => service.eatAgain(repeated, pack),
  );

  /// Stores [entry] with [amount] and moves its stock with it.
  Future<InventoryEntryAmountChange> changeAmount(
    CalorieEntry entry,
    double amount,
  ) => ref.whileAlive(
    inventoryEntryAmountServiceProvider,
    (service) => service.changeAmount(entry, amount),
  );

  /// Whether removing [entry] has stock to ask about.
  Future<bool> tookStock(CalorieEntry entry) => ref.whileAlive(
    inventoryEntryDeleteServiceProvider,
    (service) => service.tookStock(entry),
  );

  /// Whether the stock that [entry] took can still go back.
  Future<bool> canRestoreSource(CalorieEntry entry) => ref.whileAlive(
    inventoryEntryDeleteServiceProvider,
    (service) => service.canRestoreSource(entry),
  );

  /// Deletes [entry]; with [restoreToInventory], gives its stock back.
  Future<CalorieEntryDeleteResult> delete(
    CalorieEntry entry, {
    required bool restoreToInventory,
  }) => ref.whileAlive(
    inventoryEntryDeleteServiceProvider,
    (service) => service.delete(entry, restoreToInventory: restoreToInventory),
  );

  /// Undoes [delete]. Returns false when nothing was saved.
  Future<bool> undoDelete(
    CalorieEntry entry, {
    required bool restoredToInventory,
  }) => ref.whileAlive(
    inventoryEntryDeleteServiceProvider,
    (service) =>
        service.undoDelete(entry, restoredToInventory: restoredToInventory),
  );
}
