// KI3 (2026-12-24): two failed pictures in a row, of any recipes, stop the
// pictures of all recipes until the next day, also after the app was closed
// and opened again (a new container over the same preferences of the phone).
// The next day it goes on, a good picture clears the count, and a preference
// that cannot be read starts nothing.
//
// What the preferences hold is the builder's: the tests only give every
// "phone" the same preferences object.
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

/// A service that answers what a test says and keeps what it was asked. It
/// is the AI of the household, so it is shared by every start of the app.
class _Service implements RecipeAiPictureService {
  final asked = <String>[];
  final answers = <String, RecipeAiPictureResult>{};

  @override
  Future<RecipeAiPictureResult> run(String recipeId) async {
    asked.add(recipeId);
    return answers[recipeId] ?? RecipeAiPictureResult.made;
  }
}

/// Preferences that cannot be read, as a value of another type is.
class _UnreadablePreferences extends MemoryAppPreferences {
  @override
  String? getStringSync(String key) => throw StateError('unreadable');

  @override
  int? getIntSync(String key) => throw StateError('unreadable');

  @override
  Future<String?> getString(String key) async => throw StateError('unreadable');

  @override
  Future<int?> getInt(String key) async => throw StateError('unreadable');
}

CookbookRecipe _recipe(String id) => CookbookRecipe(
  meal: preparedMealTestData(id: id)
      .copyWith(recipeIngredients: const ['200 g Nudeln']),
);

Future<void> _settle() async {
  for (var i = 0; i < 30; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Service service;
  late AppPreferences preferences;
  late DateTime now;

  setUp(() {
    WidgetsBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    service = _Service();
    preferences = MemoryAppPreferences();
    now = DateTime(2026, 12, 20, 12);
  });

  /// Opens the app on the phone, online and up to date, with [recipes] in
  /// the Kochbuch, and runs the pictures. The returned callback closes it.
  Future<Future<void> Function()> open(List<String> recipes) async {
    final offline = StreamController<bool>();
    final update = StreamController<AppUpdateStatus>();
    final container = ProviderContainer(
      overrides: [
        recipeAiPictureServiceProvider.overrideWithValue(service),
        appPreferencesProvider.overrideWithValue(preferences),
        deviceOfflineProvider.overrideWith((ref) => offline.stream),
        appUpdateStatusProvider.overrideWith((ref) => update.stream),
        clockProvider.overrideWithValue(() => now),
        cookbookSortedRecipesProvider.overrideWith(
          (ref) => [for (final id in recipes) _recipe(id)],
        ),
      ],
    )..listen(recipeAiPicturesControllerProvider, (_, _) {});
    offline.add(false);
    update.add(const AppUpToDate());
    await _settle();
    return () async {
      container.dispose();
      await offline.close();
      await update.close();
    };
  }

  test('KI3: after two failures in a row the app opened again the same day '
      'asks for no picture; the next day it goes on', () async {
    service.answers['a'] = RecipeAiPictureResult.failed;
    service.answers['b'] = RecipeAiPictureResult.failed;
    final first = await open(['a', 'b', 'c']);
    expect(service.asked, ['a', 'b'], reason: 'c waits');
    await first();

    now = now.add(const Duration(hours: 3));
    final second = await open(['a', 'b', 'c']);
    expect(service.asked, ['a', 'b'], reason: 'closed and opened: still stop');
    await second();

    now = now.add(const Duration(days: 1));
    service.answers
      ..['a'] = RecipeAiPictureResult.done
      ..['b'] = RecipeAiPictureResult.done;
    final third = await open(['a', 'b', 'c']);
    expect(service.asked, contains('c'), reason: 'the next day it goes on');
    await third();
  });

  test('KI3: one failure before the app was closed and one after it are two '
      'in a row', () async {
    service.answers['a'] = RecipeAiPictureResult.failed;
    service.answers['b'] = RecipeAiPictureResult.failed;
    final first = await open(['a']);
    expect(service.asked, ['a']);
    await first();

    final second = await open(['b', 'c']);

    expect(service.asked, ['a', 'b'], reason: 'c waits until the next day');
    await second();
  });

  test('KI3: a good picture clears the count, also after the app was closed '
      'and opened again', () async {
    service.answers['a'] = RecipeAiPictureResult.failed;
    var phone = await open(['a']);
    expect(service.asked, ['a']);
    await phone();

    service.answers['b'] = RecipeAiPictureResult.made;
    phone = await open(['b']);
    expect(service.asked, ['a', 'b']);
    await phone();

    service.answers['c'] = RecipeAiPictureResult.failed;
    phone = await open(['c', 'd']);
    expect(service.asked, [
      'a',
      'b',
      'c',
      'd',
    ], reason: 'one failure after a good picture is not two in a row');
    await phone();
  });

  test('KI3: a preference that cannot be read starts nothing', () async {
    preferences = _UnreadablePreferences();

    final phone = await open(['a', 'b']);

    expect(service.asked, isEmpty);
    await phone();
  });
}
