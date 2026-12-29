// Shared setup of the tests of what the recipe page shows (#1028, step 3):
// the household with a Vorrat, running cookings, and versions, the Fassungen
// the criteria name, and the cooking that starts from them. It imports only
// code that exists, so the analyzer checks it fully.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/data/recipe_version_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/fake_vorrat_lists.dart';
import 'shown_fixtures.dart';
import 'version_harness.dart';

export 'shown_fixtures.dart';
export 'version_harness.dart';

/// The household of a test of the shown recipe: `recipes` in the Kochbuch,
/// `versions` stored for them, `runs` running, and `items` in the Vorrat.
/// The page is open unless `keepDraft` is off.
class ShownApp {
  new _(
    this.container,
    this.store,
    this.templates,
    this.estimates,
    this.assignments,
    this.cookRuns,
  );

  static Future<ShownApp> open({
    List<PreparedMeal>? recipes,
    List<RecipeVersion> versions = const [],
    List<CookRun> runs = const [],
    List<InventoryItem> items = const [],
    VersionStore? store,
    bool keepDraft = true,
    List<Override> extraOverrides = const [],
    FakeCookRunRepository? cookRunRepository,
    bool holdsEstimates = false,
  }) async {
    final versionStore = store ?? await VersionStore.open();
    final seeding = RecipeVersionRepository(scope: versionStore.scope);
    for (final version in versions) {
      await seeding.save(version);
    }
    final estimates = FakeVersionEstimates();
    if (holdsEstimates) estimates.hold();
    final assignments = FakeVersionAssignments();
    final templates = FakePreparedMealTemplateRepository(
      templates: recipes ?? [originalRecipe()],
    );
    final cookRuns = cookRunRepository ?? FakeCookRunRepository(runs: runs);
    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
        recipeVersionRepositoryProvider.overrideWithValue(
          RecipeVersionRepository(scope: versionStore.scope),
        ),
        recipeEstimateRepositoryProvider.overrideWithValue(estimates),
        recipeAssignmentRepositoryProvider.overrideWithValue(assignments),
        clockProvider.overrideWithValue(() => versionNow),
        authStateChangesProvider.overrideWith(
          (ref) => Stream.value(FakeSignedInUser('uid-1')),
        ),
        cookRunRepositoryProvider.overrideWithValue(cookRuns),
        preparedMealRepositoryProvider.overrideWithValue(
          FakePreparedMealRepository(),
        ),
        inventoryItemsProvider.overrideWith(
          () => FakeInventoryItems(
            Stream.multi((listener) => listener.add(items)),
          ),
        ),
        ...extraOverrides,
      ],
    );
    addTearDown(container.dispose);
    // [keepDraft]: what the cook chose on the page stays between two reads
    // of the test; a test of a closed page leaves it off.
    if (keepDraft) {
      addTearDown(
        container.listen(recipeControllerProvider(recipeId), (_, _) {}).close,
      );
    }
    return ShownApp._(
      container,
      versionStore,
      templates,
      estimates,
      assignments,
      cookRuns,
    );
  }

  final ProviderContainer container;
  final VersionStore store;
  final FakePreparedMealTemplateRepository templates;
  final FakeVersionEstimates estimates;
  final FakeVersionAssignments assignments;
  final FakeCookRunRepository cookRuns;

  RecipeVersionRepository get versions =>
      container.read(recipeVersionRepositoryProvider);

  /// Waits for the streams and the AI calls to settle.
  Future<void> settle() async {
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
  }
}

/// The value of `provider` once it has data and does not load; fails when it
/// loads for a second. The listener is closed again, so a provider that
/// disposes itself can do so.
Future<T> loaded<T>(
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider,
) async {
  final subscription = container.listen(provider, (_, _) {});
  try {
    for (var i = 0; i < 100; i++) {
      final value = subscription.read();
      if (value.hasError) fail('$provider failed: ${value.error}');
      if (value.hasValue && !value.isLoading) return value.value as T;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('$provider stayed loading');
  } finally {
    subscription.close();
  }
}

/// Every state that `provider` has, from the first read on, until `close`.
class Collected<T> {
  new(this._subscription, this.states);

  final ProviderSubscription<AsyncValue<T>> _subscription;
  final List<AsyncValue<T>> states;

  /// The data states, never a loading one.
  Iterable<T> get data => [
    for (final state in states)
      if (state.hasValue && !state.isLoading) state.value as T,
  ];

  void close() => _subscription.close();
}

Collected<T> collect<T>(
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider,
) {
  final states = <AsyncValue<T>>[];
  final subscription = container.listen(
    provider,
    (_, next) => states.add(next),
    fireImmediately: true,
  );
  addTearDown(subscription.close);
  return Collected(subscription, states);
}
