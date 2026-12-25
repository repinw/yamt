import 'dart:async';

/// What this app run knows about one kind of AI ask on recipes, such as the
/// estimates. It outlives the short-lived service that asks, so all its
/// callers share it. Nothing of it is stored.
class RecipeAiRuns {
  /// The asks running now, which a caller for the same key joins.
  final running = <String, Future<bool>>{};

  /// The keys whose AI answer could not be used, which are not asked again
  /// in this app run.
  final unusable = <String>{};

  /// The keys a recipe page asked for in vain, which opening a page does not
  /// ask again in this app run. [join] does not read them, so another caller,
  /// such as the Kochbuch, still tries.
  final failedOnPage = <String>{};

  /// Runs [ask] for [key], unless one for that key runs, which the caller
  /// then joins. `false` without asking when [key] is [unusable].
  Future<bool> join(String key, Future<bool> Function() ask) async {
    if (unusable.contains(key)) {
      return false;
    }
    return await (running[key] ??= ask().whenComplete(() {
      // Not returned: whenComplete would wait for it, and it is this future.
      unawaited(running.remove(key));
    }));
  }
}
