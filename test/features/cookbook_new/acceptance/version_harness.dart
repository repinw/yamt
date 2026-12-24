// Shared setup of the Fassung tests (#1028, step 2) that needs the new code:
// the household with its version repository and service, the fake AI, and the
// builders of edits. Until the builder adds the agreed names (see the report
// of the tester), every file that imports this one does not compile, and
// that is the red of those files.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_version_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';

import '../../../helpers/fake_cook_run_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/fake_vorrat_lists.dart';
import 'version_fixtures.dart';
import 'version_store.dart';

export 'version_fixtures.dart';
export 'version_store.dart';

/// The household of a Fassung test: the recipes in the Kochbuch, the versions
/// in their encrypted collection, and the AI of both kinds as fakes.
class VersionApp {
  new _(
    this.container,
    this.store,
    this.templates,
    this.estimates,
    this.assignments,
  );

  /// Opens the household with [recipes] in the Kochbuch. [store] is the
  /// Firestore of the versions; the default is a plain one. [repository] is
  /// the version repository the app uses; the default reads [store].
  static Future<VersionApp> open({
    List<PreparedMeal> recipes = const [],
    VersionStore? store,
    RecipeVersionRepository? repository,
  }) async {
    final estimates = FakeVersionEstimates();
    final assignments = FakeVersionAssignments();
    final versionStore = store ?? await VersionStore.open();
    final templates = FakePreparedMealTemplateRepository(templates: recipes);
    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
        recipeVersionRepositoryProvider.overrideWithValue(
          repository ?? RecipeVersionRepository(scope: versionStore.scope),
        ),
        recipeEstimateRepositoryProvider.overrideWithValue(estimates),
        recipeAssignmentRepositoryProvider.overrideWithValue(assignments),
        clockProvider.overrideWithValue(() => versionNow),
        authStateChangesProvider.overrideWith(
          (ref) => Stream.value(FakeSignedInUser('uid-1')),
        ),
        cookRunRepositoryProvider.overrideWithValue(FakeCookRunRepository()),
        preparedMealRepositoryProvider.overrideWithValue(
          FakePreparedMealRepository(),
        ),
        inventoryItemsProvider.overrideWith(
          () => FakeInventoryItems(
            Stream.multi((l) => l.add(const <InventoryItem>[])),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return VersionApp._(
      container,
      versionStore,
      templates,
      estimates,
      assignments,
    );
  }

  final ProviderContainer container;
  final VersionStore store;
  final FakePreparedMealTemplateRepository templates;
  final FakeVersionEstimates estimates;
  final FakeVersionAssignments assignments;

  RecipeVersionRepository get versions =>
      container.read(recipeVersionRepositoryProvider);

  RecipeVersionService get service =>
      container.read(recipeVersionServiceProvider);

  /// What the Firestore holds of the versions, opened.
  Future<List<RecipeVersion>> stored() => versions.readAll();

  /// Waits for the AI calls that a save started, and for their writes.
  Future<void> settle() async {
    for (var i = 0; i < 4; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
  }
}

/// A version of [recipe] with the lines, steps, portions, and values it has
/// now, as the Original's copy that a save makes.
RecipeVersion versionOf(
  PreparedMeal recipe, {
  required String id,
  required String name,
  DateTime? createdAt,
  List<String?>? originals,
}) => RecipeVersion(
  id: id,
  recipeId: recipe.id,
  name: name,
  createdAt: createdAt ?? versionNow,
  updatedAt: versionNow,
  portions: recipe.totalPortions,
  ingredients: recipe.recipeIngredients,
  originals: originals ?? recipe.recipeIngredients,
  steps: recipe.recipeInstructions,
  ignoredIngredients: recipe.ignoredRecipeIngredients,
  lineWeights: recipe.recipeLineWeights,
  amountConversions: recipe.recipeIngredientAmountConversions,
  estimate: recipe.recipeEstimate,
  assignment: recipe.recipeAiAssignment,
);

/// Every line of [base] as it is: the edits of a page where nothing changed.
List<RecipeVersionLineEdit> keepAll(PreparedMeal base) => [
  for (final (i, line) in base.recipeIngredients.indexed)
    RecipeVersionLineEdit(text: line, baseIndex: i, factor: 1),
];

/// The edits of [base] after the changes of the cook: the lines in [amount]
/// (index to the new text and the factor new amount / old amount), the lines
/// in [remove] gone, the lines in [swap] (index to the new text) swapped,
/// and the texts in [add] added at the end.
List<RecipeVersionLineEdit> editLines(
  PreparedMeal base, {
  Map<int, (String, double)> amount = const {},
  Set<int> remove = const {},
  Map<int, String> swap = const {},
  List<String> add = const [],
}) => [
  for (final (i, line) in base.recipeIngredients.indexed)
    if (!remove.contains(i))
      if (amount[i] case (final text, final factor))
        RecipeVersionLineEdit(text: text, baseIndex: i, factor: factor)
      else if (swap[i] case final text?)
        RecipeVersionLineEdit(text: text, baseIndex: i)
      else
        RecipeVersionLineEdit(text: line, baseIndex: i, factor: 1),
  for (final text in add) RecipeVersionLineEdit(text: text),
];

/// The content of the edits on [base]; steps and portions stay as they are
/// unless given.
RecipeVersionContent contentOf(
  PreparedMeal base,
  List<RecipeVersionLineEdit> lines, {
  List<String>? steps,
  int? portions,
  List<String?>? baseOriginals,
}) => recipeVersionContent(
  base: base,
  lines: lines,
  steps: steps ?? base.recipeInstructions,
  portions: portions ?? base.totalPortions,
  baseOriginals: baseOriginals,
);

/// Every raw document of [before] is the same in [after].
void expectSameRaw(
  Map<String, Map<String, dynamic>> after,
  Map<String, Map<String, dynamic>> before,
) {
  for (final MapEntry(:key, :value) in before.entries) {
    expect(after[key], value, reason: 'version $key changed');
  }
}
