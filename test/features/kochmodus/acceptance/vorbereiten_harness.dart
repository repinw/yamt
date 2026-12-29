import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'p13_pick_fixtures.dart';

/// The id of the cooking that the page of recipe `t1` works on.
const vorbereitenRunId = 'recipe-t1';

/// "Hast du das da?": the question on the card of a line (P1).
const vorbereitenQuestion = 'Hast du das da?';

/// The key of the arrow at the right of the row of the line [lineId] on
/// "Alles bereit" (P7). The builder gives the arrow this key; the rows of
/// "Vorbereiten" have no arrow (P4).
ValueKey<String> rowArrowKey(String lineId) =>
    ValueKey<String>('kochmodus-assign-row-arrow-$lineId');

/// A cooking at the step "Vorbereiten" with the pots chosen and [lines].
CookRun vorbereitenRun(
  List<CookRunLine> lines, {
  int portions = 4,
  CookRunStep step = CookRunStep.assign,
}) => buildCookRun(
  step: step,
  portions: portions,
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const ['Alles zugeben.'],
  lines: lines,
);

/// A line that takes [take] of the Vorrat item [itemId] (in the unit of the
/// item). With [own] the cook changed its amount (in the unit of its text).
CookRunLine pickedLine(
  String id,
  String text,
  String itemId,
  int take, {
  int? own,
  CookLineConversion? conversion,
}) => textLine(
  id,
  text,
  settlement: assigned({itemId: take}),
  amount: own,
  conversion: conversion,
);

/// A Vorrat item named [name] with [amount] in grams.
InventoryItem food(String id, String name, int amount) =>
    stockItem(id, amount).copyWith(name: name);

/// "Vorbereiten" of the recipe `t1` in German, over a household whose
/// cooking and Vorrat the test sets up before [open].
class Vorbereiten {
  new _(this.tester, this.harness);

  /// Opens the page: the cooking [run] is stored first when given, else the
  /// recipe with [ingredients] starts a draft. [stock] fills the Vorrat, and
  /// [seams] say what the search of the window "Welches nimmst du?" finds.
  static Future<Vorbereiten> open(
    WidgetTester tester, {
    CookRun? run,
    List<String> ingredients = const ['500 g Hackfleisch', '200 g Karotten'],
    List<InventoryItem> stock = const [],
    List<CookRun> others = const [],
    List<String> steps = const ['Alles zugeben.'],
    PickSeams seams = const PickSeams(),
  }) async {
    final harness = await KochmodusCookingHarness.open();
    harness.extraOverrides = pickSearchOverrides(seams);
    final page = Vorbereiten._(tester, harness);
    addRecipe(
      harness,
      kochmodusRecipe(
        ingredients: run == null
            ? ingredients
            : [for (final line in run.lines) line.text],
        steps: steps,
      ),
    );
    await harness.stock(tester, stock);
    for (final other in others) {
      await harness.store(tester, other);
    }
    if (run != null) await harness.store(tester, run);
    await harness.pumpAssign(tester, 't1', locale: const Locale('de'));
    return page;
  }

  /// The widget tester.
  final WidgetTester tester;

  /// The household and the app.
  final KochmodusCookingHarness harness;

  /// The card of the line that is asked.
  Finder get card => find.byKey(KochmodusAssignStep.cardKey);

  /// The row of the line [lineId] under "Alle Zutaten".
  Finder row(String lineId) =>
      find.byKey(KochmodusIngredientRow.rowKey(lineId));

  /// Amount and name of the row of the line [lineId] ("500 g Rinderhack"); the
  /// amount stands at the right of the name (P48).
  String title(String lineId) => [
    for (final part in ['amount', 'name'])
      ...textsOf(find.byKey(Key('ingredient_${part}_assign-$lineId'))),
  ].join(' ');

  /// The texts of every `Text` under [of], white space joined to one blank.
  List<String> textsOf(Finder of) => [
    for (final rich in tester.widgetList<RichText>(
      find.descendant(of: of, matching: find.byType(RichText)),
    ))
      rich.text.toPlainText().replaceAll(RegExp(r'\s+'), ' ').trim(),
  ];

  /// All texts under [of] as one string.
  String flat(Finder of) => textsOf(of).join(' ');

  /// The sheet that is open, if any.
  Finder get sheet => find.byType(BottomSheet);

  /// All texts on screen, the page and a sheet over it.
  String get screen => flat(find.byType(MaterialApp));

  /// Taps [target] and lets the writes land.
  Future<void> tap(Finder target) async {
    await tester.tap(target.first);
    await harness.idle(tester);
  }

  /// Taps the button with the text [text] on the card.
  Future<void> tapOnCard(String text) async {
    final target = find.descendant(of: card, matching: find.text(text));
    expect(target, findsOneWidget, reason: 'Expected "$text" on the card.');
    await tap(target);
  }

  /// Taps the action with the text [text] in the open sheet.
  Future<void> tapInSheet(String text) async {
    final target = find.descendant(of: sheet, matching: find.text(text));
    expect(target, findsOneWidget, reason: 'Expected "$text" in the sheet.');
    await tap(target);
  }

  /// Taps the row of the line [lineId].
  Future<void> tapRow(String lineId) => tap(row(lineId));

  /// The cooking as stored.
  Future<CookRun> stored() => harness.storedRun(tester, vorbereitenRunId);

  /// The cooking as stored, `null` before the first change.
  Future<CookRun?> storedOrNull() =>
      tester.runAsync<CookRun?>(() => harness.cook.storedRun(vorbereitenRunId));

  /// Closes the sheet that is on top, as a tap beside it does.
  Future<void> closeSheet(Finder inSheet) async {
    Navigator.of(tester.element(inSheet.first)).pop();
    await harness.idle(tester);
    await tester.pumpAndSettle();
  }
}
