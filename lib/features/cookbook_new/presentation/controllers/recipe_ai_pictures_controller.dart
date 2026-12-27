import 'dart:async';
import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/config/firebase_config.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/preferences/preference_key.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/network_connectivity.dart';
import 'package:yamt/features/cookbook_new/application/recipe_ai_picture_service.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/cookbook_sorted_recipes.dart';

part 'recipe_ai_pictures_controller.g.dart';

/// How long after a recipe that the server does not have yet is looked at
/// again.
const _lookAgainAfter = Duration(seconds: 10);

/// How many pictures may fail in a row before no more are tried that day.
const _maxFailuresInRow = 2;

/// The day and the count of the failed pictures in a row, such as
/// `2026-12-24 2`. It belongs to the phone, whoever is signed in.
const _failuresPreference = StringPreference('recipe_ai_picture_failures_v1');

/// Gets the recipes of the Kochbuch without a picture their AI picture, one at
/// a time, in the order the Kochbuch shows them.
///
/// Each recipe is looked at once a day, and again after the list showed it
/// with a picture that is gone now. A failed read or write leaves the recipe
/// for the next time the network, the app, or the list changes. Two failed
/// pictures in a row stop it until the next day; the phone keeps the count, so
/// a restart does not end the stop, and it starts nothing before it has read
/// the count. It starts nothing while the app is hidden or offline, or on
/// emulators. It waits for the update status and stays off while the app needs
/// an update, so a raised minimum version stops the paying; an unknown or
/// failed check keeps it off.
@riverpod
class RecipeAiPicturesController extends _$RecipeAiPicturesController {
  final Set<String> _looked = {};
  final Set<String> _notThereYet = {};
  Timer? _lookAgain;
  String? _day;
  int _failures = 0;
  bool _readFailures = false;
  bool _running = false;
  bool _hidden = false;

  @override
  void build() {
    if (usesFirebaseEmulators) return;
    final lifecycle = AppLifecycleListener(
      onHide: () => _hidden = true,
      onShow: () => _hidden = false,
      onResume: _wake,
    );
    ref.onDispose(() {
      lifecycle.dispose();
      _lookAgain?.cancel();
    });
    ref
      ..listen(appUpdateStatusProvider, (_, _) => _wake())
      ..listen(deviceOfflineProvider, (_, _) => _wake())
      ..listen(cookbookSortedRecipesProvider, (_, next) {
        _forgetPictured(next);
        _wake();
      }, fireImmediately: true);
  }

  /// A recipe that [recipes] shows with a picture is looked at again once the
  /// picture is gone, which brings back an AI picture made before.
  void _forgetPictured(List<CookbookRecipe>? recipes) {
    for (final recipe in recipes ?? const <CookbookRecipe>[]) {
      if (recipe.meal.imageAssetId != null || recipe.meal.imageUrl != null) {
        _looked.remove(recipe.meal.id);
      }
    }
  }

  // The listened providers may be building right now.
  void _wake() => scheduleMicrotask(_run);

  Future<void> _run() async {
    if (_running || !ref.mounted) return;
    _running = true;
    try {
      if (!_readFailures && !await _loadFailures()) return;
      while (_mayStart()) {
        final recipeId = _nextRecipeId();
        if (recipeId == null) return;
        if (!await _look(recipeId)) return;
      }
    } finally {
      _running = false;
    }
  }

  /// Reads the failures that the phone kept. Returns false when they cannot
  /// be read; the next trigger tries again.
  Future<bool> _loadFailures() async {
    try {
      final preferences = ref.read(appPreferencesProvider);
      final stored = await _failuresPreference.read(preferences);
      if (stored != null) {
        final [day, count] = stored.split(' ');
        _day = day;
        _failures = int.parse(count);
      }
      return _readFailures = true;
    } on Object catch (error, stackTrace) {
      log(
        'Reading the failed pictures failed.',
        name: 'RecipeAiPicturesController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// Counts [count] failed pictures in a row and keeps that on the phone.
  Future<void> _countFailures(int count, AppPreferences preferences) async {
    _failures = count;
    if (!await _failuresPreference.write(preferences, '$_day $count')) {
      log(
        'The phone did not keep the failed pictures.',
        name: 'RecipeAiPicturesController',
      );
    }
  }

  bool _mayStart() {
    if (!ref.mounted || _hidden) return false;
    final today = localDayKey(ref.read(clockProvider)());
    if (_day != today) {
      _looked.clear();
      _failures = 0;
      _day = today;
    }
    final status = ref.read(appUpdateStatusProvider).value;
    return _failures < _maxFailuresInRow &&
        // Unknown is not online.
        ref.read(deviceOfflineProvider).value == false &&
        status != null &&
        status is! AppUpdateRequired;
  }

  String? _nextRecipeId() => ref
      .read(cookbookSortedRecipesProvider)
      ?.map((recipe) => recipe.meal)
      .firstWhereOrNull(
        (meal) =>
            meal.imageAssetId == null &&
            meal.imageUrl == null &&
            !_looked.contains(meal.id) &&
            !_notThereYet.contains(meal.id),
      )
      ?.id;

  /// Looks at the recipe [recipeId] and returns whether the next one may
  /// follow.
  Future<bool> _look(String recipeId) async {
    final preferences = ref.read(appPreferencesProvider);
    final RecipeAiPictureResult result;
    try {
      // Taken before the first await, with all it writes to.
      result = await ref.read(recipeAiPictureServiceProvider).run(recipeId);
    } on Object catch (error, stackTrace) {
      log(
        'Getting the picture of the recipe $recipeId failed.',
        name: 'RecipeAiPicturesController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
    // Kept before the next recipe may start, also when the runner is gone.
    if (result == RecipeAiPictureResult.failed) {
      await _countFailures(_failures + 1, preferences);
    } else if (result == RecipeAiPictureResult.made && _failures > 0) {
      await _countFailures(0, preferences);
    }
    if (!ref.mounted) return false;
    switch (result) {
      case RecipeAiPictureResult.notThereYet:
        _notThereYet.add(recipeId);
        _lookAgain ??= Timer(_lookAgainAfter, () {
          _lookAgain = null;
          _notThereYet.clear();
          _wake();
        });
      case RecipeAiPictureResult.done:
      case RecipeAiPictureResult.made:
      case RecipeAiPictureResult.failed:
        _looked.add(recipeId);
    }
    // A photo may have come while the recipe was looked at.
    _forgetPictured(ref.read(cookbookSortedRecipesProvider));
    return true;
  }
}
