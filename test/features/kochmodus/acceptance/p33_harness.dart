// Shared setup of the tests of the card "Als Fassung merken?" on the end
// screen (P33 to P42, K48; #1028): the example recipe, a finished cooking
// with the changes of a test, the keys the card and its sheet must carry.
//
// Keys the page must provide (the sheet keys are those of cookbook_new F10):
// - `version-card` the card, `version-card-keep` its "Merken",
//   `version-card-skip` its "Nur dieses Mal", `version-card-saved` the line
//   "„Fassung 1“ gespeichert. Das Original bleibt." in the card's place;
// - `recipe-save-sheet`, `recipe-save-name` (the field "Name der Fassung"),
//   `recipe-save-difference` (the difference line) on the sheet.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeData;
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../cookbook_new/acceptance/version_fixtures.dart'
    show FakeVersionAssignments, FakeVersionEstimates;
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'kochen_harness.dart';
import 'recipe_step_acceptance_harness.dart';
import 'version_assignment_harness.dart' show versionsOf;
import 'version_cooking_harness.dart' show cookVersion;

export 'version_assignment_harness.dart' show scopeOf, versionsOf;

const versionCardKey = ValueKey<String>('version-card');
const versionKeepKey = ValueKey<String>('version-card-keep');
const versionSkipKey = ValueKey<String>('version-card-skip');
const versionSavedKey = ValueKey<String>('version-card-saved');
const saveSheetKey = ValueKey<String>('recipe-save-sheet');
const saveNameKey = ValueKey<String>('recipe-save-name');
const saveDifferenceKey = ValueKey<String>('recipe-save-difference');

/// The places of the example lines.
const reis = 0;
const spitzkohl = 1;
const zwiebel = 2;
const moehren = 3;
const oel = 4;
const hack = 5;
const knoblauch = 6;
const paprika = 7;
const soja = 9;

/// The id of the cooking line at [index].
String lineId(int index) => 'line-$index';

// The pot "Große Pfanne" holds the food of 1892 g.
const _meal = CookMealDraft(
  potId: 'pan',
  name: kochenName,
  count: 4,
  inPieces: false,
  grossWeight: 1077 + 1892,
);

/// The recipe of the cooking: [lines] with the seven steps of the example.
PreparedMeal endRecipe(List<String> lines) => kochenRecipe(
  lines: lines,
  stepLines: [for (final _ in kochenSteps) const []],
);

/// A finished cooking at "In den Vorrat legen": the [lines] it started with
/// (the Original's by default) cooked for [portions], started with the Fassung
/// [versionId] (the Original's line of each line is [originals], the
/// Original's lines by default), then changed by [change].
CookRun endRun({
  List<String> lines = kochenLines,
  int portions = 4,
  String? versionId,
  List<String?>? originals,
  int? basePortions,
  CookRun Function(CookRun run)? change,
}) {
  final started = kochenRun(
    endRecipe(lines),
    step: CookRunStep.portion,
    withGuide: false,
    meals: const [_meal],
  );
  final run = _started(
    started.copyWith(portions: portions),
    versionId,
    basePortions ?? started.basePortions,
    // A start with a Fassung always sets the Original's line of each line.
    versionId == null
        ? const {}
        : {
            for (final (i, original) in (originals ?? kochenLines).indexed)
              lineId(i): original,
          },
  );
  return change == null ? run : change(run);
}

// [run] as a start with [versionId] and the Original's [originals] sets it.
CookRun _started(
  CookRun run,
  String? versionId,
  int basePortions,
  Map<String, String?> originals,
) => CookRun(
  id: run.id,
  kind: run.kind,
  step: run.step,
  recipeId: run.recipeId,
  name: run.name,
  imageAssetId: run.imageAssetId,
  imageUrl: run.imageUrl,
  basePortions: basePortions,
  portions: run.portions,
  steps: run.steps,
  startedBy: run.startedBy,
  startedByName: run.startedByName,
  startedAt: run.startedAt,
  lines: run.lines,
  pots: run.pots,
  withGuide: run.withGuide,
  guideStep: run.guideStep,
  timers: run.timers,
  meals: run.meals,
  toCookbook: run.toCookbook,
  droppedItemIds: run.droppedItemIds,
  versionId: versionId,
  originals: originals,
);

/// The Fassung "Mit Hähnchenhack": the Original with 500 g Hähnchenhack.
RecipeVersion haehnchenVersion() => cookVersion(
  id: 'v-haehnchen',
  portions: 4,
  ingredients: [
    for (final (i, line) in kochenLines.indexed)
      if (i == hack) '500 g Hähnchenhack' else line,
  ],
  originals: [...kochenLines],
  steps: kochenSteps,
);

/// The lines of [haehnchenVersion].
List<String> get haehnchenLines => haehnchenVersion().ingredients;

/// The Vorrat of the cooking: the noodle stock and the cream of "50 g Sahne".
List<InventoryItem> endStock() => [...noodleStock(), stockItem('cream', 1000)];

/// Opens the end screen of [run] in German; [saved] is in the Kochbuch.
Future<void> openEnd(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  CookRun run, {
  RecipeVersion? saved,
  bool recipeDeleted = false,
  double width = 800,
  double? textScale,
  ThemeData? theme,
  PreparedMeal? recipe,
}) async {
  harness.utensils.utensils = [];
  // Saving a Fassung asks the AI: its fakes keep Firebase out.
  harness.extraOverrides = [
    ...harness.extraOverrides,
    recipeEstimateRepositoryProvider.overrideWithValue(FakeVersionEstimates()),
    recipeAssignmentRepositoryProvider.overrideWithValue(
      FakeVersionAssignments(),
    ),
  ];
  if (recipeDeleted) {
    harness.cook.templates = FakePreparedMealTemplateRepository(templates: []);
  } else {
    addRecipe(harness, recipe ?? kochenRecipe());
  }
  await harness.stock(tester, endStock());
  if (saved != null) {
    await tester.runAsync(() => versionsOf(harness).save(saved));
  }
  await harness.store(tester, run);
  await harness.pumpRun(
    tester,
    run.id,
    locale: const Locale('de'),
    width: width,
    textScale: textScale,
    theme: theme,
  );
}

/// Taps "In den Vorrat legen" and waits for the end screen.
Future<void> finishCooking(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async {
  await tester.ensureVisible(find.text('In den Vorrat legen'));
  await harness.idle(tester);
  await tester.tap(find.text('In den Vorrat legen'));
  await harness.idle(tester);
}

/// The common case: the Original cooked with Hack at 400 g and Kümmel left
/// out, on the end screen.
CookRun changedRun() => endRun(
  change: (run) =>
      run.weigh(lineId(hack), 400).settle(lineId(kuemmel), const LineIgnored()),
);

/// The Fassungen of the Kochbuch, as stored.
Future<List<RecipeVersion>> storedVersions(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async => (await tester.runAsync(versionsOf(harness).readAll))!;

/// The y of the first text that contains [text], whatever the spaces.
double topOf(WidgetTester tester, String text) => tester
    .getTopLeft(
      find
          .byWidgetPredicate(
            (widget) => widget is Text && textOf(widget).contains(plain(text)),
          )
          .first,
    )
    .dy;

/// The text [text] inside the widget with [key], whatever the spaces: the
/// card line keeps a number with its unit by no-break spaces (P42).
Finder inKey(Key key, String text) =>
    find.descendant(of: find.byKey(key), matching: textExactly(text));

/// The text [text] inside the card.
Finder inCard(String text) => inKey(versionCardKey, text);

/// The title of the card.
Finder get cardTitle => find.text('Als Fassung merken?');

/// Taps [finder] and waits.
Future<void> tapAndIdle(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  Finder finder,
) async {
  await tester.ensureVisible(finder);
  await harness.idle(tester);
  await tester.tap(finder);
  await harness.idle(tester);
}

/// [run] as a free cooking (no recipe), the changes of it kept.
CookRun freeRun(CookRun run) => CookRun(
  id: 'free-1',
  kind: CookRunKind.free,
  step: run.step,
  recipeId: null,
  name: run.name,
  imageAssetId: null,
  imageUrl: null,
  basePortions: run.basePortions,
  portions: run.portions,
  steps: const [],
  startedBy: run.startedBy,
  startedByName: run.startedByName,
  startedAt: run.startedAt,
  lines: run.lines,
  pots: run.pots,
  withGuide: false,
  guideStep: 0,
  timers: const [],
  meals: run.meals,
  toCookbook: false,
  droppedItemIds: run.droppedItemIds,
);
