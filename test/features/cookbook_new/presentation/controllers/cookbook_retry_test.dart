import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_controller.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';

import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../../helpers/fake_signed_in_user.dart';
import '../../../../support/prepared_meal_test_data.dart';
import '../../../inventory/support/live_list_fakes.dart';
import '../../../recipes/cook_run_fixtures.dart';

/// The Kochbuch loads the runs, the Vorrat items and the Vorrat meals; a
/// failure of any of them is cured by [CookbookController.retry]. Driven
/// through the repositories only.
void main() {
  late FlakyInventoryItemRepository items;
  late LivePreparedMealRepository meals;
  late FlakyCookRunRepository runs;
  late ProviderContainer container;

  setUp(() {
    items = FlakyInventoryItemRepository();
    meals = LivePreparedMealRepository(
      meals: [
        preparedMealTestData(id: 'free')
            .copyWith(pendingRecipeIngredients: const ['500 g Chicken']),
      ],
    );
    runs = FlakyCookRunRepository(runs: [buildCookRun()]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authStateChangesProvider.overrideWith(
          (ref) => Stream.value(FakeSignedInUser('uid-1')),
        ),
        cookRunRepositoryProvider.overrideWithValue(runs),
        inventoryItemRepositoryProvider.overrideWithValue(items),
        preparedMealRepositoryProvider.overrideWithValue(meals),
        preparedMealTemplateRepositoryProvider.overrideWithValue(
          FakePreparedMealTemplateRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<void> settled() async {
    final provider = cookbookControllerProvider('en');
    addTearDown(container.listen(provider, (_, _) {}).close);
    for (var i = 0; i < 20 && container.read(provider).isLoading; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> expectRetryCures(void Function(bool failing) setFailing) async {
    final provider = cookbookControllerProvider('en');
    setFailing(true);
    await settled();
    expect(container.read(provider).hasError, isTrue);

    setFailing(false);
    container.read(provider.notifier).retry();
    await settled();

    final overview = container.read(provider).requireValue;
    expect(overview.runs.single.run.id, 'recipe-t1');
    expect(overview.openMeals.single.id, 'free');
  }

  test('retry reloads the Kochbuch after the Vorrat items failed', () {
    return expectRetryCures((failing) => items.failing = failing);
  });

  test('retry reloads the Kochbuch after the Vorrat meals failed', () {
    return expectRetryCures((failing) => meals.failing = failing);
  });

  test('retry reloads the Kochbuch after the cook runs failed', () {
    return expectRetryCures((failing) => runs.failing = failing);
  });
}
