import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/cookbook_new/application/recipe_ai_picture_service.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_sorted_recipes.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'recipe_ai_pictures_controller.dart';

import '../../../../helpers/memory_app_preferences.dart';
import '../../../../support/prepared_meal_test_data.dart';

/// A service that answers what a test says and keeps what it was asked.
class _FakeService implements RecipeAiPictureService {
  final asked = <String>[];

  /// The answer per recipe; the default is [RecipeAiPictureResult.made].
  final answers = <String, RecipeAiPictureResult>{};

  /// Recipes whose look throws, as a failed read does.
  final throwing = <String>{};

  /// Holds back the look of a recipe until completed.
  Completer<void>? hold;

  @override
  Future<RecipeAiPictureResult> run(String recipeId) async {
    asked.add(recipeId);
    await hold?.future;
    if (throwing.contains(recipeId)) throw StateError('offline');
    return answers[recipeId] ?? RecipeAiPictureResult.made;
  }
}

class _Recipes extends Notifier<List<CookbookRecipe>?> {
  @override
  List<CookbookRecipe>? build() => null;

  // A verb reads better in the tests than a setter.
  // ignore: use_setters_to_change_properties
  void show(List<CookbookRecipe>? recipes) => state = recipes;
}

final _recipesProvider = NotifierProvider<_Recipes, List<CookbookRecipe>?>(
  _Recipes.new,
);

CookbookRecipe _recipe(String id, {String? imageUrl}) => CookbookRecipe(
  meal: preparedMealTestData(id: id)
      .copyWith(recipeIngredients: const ['200 g Nudeln'], imageUrl: imageUrl),
);

/// Moves the app through the two states one by one, as the platform does: the
/// binding of a test passes on exactly what it is given.
void _goTo(AppLifecycleState first, AppLifecycleState second) {
  WidgetsBinding.instance
    ..handleAppLifecycleStateChanged(first)
    ..handleAppLifecycleStateChanged(second);
}

Future<void> _settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeService service;
  late StreamController<bool> offline;
  late StreamController<AppUpdateStatus> update;
  late DateTime now;
  late ProviderContainer container;

  setUp(() {
    // The binding of a test starts without a state.
    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    service = _FakeService();
    offline = StreamController<bool>();
    update = StreamController<AppUpdateStatus>();
    now = DateTime(2026, 12, 20, 12);
    container = ProviderContainer(
      overrides: [
        recipeAiPictureServiceProvider.overrideWithValue(service),
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        deviceOfflineProvider.overrideWith((ref) => offline.stream),
        appUpdateStatusProvider.overrideWith((ref) => update.stream),
        clockProvider.overrideWithValue(() => now),
        cookbookSortedRecipesProvider.overrideWith(
          (ref) => ref.watch(_recipesProvider),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      // A test that ended hidden leaves the binding as a new test expects it.
      _goTo(AppLifecycleState.inactive, AppLifecycleState.resumed);
      await offline.close();
      await update.close();
    });
  });

  /// Starts the runner with [recipes] shown, online and up to date.
  Future<void> start(List<CookbookRecipe> recipes) async {
    container.listen(recipeAiPicturesControllerProvider, (_, _) {});
    container.read(_recipesProvider.notifier).show(recipes);
    offline.add(false);
    update.add(const AppUpToDate());
    await _settle();
  }

  test('it looks at the recipes without a picture, one at a time, in the '
      'order of the list', () async {
    await start([_recipe('b'), _recipe('a', imageUrl: 'x'), _recipe('c')]);

    expect(service.asked, ['b', 'c']);
  });

  test('a recipe is looked at once, not again when the list changes', () async {
    await start([_recipe('a')]);
    container.read(_recipesProvider.notifier).show([_recipe('a')]);
    await _settle();

    expect(service.asked, ['a']);
  });

  test('it waits while the network is unknown or gone', () async {
    container.listen(recipeAiPicturesControllerProvider, (_, _) {});
    container.read(_recipesProvider.notifier).show([_recipe('a')]);
    update.add(const AppUpToDate());
    await _settle();
    expect(service.asked, isEmpty, reason: 'unknown is not online');

    offline.add(true);
    await _settle();
    expect(service.asked, isEmpty, reason: 'offline is no try');

    offline.add(false);
    await _settle();
    expect(service.asked, ['a']);
  });

  test('below the minimum version nothing starts', () async {
    container.listen(recipeAiPicturesControllerProvider, (_, _) {});
    container.read(_recipesProvider.notifier).show([_recipe('a')]);
    offline.add(false);
    update.add(const AppUpdateRequired());
    await _settle();

    expect(service.asked, isEmpty);

    update.add(const AppUpToDate());
    await _settle();
    expect(service.asked, ['a'], reason: 'it goes on once the app is current');
  });

  test('it waits for the update status', () async {
    container.listen(recipeAiPicturesControllerProvider, (_, _) {});
    container.read(_recipesProvider.notifier).show([_recipe('a')]);
    offline.add(false);
    await _settle();

    expect(service.asked, isEmpty);
  });

  test('a hidden app starts nothing new but lets the running look end, and '
      'goes on when it is shown', () async {
    service.hold = Completer<void>();
    await start([_recipe('a'), _recipe('b')]);
    expect(service.asked, ['a']);

    _goTo(AppLifecycleState.inactive, AppLifecycleState.hidden);
    service.hold!.complete();
    await _settle();
    expect(service.asked, ['a'], reason: 'the next one waits while hidden');

    _goTo(AppLifecycleState.inactive, AppLifecycleState.resumed);
    await _settle();
    expect(service.asked, ['a', 'b']);
  });

  test('a failed read leaves the recipe and stops the loop until a trigger, '
      'and the recipe is looked at again then', () async {
    service.throwing.add('a');
    await start([_recipe('a'), _recipe('b')]);

    expect(service.asked, ['a'], reason: 'the loop stops, no hot loop');

    service.throwing.clear();
    offline
      ..add(true)
      ..add(false);
    await _settle();
    expect(service.asked, ['a', 'a', 'b']);
  });

  test('two failed pictures in a row stop it until the next day', () async {
    service.answers['a'] = RecipeAiPictureResult.failed;
    service.answers['b'] = RecipeAiPictureResult.failed;
    await start([_recipe('a'), _recipe('b'), _recipe('c')]);

    expect(service.asked, ['a', 'b'], reason: 'c waits');

    container.read(_recipesProvider.notifier).show([
      _recipe('a'),
      _recipe('b'),
      _recipe('c'),
    ]);
    await _settle();
    expect(service.asked, ['a', 'b'], reason: 'the same day stays stopped');

    now = now.add(const Duration(days: 1));
    service.answers
      ..['a'] = RecipeAiPictureResult.done
      ..['b'] = RecipeAiPictureResult.done;
    container.read(_recipesProvider.notifier).show([
      _recipe('a'),
      _recipe('b'),
      _recipe('c'),
    ]);
    await _settle();
    expect(service.asked.last, 'c', reason: 'the next day it goes on');
  });

  test('one good picture between failures resets the count', () async {
    service.answers['a'] = RecipeAiPictureResult.failed;
    service.answers['c'] = RecipeAiPictureResult.failed;
    await start([_recipe('a'), _recipe('b'), _recipe('c'), _recipe('d')]);

    expect(service.asked, ['a', 'b', 'c', 'd']);
  });

  test('a recipe that is not there yet is looked at again after a while, '
      'without blocking the others', () async {
    service.answers['a'] = RecipeAiPictureResult.notThereYet;
    await start([_recipe('a'), _recipe('b')]);

    expect(service.asked, ['a', 'b']);

    service.answers['a'] = RecipeAiPictureResult.done;
    await Future<void>.delayed(const Duration(seconds: 11));
    expect(service.asked, ['a', 'b', 'a']);
  });

  test('a recipe that lost its picture is looked at again', () async {
    await start([_recipe('a')]);
    expect(service.asked, ['a']);

    container.read(_recipesProvider.notifier).show([
      _recipe('a', imageUrl: 'x'),
    ]);
    await _settle();
    container.read(_recipesProvider.notifier).show([_recipe('a')]);
    await _settle();

    expect(service.asked, ['a', 'a']);
  });

  test(
    'a look that ends after the container was disposed does no harm',
    () async {
      service.hold = Completer<void>();
      await start([_recipe('a'), _recipe('b')]);
      expect(service.asked, ['a']);

      container.dispose();
      service.hold!.complete();
      await _settle();

      expect(service.asked, ['a']);
    },
  );
}
