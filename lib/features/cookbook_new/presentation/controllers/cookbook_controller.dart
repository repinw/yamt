import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/inventory/application/ingredient_inventory_matcher.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';

part 'cookbook_controller.g.dart';

/// Watches the saved Vorlagen and recipes of the household.
@riverpod
Stream<List<PreparedMeal>> cookbookTemplates(Ref ref) {
  return ref.watch(preparedMealTemplateRepositoryProvider).watchAll();
}

/// Holds the Kochbuch overview and rebuilds it when cook runs, templates,
/// meals, or the Vorrat change.
@riverpod
class CookbookController extends _$CookbookController {
  @override
  Future<CookbookOverview> build(String localeCode) async {
    // Start all loads before awaiting one, so they run side by side.
    final runsFuture = ref.watch(cookRunsProvider.future)..ignore();
    final templatesFuture = ref.watch(cookbookTemplatesProvider.future)
      ..ignore();
    final mealsFuture = ref.watch(preparedMealsProvider.future)..ignore();
    final itemsFuture = ref.watch(inventoryItemsProvider.future)..ignore();
    final userId = ref.watch(authStateChangesProvider).asData?.value?.uid;
    final now = ref.watch(clockProvider)();
    final runs = await runsFuture;
    final templates = await templatesFuture;
    final meals = await mealsFuture;
    final items = await itemsFuture;
    // Many Vorlagen share foods; each food is matched against the Vorrat once.
    final inStockByFood = <String, bool>{};
    return CookbookOverview.fromMeals(
      runs: runs,
      userId: userId,
      now: now,
      savedTemplates: templates,
      meals: meals,
      isInStock: (food) => inStockByFood.putIfAbsent(
        food,
        () => hasInventoryItemForIngredient(
          ingredient: food,
          inventoryItems: items,
          localeCode: localeCode,
        ),
      ),
    );
  }

  /// Loads the cook runs, templates, meals, and Vorrat again after a
  /// failure.
  void retry() {
    ref
      ..invalidate(cookRunsProvider)
      ..invalidate(cookbookTemplatesProvider)
      ..invalidate(preparedMealsProvider)
      ..invalidate(inventoryItemsProvider);
  }

  /// Removes the saved Vorlage or recipe [template] from the Kochbuch. Its
  /// images stay, and meals cooked from it stay in the Vorrat. Returns
  /// whether it worked.
  Future<bool> remove(PreparedMeal template) =>
      _write('remove', (templates) => templates.delete(template.id));

  /// Saves [template] back as [remove] found it: the same id and content,
  /// with its image references. Returns whether it worked.
  Future<bool> restore(PreparedMeal template) =>
      _write('restore', (templates) => templates.save(template));

  Future<bool> _write(
    String action,
    Future<bool> Function(PreparedMealTemplateRepository templates) write,
  ) async {
    // The undo may run after the Kochbuch closed.
    final link = ref.keepAlive();
    try {
      return await write(ref.read(preparedMealTemplateRepositoryProvider));
    } on Object catch (error, stackTrace) {
      log(
        'Failed to $action the template.',
        name: 'CookbookController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      link.close();
    }
  }
}
