import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_product_cache_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/'
    'recipe_photo_card.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../test/features/calories/support/fake_calories_repositories.dart';
import '../../test/features/calories/support/fake_planned_entry_repository.dart';
import '../../test/helpers/fake_prepared_meal_repository.dart';
import '../../test/helpers/fake_prepared_meal_template_repository.dart';
import '../../test/support/prepared_meal_test_data.dart';

const _openKey = Key('open_meal_eat_page');
const _confirmKey = Key('eat_dock_main_button');
final _now = DateTime(2026, 12, 20, 12);

/// The commit store of a logged meal: it saves the entry in the diary, which
/// the test reads.
class _MealDiaryStore implements PreparedMealCalorieEntryCommitStore {
  const new(this.diary);

  final FakeCalorieLogRepository diary;

  @override
  Future<bool> saveEntryAndRetakePreparedMeals({required CalorieEntry entry}) =>
      commitEntryAndPreparedMeal(entry: entry);

  @override
  Future<bool> commitEntryAndPreparedMeal({required CalorieEntry entry}) async {
    await diary.saveEntry(entry);
    return true;
  }

  @override
  Future<CalorieEntryDeleteResult> deleteEntryAndRestorePreparedMeal({
    required CalorieEntry entry,
  }) => throw UnimplementedError('Not used by this test.');
}

/// The last cookings of the household, delivered like a database does: a
/// moment after the first listener.
class _LastCooks extends RecipeLastCookRepository {
  new(this._cooks) : super(scope: null);

  final List<RecipeLastCook> _cooks;

  @override
  Stream<List<RecipeLastCook>> watchAll() async* {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    yield _cooks;
  }
}

PreparedMeal _recipe() => preparedMealTestData(
  id: 'linsen',
  name: 'Linsensuppe',
).copyWith(recipeIngredients: const ['200 g Linsen']);

/// A page with one button that opens the eat page of the meal "c1-m", which
/// the last cooking of the recipe "linsen" made.
Future<FakeCalorieLogRepository> _pumpPage(WidgetTester tester) async {
  final meal = preparedMealTestData(id: 'c1-m', name: 'Linsensuppe');
  final meals = FakePreparedMealRepository(meals: [meal]);
  final log = FakeCalorieLogRepository();
  addTearDown(log.dispose);
  final lastCook = RecipeLastCook(
    recipeId: 'linsen',
    versionId: null,
    cookedAt: _now,
    cookingId: 'c1',
    runPortions: 1,
    meals: [RecipeLastCookMeal(mealId: 'c1-m', portions: 1, inPieces: false)],
    total: const NutritionFacts(kcal: 700),
    lines: const [],
  );
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      preparedMealRepositoryProvider.overrideWithValue(meals),
      preparedMealTemplateRepositoryProvider.overrideWithValue(
        FakePreparedMealTemplateRepository(templates: [_recipe()]),
      ),
      recipeLastCookRepositoryProvider.overrideWithValue(
        _LastCooks([lastCook]),
      ),
      calorieLogRepositoryProvider.overrideWithValue(log),
      calorieSettingsRepositoryProvider.overrideWithValue(
        FakeCalorieSettingsRepository(),
      ),
      calorieProductCacheRepositoryProvider.overrideWithValue(
        FakeCalorieProductCacheRepository(),
      ),
      plannedEntryRepositoryProvider.overrideWithValue(
        FakePlannedEntryRepository(),
      ),
      preparedMealCalorieEntryCommitStoreProvider.overrideWithValue(
        _MealDiaryStore(log),
      ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                key: _openKey,
                onPressed: () =>
                    PreparedMealEatFlow.eat(context: context, meal: meal),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return log;
}

Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  required String description,
}) async {
  for (var step = 0; step < 100; step++) {
    if (condition()) return;
    await tester.pump(const Duration(milliseconds: 50));
  }
  throw TestFailure('Timed out waiting for $description.');
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byKey(_openKey));
  await _pumpUntil(
    tester,
    () => find.byKey(_confirmKey).evaluate().isNotEmpty,
    description: 'the eat page',
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('"Später" takes the photo card away and the meal is still '
      'logged; the next eat page asks again', (tester) async {
    final log = await _pumpPage(tester);

    await _open(tester);
    await _pumpUntil(
      tester,
      () => find.byKey(RecipePhotoCard.cardKey).evaluate().isNotEmpty,
      description: 'the photo card',
    );
    expect(find.byKey(RecipePhotoCard.yesKey), findsOneWidget);

    await tester.tap(find.byKey(RecipePhotoCard.laterKey));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(RecipePhotoCard.cardKey), findsNothing);

    await tester.ensureVisible(find.byKey(_confirmKey));
    await tester.tap(find.byKey(_confirmKey));
    await _pumpUntil(
      tester,
      () => log.entries.length == 1,
      description: 'the meal to be logged',
    );
    await _pumpUntil(
      tester,
      () => find.byKey(_confirmKey).evaluate().isEmpty,
      description: 'the eat page to close',
    );

    await _open(tester);
    await _pumpUntil(
      tester,
      () => find.byKey(RecipePhotoCard.cardKey).evaluate().isNotEmpty,
      description: 'the photo card on the next eat page',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('logging the meal without an answer to the card works', (
    tester,
  ) async {
    final log = await _pumpPage(tester);

    await _open(tester);
    await _pumpUntil(
      tester,
      () => find.byKey(RecipePhotoCard.cardKey).evaluate().isNotEmpty,
      description: 'the photo card',
    );
    await tester.ensureVisible(find.byKey(_confirmKey));
    await tester.tap(find.byKey(_confirmKey));
    await _pumpUntil(
      tester,
      () => log.entries.length == 1,
      description: 'the meal to be logged',
    );

    expect(tester.takeException(), isNull);
  });
}
