import 'package:meta/meta.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/shown_recipe.dart';

/// What the cook changed on the recipe page.
@immutable
class RecipeDraft {
  /// Creates the draft.
  const new({
    this.versionId,
    this.isVersionChosen = false,
    this.portions,
    this.isCooking = false,
    this.failedEstimates = const <String>{},
  });

  /// The chosen Fassung, or `null` for the Original.
  final String? versionId;

  /// Whether the cook chose what shows; else the page shows the Fassung of
  /// the last cooking.
  final bool isVersionChosen;

  /// The chosen portions, or `null` for the recipe's own.
  final int? portions;

  /// Whether a Vorlage's "Kochen" is saving the meal.
  final bool isCooking;

  /// The [ShownRecipe.estimateKey]s whose estimate ended without one: it
  /// failed, the AI's answer could not be used, or the lines changed
  /// meanwhile.
  final Set<String> failedEstimates;

  /// Whether the page waits for the estimate of [shown]: the AI can give it
  /// one, and that has not ended without one. The page estimates every such
  /// recipe it shows.
  bool waitsForEstimate(ShownRecipe shown) =>
      shown.needsEstimate && !failedEstimates.contains(shown.estimateKey);

  /// Returns a copy with the given values.
  RecipeDraft copyWith({
    int? portions,
    bool? isCooking,
    Set<String>? failedEstimates,
  }) => RecipeDraft(
    versionId: versionId,
    isVersionChosen: isVersionChosen,
    portions: portions ?? this.portions,
    isCooking: isCooking ?? this.isCooking,
    failedEstimates: failedEstimates ?? this.failedEstimates,
  );
}
