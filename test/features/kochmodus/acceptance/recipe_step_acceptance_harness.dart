import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';

/// The recipe lines of "Nudeln mit Mais und Thunfisch" (K10).
const List<String> noodleLines = [
  '200 g Nudeln',
  '1 Zwiebel',
  '1 Dose Thunfisch',
  '1 Dose Mais',
  '2 EL Mayonnaise',
];

/// The symbol the AI gave each of [noodleLines], in order.
const List<ShoppingItemIcon> noodleSymbols = [
  ShoppingItemIcon.pasta,
  ShoppingItemIcon.vegetable,
  ShoppingItemIcon.fish,
  ShoppingItemIcon.can,
  ShoppingItemIcon.spice,
];

/// The weights the AI estimated for the lines of cans (K17), keyed by the
/// line text, for the recipe's own portions.
const Map<String, int> noodleEstimates = {
  '1 Dose Thunfisch': 150,
  '1 Dose Mais': 285,
};

/// Step 1 of K10 (index 1): the sentence the amounts are marked in.
const String mixStep =
    'Zwiebel würfeln und mit Thunfisch, Mais und Mayonnaise '
    'verrühren.';

/// A step with the lines the AI assigned to it: `(line index, mention)`.
typedef StepLines = List<(int, String)>;

/// The steps of K10: one without a line, [mixStep] with four, and one that
/// names none of its foods.
const List<String> noodleSteps = [
  'Wasser aufsetzen.',
  mixStep,
  'Alles verrühren.',
];

/// What the AI assigned to [noodleSteps] (K10, K15).
const List<StepLines> noodleStepLines = [
  [],
  [(1, 'Zwiebel'), (2, 'Thunfisch'), (3, 'Mais'), (4, 'Mayonnaise')],
  [(2, ''), (3, ''), (4, '')],
];

/// The Vorrat of the cooking tests: every line of [noodleLines] has its item.
List<InventoryItem> noodleStock() => [
  stockItem('noodles', 800).copyWith(name: 'Nudeln'),
  stockItem(
    'onion',
    6000,
    unit: InventoryAmountUnit.piece,
    scale: 1000,
    servingQuantity: 80,
    servingQuantityUnit: 'g',
  ).copyWith(name: 'Zwiebel'),
  packItem('tuna', 3).copyWith(name: 'Thunfisch'),
  packItem('corn', 3).copyWith(name: 'Mais'),
  stockItem('mayo', 400).copyWith(name: 'Mayonnaise'),
];

/// The recipe `t1` with [ingredients] and [steps]. With [symbols] it carries
/// the AI assignment of those symbols and [stepLines] (the marker matches the
/// recipe); without, it is a recipe the AI gave no answer for (K16).
/// [lineWeights] are the AI's estimated weights in grams by line text
/// ([noodleEstimates]; `{}` for a recipe with no estimate, K17).
PreparedMeal assignedRecipe({
  List<String> ingredients = noodleLines,
  List<String> steps = noodleSteps,
  List<ShoppingItemIcon>? symbols = noodleSymbols,
  List<StepLines> stepLines = noodleStepLines,
  Map<String, int> lineWeights = noodleEstimates,
}) {
  final base = kochmodusRecipe(ingredients: ingredients, steps: steps).copyWith(
    name: 'Nudeln mit Mais und Thunfisch',
    recipeLineWeights: {
      for (final MapEntry(:key, :value) in lineWeights.entries)
        key: RecipeLineWeight(
          amount: value,
          unit: RecipeLineWeightUnit.gram,
          source: RecipeLineWeightSource.ai,
        ),
    },
  );
  if (symbols == null) return base;
  return base.copyWith(
    recipeAiAssignment: RecipeAiAssignment(
      key: recipeAssignmentKey(ingredients, steps),
      lines: [
        for (final symbol in symbols) RecipeLineSymbol(symbol: symbol.name),
      ],
      steps: [
        for (final lines in stepLines)
          RecipeStepAssignment(
            lines: [
              for (final (line, mention) in lines)
                RecipeStepLine(line: line, mention: mention),
            ],
          ),
      ],
    ),
  );
}

/// The run of [recipe] in the guide at step [index], every line taking from
/// the Vorrat of [noodleStock] (lines past its five stay ignored-free: they
/// use the first item).
CookRun guideRun(PreparedMeal recipe, int index) {
  const items = ['noodles', 'onion', 'tuna', 'corn', 'mayo'];
  const takes = [200, 1000, 1, 1, 30];
  final lines = recipe.recipeIngredients;
  return buildCookRun(
    step: CookRunStep.cook,
    pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
    steps: recipe.recipeInstructions,
    lines: [
      for (var i = 0; i < lines.length; i++)
        textLine(
          'line-$i',
          lines[i],
          settlement: assigned({items[i % items.length]: takes[i % 5]}),
        ),
    ],
  ).useGuide(on: true).guideTo(index);
}

/// Stores the recipe and its run and opens the guide at step [index], in
/// German.
Future<void> openGuide(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  PreparedMeal recipe,
  int index,
) async {
  addRecipe(harness, recipe);
  await harness.stock(tester, noodleStock());
  final run = guideRun(recipe, index);
  await harness.store(tester, run);
  await harness.pumpRun(tester, run.id, locale: const Locale('de'));
}

/// Opens "Vorbereiten" of [recipe] (nothing stored yet), in German.
Future<void> openPrepare(
  WidgetTester tester,
  KochmodusCookingHarness harness,
  PreparedMeal recipe, {
  required Widget page,
  List<InventoryItem>? stock,
  List<RouteBase> routes = const [],
}) async {
  addRecipe(harness, recipe);
  await harness.stock(tester, stock ?? noodleStock());
  await openPage(
    tester,
    harness,
    page,
    routes: routes,
    locale: const Locale('de'),
  );
}

/// Lets a test show a Vorrat photo: the image cache of product photos asks
/// the platform for a folder, and its cleanup timer (10 s,
/// `flutter_cache_manager`) must not outlive the test, so [drainImageCache]
/// at the end of the test lets it run out.
void allowPhotos(WidgetTester tester) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => Directory.systemTemp.path,
  );
}

/// Lets the cleanup timer of the image cache run out (see [allowPhotos]).
Future<void> drainImageCache(WidgetTester tester) =>
    tester.pump(const Duration(seconds: 11));

/// Key of the tile of the line [lineId] in a cooking step.
ValueKey<String> tileKey(String lineId) =>
    ValueKey<String>('cook-step-tile-$lineId');

/// Every tile of the step on screen.
Finder get allTiles => find.byWidgetPredicate((widget) {
  final key = widget.key;
  return key is ValueKey<String> && key.value.startsWith('cook-step-tile-');
}, description: 'a cook step tile');

/// [text] with no-break spaces turned into plain ones.
String plain(String text) => text.replaceAll(' ', ' ').replaceAll(' ', ' ');

/// The text of a [Text], whether it is plain or rich.
String textOf(Text text) =>
    plain(text.data ?? text.textSpan?.toPlainText() ?? '');

/// The texts of every [Text] below [scope], plain spaces only.
List<String> textsIn(WidgetTester tester, Finder scope) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: scope, matching: find.byType(Text)),
  ))
    textOf(text),
];

/// The texts below [scope] joined by a space.
String joined(WidgetTester tester, Finder scope) =>
    textsIn(tester, scope).join(' ');

/// A [Text] whose whole text is [text], whatever the spaces.
Finder textExactly(String text) => find.byWidgetPredicate(
  (widget) => widget is Text && textOf(widget) == plain(text),
  description: 'a Text reading "$text"',
);

/// The symbols (icons) of the discs below [scope].
List<ShoppingItemIcon> iconsIn(WidgetTester tester, Finder scope) => [
  for (final disc in tester.widgetList<ShoppingItemDisc>(
    find.descendant(of: scope, matching: find.byType(ShoppingItemDisc)),
  ))
    disc.icon,
];

/// The rich text of the step sentence that reads [sentence] in full.
Finder sentence(String sentence) => find.byWidgetPredicate(
  (widget) =>
      widget is RichText && plain(widget.text.toPlainText()) == sentence,
  description: 'the sentence "$sentence"',
);

/// Per character of the sentence [text]: its style.
List<(String, TextStyle?)> styledChars(InlineSpan text) {
  final chars = <(String, TextStyle?)>[];
  void walk(InlineSpan span, TextStyle? inherited) {
    if (span is! TextSpan) return;
    final style = span.style == null
        ? inherited
        : (inherited?.merge(span.style) ?? span.style);
    for (final char in (span.text ?? '').characters) {
      chars.add((char, style));
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      walk(child, style);
    }
  }

  walk(text, null);
  return chars;
}

/// Whether every character of [phrase] in the sentence [rich] has one style
/// that no character outside all of [phrases] has.
bool isMarked(RichText rich, String phrase, List<String> phrases) {
  final chars = styledChars(rich.text);
  final text = plain(chars.map((c) => c.$1).join());
  final at = text.indexOf(phrase);
  if (at < 0) return false;
  final inside = {for (var i = at; i < at + phrase.length; i++) chars[i].$2};
  if (inside.length != 1) return false;
  final marked = inside.single;
  final outside = <TextStyle?>{};
  for (var i = 0; i < chars.length; i++) {
    final isInside = phrases.any((other) {
      final start = text.indexOf(other);
      return start >= 0 && i >= start && i < start + other.length;
    });
    if (!isInside) outside.add(chars[i].$2);
  }
  return marked != null && !outside.contains(marked);
}
