import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

/// A recipe of the one step "Alles zugeben." that uses every line, and its
/// cooking: line `line-i` is [lines] at `i`, settled as [settlements] at `i`.
/// With [mise] the cooking stands at "Mise en place" (stored at the pots),
/// else at its step.
Future<void> openLines(
  WidgetTester tester,
  KochmodusCookingHarness harness, {
  required List<String> lines,
  required List<String> foods,
  required List<LineSettlement> settlements,
  required List<InventoryItem> stock,
  bool mise = false,
  bool withGuide = true,
  Set<String> notWeighed = const {},
  CookRunStep? at,
  List<CookMealDraft> meals = const [],
}) async {
  final recipe = assignedRecipe(
    ingredients: lines,
    steps: const ['Alles zugeben.'],
    stepLines: [
      [for (var i = 0; i < lines.length; i++) (i, foods[i])],
    ],
    lineWeights: const {},
  );
  addRecipe(harness, recipe);
  await harness.stock(tester, stock);
  var run = buildCookRun(
    step: at ?? (mise ? CookRunStep.pots : CookRunStep.cook),
    pots: CookPotsChosen(pots: const [pan], inCans: false),
    steps: recipe.recipeInstructions,
    meals: meals,
    lines: [
      for (var i = 0; i < lines.length; i++)
        textLine('line-$i', lines[i], settlement: settlements[i]),
    ],
  ).useGuide(on: withGuide).guideTo(0);
  for (final id in notWeighed) {
    run = run.withNotWeighed(id);
  }
  await harness.store(tester, run);
  await harness.pumpRun(tester, run.id, locale: const Locale('de'));
}
