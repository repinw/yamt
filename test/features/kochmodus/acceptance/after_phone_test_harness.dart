import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// The setup of the look criteria K57 to K65: the example cooking with the
// app's own theme, so buttons and rounding are those of the app.

/// Opens the example cooking at [step] / [at] at [width] and [textScale].
Future<void> openLook(
  WidgetTester tester,
  KochmodusCookingHarness harness, {
  CookRunStep step = CookRunStep.cook,
  int at = 0,
  KochenPots pots = KochenPots.pan,
  List<CookTimer> timers = const [],
  double width = 411,
  double? textScale,
}) async {
  harness.utensils.utensils = [
    utensil('pan', 'Große Pfanne', weight: 1077),
    utensil('topf', 'Großer Topf', weight: 1586),
  ];
  final recipe = kochenRecipe();
  addRecipe(harness, recipe);
  await harness.stock(tester, noodleStock());
  final run = kochenRun(recipe, step: step, at: at, pots: pots, timers: timers);
  await harness.store(tester, run);
  await harness.pumpRun(
    tester,
    run.id,
    locale: const Locale('de'),
    width: width,
    textScale: textScale,
    theme: AppTheme.light(),
  );
}
