// The household of the tests that start a cooking with a Fassung (#1028, F22):
// the cooking page's household plus the Fassungen of the Kochbuch, which the
// kochmodus reads itself. The container is the one of `KochmodusHarness` with
// one more override, the version repository, which may be held back.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/inventory/data/cooked_meal_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/data/recipe_version_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/kitchen_utensils/application/kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kochmodus/application/cook_run_shopping_service.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_writer.dart';

import '../../../helpers/fake_signed_in_user.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../shoppinglist/support/fake_shopping_list_repository.dart';
import '../application/cook_services_harness.dart';
import '../presentation/controllers/kochmodus_controller_harness.dart';

/// The recipe of the household (id `t1`, 4 portions): the lines
/// "200 g Reis" and "Salz", the step "Kochen".
const versionCookingRecipeId = 't1';

/// A Fassung of [recipeId] made at [kochmodusNow]: [ingredients] with the
/// Original's lines [originals], the [steps], the lines left out, and
/// the [estimate].
RecipeVersion cookVersion({
  required String id,
  String recipeId = versionCookingRecipeId,
  String name = 'Mit Hähnchenhack',
  int portions = 2,
  List<String> ingredients = const ['500 g Hähnchenhack', '200 g Reis'],
  List<String?> originals = const [null, '200 g Reis'],
  List<String> steps = const ['Hack anbraten', 'Reis kochen'],
  List<String> ignored = const [],
  Map<String, RecipeLineWeight> lineWeights = const {},
  Map<String, RecipeIngredientAmountConversion> amountConversions = const {},
  RecipeEstimate? estimate,
}) => RecipeVersion(
  id: id,
  recipeId: recipeId,
  name: name,
  createdAt: kochmodusNow,
  updatedAt: kochmodusNow,
  portions: portions,
  ingredients: ingredients,
  originals: originals,
  steps: steps,
  ignoredIngredients: ignored,
  lineWeights: lineWeights,
  amountConversions: amountConversions,
  estimate: estimate,
);

/// A version repository that answers only after `gate` completes, when
/// there is one: the Fassung that is still loading.
class _GatedVersions extends RecipeVersionRepository {
  new(Completer<void>? gate, {required super.scope}) : _gate = gate;

  final Completer<void>? _gate;

  @override
  Future<RecipeVersion?> load(String id) async {
    await _gate?.future;
    return await super.load(id);
  }

  @override
  Future<List<RecipeVersion>> readAll() async {
    await _gate?.future;
    return await super.readAll();
  }

  @override
  Stream<List<RecipeVersion>> watchAll() => _gate == null
      ? super.watchAll()
      : Stream.fromFuture(_gate.future).asyncExpand((_) => super.watchAll());
}

/// One household: the cooking services, the recipe `t1`, and the Fassungen.
class VersionCookingHarness {
  new _(this.cook, this.gate) {
    cook.templates.templates = [recipe];
    final scope = (
      householdId: 'h1',
      firestore: cook.firestore,
      cipher: cook.cipher,
    );
    versions = _GatedVersions(gate, scope: scope);
    lastCooks = RecipeLastCookRepository(scope: scope);
  }

  /// Opens the household. With [held] the Fassungen load only after
  /// [release].
  static Future<VersionCookingHarness> open({bool held = false}) async =>
      VersionCookingHarness._(
        await CookHarness.open(),
        held ? Completer<void>() : null,
      );

  /// The recipe `t1` as the Kochbuch has it.
  static final PreparedMeal recipe =
      preparedMealTestData(
        id: versionCookingRecipeId,
        name: 'Eintopf',
        totalPortions: 4,
      ).copyWith(
        recipeIngredients: const ['200 g Reis', 'Salz'],
        recipeInstructions: const ['Kochen'],
      );

  final CookHarness cook;
  final Completer<void>? gate;
  late final RecipeVersionRepository versions;

  /// The last cookings of the household: "Wie letztes Mal" reads them.
  late final RecipeLastCookRepository lastCooks;
  final states = <AsyncValue<KochmodusView?>>[];

  /// Lets the held Fassungen load.
  void release() => gate!.complete();

  /// The Fassung [version] is in the household's Kochbuch.
  Future<void> save(RecipeVersion version) => versions.save(version);

  late final ProviderContainer container = _container();

  ProviderContainer _container() {
    final shopping = FakeShoppingListRepository();
    addTearDown(shopping.dispose);
    final container = ProviderContainer(
      overrides: [
        cookRunRepositoryProvider.overrideWithValue(cook.runs),
        inventoryItemRepositoryProvider.overrideWithValue(cook.inventory),
        cookedMealRepositoryProvider.overrideWithValue(cook.meals),
        preparedMealTemplateRepositoryProvider.overrideWithValue(
          cook.templates,
        ),
        recipeVersionRepositoryProvider.overrideWithValue(versions),
        recipeLastCookRepositoryProvider.overrideWithValue(lastCooks),
        kitchenUtensilListProvider.overrideWith(
          (ref) => Stream.fromFuture(Future.value([utensil('pot-a')])),
        ),
        firebaseAuthProvider.overrideWithValue(
          FakeSignedInAuth(FakeSignedInUser('uid-1', displayName: 'Ada')),
        ),
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        clockProvider.overrideWithValue(() => kochmodusNow),
        cookRunShoppingServiceProvider.overrideWith(
          (ref) => CookRunShoppingService(
            runs: cook.runs,
            shopping: ShoppingListNamesService(
              shopping,
              ShoppingListWriter(shopping, iconOfItem: (_) => null),
              now: () => kochmodusNow,
            ),
            parser: const TemplateIngredientParser(),
            icons: ref.watch(itemIconsProvider.notifier),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Opens the page of [target], keeps it alive, and records every state.
  Future<KochmodusController> openPage(KochmodusTarget target) {
    final provider = kochmodusControllerProvider(target);
    container.listen(provider, (_, next) => states.add(next));
    return container
        .read(provider.future)
        .then((_) => container.read(provider.notifier));
  }

  /// The view the page of [target] shows now.
  KochmodusView? view(KochmodusTarget target) =>
      container.read(kochmodusControllerProvider(target)).value;

  /// Lets the writes land and the streams deliver them.
  Future<void> settle() async {
    await cook.settle();
    await pumpEventQueue();
  }
}
