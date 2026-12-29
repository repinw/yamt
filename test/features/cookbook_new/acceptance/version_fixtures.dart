// Shared fixtures of the Fassung tests (#1028, step 2). This file imports only
// code that exists, so the analyzer checks it fully: the example recipe, the
// fake AI of both kinds, and the encrypted Firestore the versions live in.
import 'dart:async';

import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';

final DateTime versionNow = DateTime.utc(2026, 12, 23, 12);

const lineHack = '500 g Rinderhack';
const lineKohl = '800 g Spitzkohl';
const lineMoehren = '200 g Möhren';
const lineZwiebel = '1 Zwiebel';
const lineKuemmel = '1 TL Kümmel';
const List<String> originalLines = [
  lineHack,
  lineKohl,
  lineMoehren,
  lineZwiebel,
  lineKuemmel,
];
const originalSteps = [
  'Das Hack anbraten.',
  'Kohl und Möhren dazugeben.',
  'Mit Kümmel würzen.',
];

/// The kcal of each example line, for the whole recipe. The protein is a
/// tenth, the carbs a twentieth, and the fat a fortieth of it.
const lineKcal = [1000.0, 200.0, 80.0, 40.0, 8.0];

RecipeLineNutrition lineValues(double kcal) => RecipeLineNutrition(
  kcal: kcal,
  protein: kcal / 10,
  carbs: kcal / 20,
  fat: kcal / 40,
);

RecipeLineWeight aiWeight(int grams) => RecipeLineWeight(
  amount: grams,
  unit: RecipeLineWeightUnit.gram,
  source: RecipeLineWeightSource.ai,
);

RecipeLineWeight typedWeight(int grams) => RecipeLineWeight(
  amount: grams,
  unit: RecipeLineWeightUnit.gram,
  source: RecipeLineWeightSource.user,
);

/// The estimate of [lines] for [portions]: the values of the whole lines in
/// [values] (or none, as for a recipe typed by hand) and the values per
/// portion, which are the sum of the lines divided by the portions.
RecipeEstimate estimateOf(
  List<String> lines,
  int portions, {
  List<double>? values,
  double? kcalPerPortion,
}) {
  final perLine = values ?? lineKcal;
  final sum = perLine.fold<double>(0, (a, b) => a + b);
  final kcal = kcalPerPortion ?? sum / portions;
  return RecipeEstimate(
    kcal: kcal,
    protein: kcal / 10,
    carbs: kcal / 20,
    fat: kcal / 40,
    portions: portions,
    linesKey: recipeLinesKey(lines),
    createdAt: versionNow,
    lines: values == null ? null : [for (final v in values) lineValues(v)],
  );
}

/// What the step assignment of the example uses, per step: the Hack, the
/// Kohl and the Möhren, and the Kümmel.
const stepUses = [
  [RecipeStepLine(line: 0, mention: 'Hack')],
  [
    RecipeStepLine(line: 1, mention: 'Kohl'),
    RecipeStepLine(line: 2, mention: 'Möhren'),
  ],
  [RecipeStepLine(line: 4, mention: 'Kümmel')],
];

RecipeAiAssignment assignmentOf(List<String> lines, List<String> steps) =>
    RecipeAiAssignment(
      key: recipeAssignmentKey(lines, steps),
      steps: [
        for (final index in steps.indexed.map((e) => e.$1))
          RecipeStepAssignment(lines: stepUses[index]),
      ],
    );

/// The example recipe "Hack-Spitzkohl-Pfanne mit Reis" with its Original.
///
/// [lineValues] gives its estimate values per line, as a saved Rezeptidee has
/// them; without them the estimate has values only per portion, as one typed
/// by hand. [hasEstimate] false leaves it without any estimate. [stepCount]
/// is how many of the three steps it has; it has a step assignment when it
/// has steps and [hasAssignment].
PreparedMeal originalRecipe({
  bool hasLineValues = true,
  bool hasEstimate = true,
  int stepCount = 3,
  bool hasAssignment = true,
  int portions = 4,
}) {
  final steps = originalSteps.take(stepCount).toList();
  return PreparedMeal(
    id: 'recipe-1',
    name: 'Hack-Spitzkohl-Pfanne mit Reis',
    imageUrl: 'https://example.test/pfanne.jpg',
    recipeUrl: 'https://example.test/pfanne',
    totalPortions: portions,
    remainingPortions: portions,
    totalKcal: 0,
    totalProtein: 0,
    totalCarbs: 0,
    totalFat: 0,
    createdAt: DateTime.utc(2026, 11),
    updatedAt: DateTime.utc(2026, 11),
    components: const [],
    recipeIngredients: originalLines,
    recipeInstructions: steps,
    ignoredRecipeIngredients: const [lineKuemmel],
    recipeIngredientAmountConversions: const {
      lineZwiebel: RecipeIngredientAmountConversion(
        amountPerPiece: 150,
        unit: InventoryAmountUnit.gram,
      ),
    },
    recipeEstimate: hasEstimate
        ? estimateOf(
            originalLines,
            portions,
            values: hasLineValues ? lineKcal : null,
            kcalPerPortion: hasLineValues ? null : 332,
          )
        : null,
    recipeAiAssignment: hasAssignment && steps.isNotEmpty
        ? assignmentOf(originalLines, steps)
        : null,
    recipeLineWeights: {
      lineHack: aiWeight(500),
      lineZwiebel: aiWeight(150),
      lineKuemmel: typedWeight(3),
    },
  );
}

/// Stands in for the estimate of the AI: counts its calls, keeps what it was
/// asked, answers after a real asynchronous gap, and can be held back.
class FakeVersionEstimates implements RecipeEstimateRepository {
  int calls = 0;
  final asked = <({List<String> lines, int portions})>[];
  Exception? failure;
  Completer<void>? _held;

  void hold() => _held ??= Completer<void>();

  void release() {
    _held?.complete();
    _held = null;
  }

  @override
  Future<RecipeEstimateAnswer> loadEstimate({
    required String name,
    required int portions,
    required List<String> lines,
    required DateTime now,
  }) async {
    calls += 1;
    asked.add((lines: lines, portions: portions));
    await _held?.future;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    if (failure case final failure?) throw failure;
    return (
      estimate: RecipeEstimate(
        kcal: 999,
        protein: 99,
        carbs: 99,
        fat: 99,
        portions: portions,
        linesKey: recipeLinesKey(lines),
        createdAt: now,
        // As much of each line, so that they add up to the portion.
        lines: [
          for (final _ in lines)
            RecipeLineNutrition(
              kcal: 999 * portions / lines.length,
              protein: 99 * portions / lines.length,
              carbs: 99 * portions / lines.length,
              fat: 99 * portions / lines.length,
            ),
        ],
      ),
      weights: [for (final (i, _) in lines.indexed) aiWeight(100 + i)],
    );
  }
}

/// Stands in for the step assignment of the AI, as [FakeVersionEstimates].
/// Its answer: the first step uses the first line, the others none.
class FakeVersionAssignments implements RecipeAssignmentRepository {
  int calls = 0;
  final asked = <({List<String> lines, List<String> steps})>[];
  Exception? failure;
  Completer<void>? _held;

  void hold() => _held ??= Completer<void>();

  void release() {
    _held?.complete();
    _held = null;
  }

  @override
  Future<RecipeAiAssignment> loadAssignment({
    required String name,
    required List<String> lines,
    required List<String> steps,
  }) async {
    calls += 1;
    asked.add((lines: lines, steps: steps));
    await _held?.future;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    if (failure case final failure?) throw failure;
    return RecipeAiAssignment(
      key: recipeAssignmentKey(lines, steps),
      steps: [
        for (final (i, _) in steps.indexed)
          RecipeStepAssignment(
            lines: i == 0
                ? const [RecipeStepLine(line: 0, mention: 'AI')]
                : const [],
          ),
      ],
    );
  }
}
