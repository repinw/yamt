import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

/// A cook run of the household as "Läuft" lists it.
@immutable
class CookbookRun {
  /// Creates the row of [run].
  const new({
    required this.run,
    required this.startedByMe,
    required this.nextTimer,
  });

  /// The running cook run.
  final CookRun run;

  /// Whether the signed-in member started it.
  final bool startedByMe;

  /// The running timer of the run that rings first, `null` while none
  /// runs.
  final CookTimer? nextTimer;
}

/// The numbered step, from 1, that the cooking [run] stands at, for the whole
/// household; `null` while it is not in numbered steps. The "Läuft" card and
/// the button of the recipe page both name it. "Bereitlegen" and "Utensilien"
/// are stored as the pots, and a look back at them once it cooks is not stored.
int? cookStepNumber(CookRun run) =>
    run.step == CookRunStep.cook && run.withGuide && run.steps.isNotEmpty
    ? run.guideStep + 1
    : null;

/// What the Kochbuch shows above its recipes: running cook runs, meals still
/// in the pot, and Vorlagen combined from the Vorrat.
@immutable
class CookbookOverview {
  /// Creates the overview.
  const new({
    required this.runs,
    required this.openMeals,
    required this.templates,
  });

  /// Picks the Vorlagen of [savedTemplates] and the
  /// meals in [meals] that are still in the pot or have open rows, and lists
  /// the household's cook runs [runs] in their order. [userId] is the
  /// signed-in member; [now] tells the timers still running from the rung.
  ///
  /// A template with recipe ingredients is a recipe and left out here; one
  /// without is a Vorlage combined from Vorrat foods.
  factory fromMeals({
    required List<CookRun> runs,
    required String? userId,
    required DateTime now,
    required List<PreparedMeal> savedTemplates,
    required List<PreparedMeal> meals,
  }) {
    final templates = [
      for (final template in savedTemplates)
        if (template.recipeIngredients.isEmpty) template,
    ];
    final openMeals = meals.where((meal) => meal.isOpen).toList()
      ..sort((left, right) => right.createdAt.compareTo(left.createdAt));
    return CookbookOverview(
      runs: List.unmodifiable([
        for (final run in runs)
          CookbookRun(
            run: run,
            startedByMe: run.startedBy == userId,
            nextTimer: minBy(
              run.timers.where((timer) => timer.endsAt.isAfter(now)),
              (timer) => timer.endsAt,
            ),
          ),
      ]),
      openMeals: List.unmodifiable(openMeals),
      templates: List.unmodifiable(templates),
    );
  }

  /// The household's cook runs, newest first.
  final List<CookbookRun> runs;

  /// Meals in the Vorrat that are still in the pot or have open rows, newest
  /// first.
  final List<PreparedMeal> openMeals;

  /// Vorlagen combined from Vorrat foods.
  final List<PreparedMeal> templates;
}
