import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_voice_bar.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// The harness of the criteria K30 to K49 (#321, package 2 "Kochen und
// Fertig"): the example recipe of CRITERIA.md, a cooking that stands at a
// given place of the bar, and finders for the bar of places.

/// The name of the example recipe.
const kochenName = 'Hack-Spitzkohl-Pfanne mit Reis';

/// The ingredient lines of the example recipe.
const kochenLines = [
  '240 g Reis',
  '800 g Spitzkohl',
  '1 Zwiebel',
  '200 g Möhren',
  '10 g Öl',
  '500 g Hack',
  '2 Zehen Knoblauch',
  '2 TL Paprikapulver',
  '1 TL Kümmel',
  '40 ml Sojasoße',
];

/// The index of "1 TL Kümmel" in [kochenLines].
const kuemmel = 8;

const String _step4 =
    'Zwiebel, Knoblauch, 2 TL Paprikapulver und 1 TL Kümmel zugeben, '
    '2 Minuten mitbraten.';

/// The seven steps of the example recipe.
const List<String> kochenSteps = [
  '240 g Reis mit 480 ml Wasser aufsetzen.',
  'Spitzkohl in Streifen schneiden, Zwiebel würfeln, Möhren raspeln.',
  'Öl erhitzen und das Hack 8 Minuten krümelig braten.',
  _step4,
  'Spitzkohl und Möhren dazu, 10 Minuten garen.',
  'Mit Sojasoße ablöschen und abschmecken.',
  'Reis unterheben und servieren.',
];

/// What the AI assigned to [kochenSteps]: Reis 1 and 7, Spitzkohl 2 and 5,
/// Zwiebel 2 and 4, Möhren 2 and 5, Öl and Hack 3, Knoblauch, Paprikapulver
/// and Kümmel 4, Sojasoße 6.
const List<StepLines> kochenStepLines = [
  [(0, 'Reis')],
  [(1, 'Spitzkohl'), (2, 'Zwiebel'), (3, 'Möhren')],
  [(4, 'Öl'), (5, 'Hack')],
  [(2, 'Zwiebel'), (6, 'Knoblauch'), (7, 'Paprikapulver'), (8, 'Kümmel')],
  [(1, 'Spitzkohl'), (3, 'Möhren')],
  [(9, 'Sojasoße')],
  [(0, 'Reis')],
];

/// The example recipe, 4 portions, with the AI's assignment of [lines] to
/// [steps]; the lines of the example by default.
PreparedMeal kochenRecipe({
  List<String> lines = kochenLines,
  List<String> steps = kochenSteps,
  List<StepLines> stepLines = kochenStepLines,
}) => assignedRecipe(
  ingredients: lines,
  steps: steps,
  stepLines: stepLines,
  lineWeights: const {},
).copyWith(name: kochenName);

/// "Lasagne mit zwei Soßen": 14 steps, no assignment of lines to steps. Step
/// 10 is "Mit Salz und Muskat abschmecken."
PreparedMeal lasagneRecipe() => assignedRecipe(
  ingredients: const ['500 g Hack', '200 g Möhren'],
  steps: [
    for (var i = 1; i <= 14; i++)
      if (i == 10)
        'Mit Salz und Muskat abschmecken.'
      else
        'Lasagne Schritt $i.',
  ],
  assigned: false,
  lineWeights: const {},
).copyWith(name: 'Lasagne mit zwei Soßen');

/// A recipe with one step and no assignment.
PreparedMeal oneStepRecipe() => assignedRecipe(
  ingredients: const ['500 g Hack'],
  steps: const ['Alles in einem Topf garen.'],
  assigned: false,
  lineWeights: const {},
).copyWith(name: 'Ein Schritt');

/// A recipe without instructions.
PreparedMeal noStepsRecipe() => assignedRecipe(
  ingredients: kochenLines,
  steps: const [],
  assigned: false,
  lineWeights: const {},
).copyWith(name: kochenName);

/// "Große Pfanne" as a cooking pot.
const pan = CookPot(
  id: 'pan',
  name: 'Große Pfanne',
  emptyWeight: 1077,
  imageStoragePath: null,
);

/// The id of every cooking of these tests.
const kochenRunId = 'recipe-t1';

/// The cooking of [recipe]: at [step] (and guide step [at], counted from 0),
/// with [pots] chosen,
/// the lines of the Vorrat of [noodleStock] and those at [ignored] left out.
CookRun kochenRun(
  PreparedMeal recipe, {
  CookRunStep step = CookRunStep.cook,
  int at = 0,
  KochenPots pots = KochenPots.pan,
  bool withGuide = true,
  Set<int> ignored = const {},
  List<CookTimer> timers = const [],
  List<CookMealDraft> meals = const [],
}) {
  const items = ['noodles', 'onion', 'tuna', 'corn', 'mayo'];
  const takes = [200, 1000, 1, 1, 30];
  final lines = recipe.recipeIngredients;
  final run = buildCookRun(
    step: step,
    pots: switch (pots) {
      KochenPots.pan => CookPotsChosen(pots: const [pan], inCans: false),
      KochenPots.counted => const CookCounted(),
      KochenPots.none => null,
    },
    steps: recipe.recipeInstructions,
    timers: timers,
    meals: meals,
    lines: [
      for (var i = 0; i < lines.length; i++)
        textLine(
          'line-$i',
          lines[i],
          settlement: ignored.contains(i)
              ? const LineIgnored()
              : assigned({items[i % items.length]: takes[i % 5]}),
        ),
    ],
  ).useGuide(on: withGuide);
  return recipe.recipeInstructions.isEmpty ? run : run.guideTo(at);
}

/// What the cooking was set to cook in.
enum KochenPots {
  /// "Große Pfanne" ([pan]).
  pan,

  /// Nothing yet.
  none,

  /// "Ohne Topf".
  counted,
}

/// Stores [run] and opens the cooking page on it, in German, with the
/// utensils of the criteria ("Große Pfanne", "Großer Topf",
/// "Großer Plastikbehälter", "Weiße Schüssel").
Future<void> openKochen(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  PreparedMeal recipe,
  CookRun run, {
  double width = 800,
  double? textScale,
}) async {
  harness.utensils.utensils = [
    utensil('pan', 'Große Pfanne', weight: 1077),
    utensil('topf', 'Großer Topf', weight: 1586),
    utensil('box', 'Großer Plastikbehälter', weight: 89),
    utensil('bowl', 'Weiße Schüssel', weight: 646),
  ];
  addRecipe(harness, recipe);
  await harness.stock(tester, noodleStock());
  await harness.store(tester, run);
  await harness.pumpRun(
    tester,
    run.id,
    locale: const Locale('de'),
    width: width,
    textScale: textScale,
  );
}

/// Opens the example cooking again as it is stored, as "Weiter" in the
/// Kochbuch does: a new page, on a copy of the stored cooking, in a new
/// household. Returns the harness of the new page.
Future<KochmodusCookingHarness> reopenExample(
  WidgetTester tester,
  KochmodusCookingHarness harness, {
  double width = 800,
}) async {
  final run = await stored(tester, harness);
  await tester.pumpWidget(const SizedBox.shrink());
  final again = await KochmodusCookingHarness.open();
  await openKochen(tester, again, kochenRecipe(), run, width: width);
  return again;
}

/// Opens the example recipe at [step] / [at] with the other options of
/// [kochenRun].
Future<void> openExample(
  WidgetTester tester,
  KochmodusCookingHarness harness, {
  CookRunStep step = CookRunStep.cook,
  int at = 0,
  KochenPots pots = KochenPots.pan,
  bool withGuide = true,
  Set<int> ignored = const {},
  List<CookTimer> timers = const [],
  double width = 800,
  double? textScale,
}) {
  final recipe = kochenRecipe();
  return openKochen(
    tester,
    harness,
    recipe,
    kochenRun(
      recipe,
      step: step,
      at: at,
      pots: pots,
      withGuide: withGuide,
      ignored: ignored,
      timers: timers,
    ),
    width: width,
    textScale: textScale,
  );
}

/// The cooking before any pot was chosen, as "Kochen" on "Alles bereit"
/// leaves it.
Future<void> openFreshCooking(
  WidgetTester tester,
  KochmodusCookingHarness harness, {
  double? textScale,
  double width = 800,
}) => openExample(
  tester,
  harness,
  step: CookRunStep.pots,
  pots: KochenPots.none,
  textScale: textScale,
  width: width,
);

// --- The bar of places ---

/// A horizontal scroller.
Finder get _horizontal => find.byWidgetPredicate(
  (widget) => widget is Scrollable && widget.axis == Axis.horizontal,
  description: 'a horizontal scroller',
);

/// The scroller of the bar of places: the horizontal one that holds
/// "Utensilien".
Finder get barScroller =>
    find.ancestor(of: find.text('Utensilien'), matching: _horizontal);

/// The place [label] of the bar.
Finder place(String label) =>
    find.descendant(of: barScroller, matching: find.text(label));

/// The texts of the places of the bar, left to right.
List<String> barPlaces(WidgetTester tester) {
  expect(
    barScroller,
    findsOneWidget,
    reason: 'a bar of places that scrolls sideways and holds "Utensilien"',
  );
  return [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: barScroller, matching: find.byType(Text)),
    ))
      text.data ?? text.textSpan?.toPlainText() ?? '',
  ];
}

/// "1" to "[count]" as the bar names the steps.
List<String> numbered(int count) => [for (var i = 1; i <= count; i++) '$i'];

/// Whether the place [label] of the bar is marked as the one I am on.
bool isMarked(WidgetTester tester, String label) =>
    tester.getSemantics(place(label)).flagsCollection.isSelected ==
    Tristate.isTrue;

/// Taps the place [label] of the bar.
Future<void> tapPlace(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String label,
) async {
  expect(place(label), findsOneWidget, reason: 'the place "$label" in the bar');
  // A place out of view is reached by a scroll of the bar (K33).
  await tester.ensureVisible(place(label));
  await tester.pump();
  await tester.tap(place(label));
  await harness.idle(tester);
}

/// Taps the text [text] (a button, a tile) and lets the page settle.
Future<void> tapText(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  String text,
) async {
  expect(find.text(text), findsWidgets, reason: 'the text "$text"');
  await tester.tap(find.text(text).first);
  await harness.idle(tester);
}

/// A tap on the small microphone "Sprechen" at a step (K85, 2026-12-25).
Future<void> tapSpeak(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async {
  expect(find.byKey(KochmodusVoiceBar.speakKey), findsOneWidget);
  await tester.tap(find.byKey(KochmodusVoiceBar.speakKey));
  await harness.idle(tester);
}

/// Opens the typing at a step: the view "Zutaten", then "Zutat dazu" (K86).
Future<void> openTypingAtStep(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async {
  await tapText(tester, harness, 'Zutaten');
  await tapText(tester, harness, 'Zutat dazu');
}

// --- Where I am ---

/// "Schritt [n] von [of]" on a step.
Finder onStep(int n, {int of = 7}) => find.text('Schritt $n von $of');

/// The page "Mise en place".
Finder get onMise => find.text('Mise en place');

/// The page "Worin kochst du?".
Finder get onUtensils => find.text('Worin kochst du?');

/// The page "Fertig gekocht".
Finder get onPortions => find.text('Fertig gekocht');

/// The main button that [text] names, whatever its kind.
Finder button(String text) => find.ancestor(
  of: find.text(text),
  matching: find.bySubtype<ButtonStyleButton>(),
);

/// The cooking as it is stored.
Future<CookRun> stored(WidgetTester tester, KochmodusCookingHarness harness) =>
    harness.storedRun(tester, kochenRunId);

/// The ids of the pots the stored cooking uses; empty without pots.
Future<List<String>> storedPots(
  WidgetTester tester,
  KochmodusCookingHarness harness,
) async => switch ((await stored(tester, harness)).pots) {
  CookPotsChosen(:final pots) => [for (final pot in pots) pot.id],
  _ => const [],
};

/// Swipes the page over [over] to the left (the next step) or to the right.
Future<void> swipe(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  Finder over, {
  required bool left,
}) async {
  await tester.fling(over, Offset(left ? -500 : 500, 0), 1500);
  await harness.idle(tester);
}
