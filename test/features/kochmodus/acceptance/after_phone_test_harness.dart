import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/l10n/app_localizations.dart';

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

/// A page at [size] with the app's dark theme that runs [open] on a tap on
/// "open", for a sheet on its own.
Future<void> openSheetAlone(
  WidgetTester tester,
  Future<void> Function(BuildContext context) open, {
  double textScale = 1,
  Size size = const Size(411, 890),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      locale: const Locale('de'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => unawaited(open(context)),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}
