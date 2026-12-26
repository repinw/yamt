import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yamt/features/kochmodus/application/cook_run_start_service.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

part 'kochmodus_target.freezed.dart';

/// What the cooking page opens: a recipe of the Kochbuch, a cook run of the
/// household, or new free cooking.
@freezed
sealed class KochmodusTarget with _$KochmodusTarget {
  /// The recipe [recipeId], for [portions] portions or the recipe's own, as
  /// the Fassung [versionId] or the Original. Opens the household's run of the
  /// recipe when it has one, which keeps what it started with.
  const factory recipe({
    required String recipeId,
    int? portions,
    String? versionId,
  }) = KochmodusRecipeTarget;

  /// The cook run [runId] of the household.
  const factory run(String runId) = KochmodusRunTarget;

  /// New free cooking that will be stored as the run [runId].
  const factory free(String runId) = KochmodusFreeTarget;

  const new _();

  /// The id of the cook run the page shows or will store; for a recipe
  /// [cookRecipeRunId], as the start service names it.
  String get cookRunId => switch (this) {
    KochmodusRecipeTarget(:final recipeId) => cookRecipeRunId(recipeId),
    KochmodusRunTarget(:final runId) ||
    KochmodusFreeTarget(:final runId) => runId,
  };

  /// The recipe the page cooks: the recipe itself, or that of the run among
  /// [runs]; `null` for free cooking and a run that is not there. A run reads
  /// its recipe for the AI assignment of steps.
  String? recipeIdIn(List<CookRun> runs) => switch (this) {
    KochmodusRecipeTarget(:final recipeId) => recipeId,
    KochmodusRunTarget() || KochmodusFreeTarget() =>
      runs.firstWhereOrNull((run) => run.id == cookRunId)?.recipeId,
  };
}
