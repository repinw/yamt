import 'dart:async';
import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/cookbook_controller.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'recipe_assignments_controller.g.dart';

/// Asks the AI for the symbols and the step assignment of every saved recipe
/// and Vorlage that lacks them: those saved by any flow, those from before
/// the assignment existed, and those the AI did not answer for earlier. One
/// ask runs at a time.
///
/// Each recipe and its lines and steps are tried once while this controller
/// lives, which is until the next app start. The first failure that is not
/// an unusable answer stops the sweep for this app run, since the next
/// recipe would fail too.
///
/// The sweep waits for the update status and stays off while the app needs an
/// update (see `architecture/hygiene.md`); [assignSaved], which the cook's own
/// save asks for, does not wait.
///
/// The state holds the id of every saved recipe that [assignSaved] could not
/// assign, in the order it happened; the listener tells the cook.
@riverpod
class RecipeAssignmentsController extends _$RecipeAssignmentsController {
  final Set<String> _tried = {};
  List<PreparedMeal> _templates = const [];
  bool _sweeping = false;
  bool _stopped = false;
  bool _mayWrite = false;

  /// The saved recipes [assignSaved] waits for to show in the Kochbuch.
  final Map<String, Completer<void>> _appearing = {};

  @override
  List<String> build() {
    ref.onDispose(() {
      for (final waiting in _appearing.values) {
        waiting.complete();
      }
      _appearing.clear();
    });
    // An unknown or failed check keeps the sweep off.
    ref.listen(appUpdateStatusProvider, (_, next) {
      final status = next.value;
      _mayWrite = status != null && status is! AppUpdateRequired;
      scheduleMicrotask(_sweep);
    }, fireImmediately: true);
    ref.listen(cookbookTemplatesProvider, (_, next) {
      if (next.value case final templates?) {
        _templates = templates;
        for (final recipe in templates) {
          _appearing.remove(recipe.id)?.complete();
        }
        // State may not change while the listened provider builds.
        scheduleMicrotask(_sweep);
      }
    }, fireImmediately: true);
    return const [];
  }

  /// Asks for the assignment of the recipe [recipeId] that was just saved,
  /// also when the sweep tried it before or stopped. When the AI does not
  /// answer, the id goes into the state so the cook gets a notice; the
  /// sweep alone never gives one. The recipe stays for the next app run.
  Future<void> assignSaved(String recipeId) async {
    final bool assigned;
    try {
      // A save commits in the background, so the recipe shows a moment
      // after it returned. Only then it can be read and "gone" means gone.
      // One that never shows, as after a failed save, is waited for until
      // this controller goes; the save itself tells the cook.
      if (_templates.none((recipe) => recipe.id == recipeId)) {
        await (_appearing[recipeId] ??= Completer<void>()).future;
      }
      if (!ref.mounted) return;
      assigned = await ref
          .read(recipeAssignmentServiceProvider)
          .assign(recipeId);
    } on Object catch (error, stackTrace) {
      log(
        'Assigning the saved recipe $recipeId failed.',
        name: 'RecipeAssignmentsController',
        error: error,
        stackTrace: stackTrace,
      );
      _noAnswer(recipeId);
      return;
    }
    // False: the recipe is gone, changed meanwhile (its own save asks), or
    // the answer for these lines could not be used before.
    if (!assigned &&
        _templates
                .firstWhereOrNull((recipe) => recipe.id == recipeId)
                ?.needsRecipeAssignment ==
            true) {
      _noAnswer(recipeId);
    }
  }

  void _noAnswer(String recipeId) {
    if (!ref.mounted) return;
    // The sweep must not ask the same lines again in this app run.
    final recipe = _templates.firstWhereOrNull((r) => r.id == recipeId);
    if (recipe != null) {
      _tried.add(recipe.recipeAssignmentRunKey);
    }
    state = [...state, recipeId];
  }

  Future<void> _sweep() async {
    if (_sweeping) return;
    _sweeping = true;
    try {
      while (ref.mounted && !_stopped && _mayWrite) {
        final next = _templates.firstWhereOrNull(
          (recipe) =>
              recipe.needsRecipeAssignment &&
              !_tried.contains(recipe.recipeAssignmentRunKey),
        );
        if (next == null) return;
        _tried.add(next.recipeAssignmentRunKey);
        await _assign(next);
      }
    } finally {
      _sweeping = false;
    }
  }

  Future<void> _assign(PreparedMeal recipe) async {
    try {
      // Inside the future, so a service that cannot be built fails like an
      // ask.
      await ref.read(recipeAssignmentServiceProvider).assignRecipe(recipe);
    } on FormatException catch (error, stackTrace) {
      _log(recipe.id, error, stackTrace);
    } on Object catch (error, stackTrace) {
      _log(recipe.id, error, stackTrace);
      _stopped = true;
    }
  }

  void _log(String recipeId, Object error, StackTrace stackTrace) => log(
    'Assigning the recipe $recipeId failed.',
    name: 'RecipeAssignmentsController',
    error: error,
    stackTrace: stackTrace,
  );
}
