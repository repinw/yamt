import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'p13_pick_fixtures.dart';
import 'vorbereiten_harness.dart';

// The page "Vorbereiten" of the recipe `t1` in German with the servers behind
// "Nicht wiegen" (P43) faked: the plain food server, the AI estimate and the
// connection are the seams of the search (`PickSeams`, p13_pick_fixtures).
// Own file on purpose: `Vorbereiten` installs no fakes for the estimate.

/// The page "Vorbereiten" over fakes for the estimate of "Nicht wiegen".
class Estimating {
  new _(this.tester, this.harness, this.seams, this.queries);

  /// Opens the page of the stored cooking [run], whose lines are the
  /// recipe's. [plainFoods], [estimateFails], [offline] and [gated] say what
  /// the servers answer; with [gated] the estimate waits until the test
  /// completes it.
  static Future<Estimating> open(
    WidgetTester tester, {
    required CookRun run,
    List<PlainFood> plainFoods = const [],
    bool estimateFails = false,
    bool offline = false,
    bool plainFails = false,
    bool gated = false,
    List<InventoryItem> stock = const [],
    double textScale = 1,
    Map<String, RecipeLineWeight> recipeWeights = const {},
  }) async {
    final queries = PickQueries();
    if (gated) {
      queries.estimateGate = Completer<void>();
      addTearDown(() {
        if (!queries.estimateGate!.isCompleted) {
          queries.estimateGate!.complete();
        }
      });
    }
    final seams = PickSeams(
      plainFoods: plainFoods,
      estimateFails: estimateFails,
      offline: offline,
      plainFails: plainFails,
      queries: queries,
    );
    final harness = await KochmodusCookingHarness.open();
    harness.extraOverrides = pickSearchOverrides(seams);
    addRecipe(
      harness,
      kochmodusRecipe(ingredients: [for (final line in run.lines) line.text])
          .copyWith(recipeLineWeights: recipeWeights),
    );
    await harness.stock(tester, stock);
    await harness.store(tester, run);
    await harness.pumpAssign(
      tester,
      't1',
      locale: const Locale('de'),
      textScale: textScale == 1 ? null : textScale,
    );
    return Estimating._(tester, harness, seams, queries);
  }

  /// The widget tester.
  final WidgetTester tester;

  /// The household and the app.
  final KochmodusCookingHarness harness;

  /// What the servers answer.
  final PickSeams seams;

  /// What the servers were asked.
  final PickQueries queries;

  /// Lets the waiting estimate answer, then lets the writes land.
  Future<void> release() async {
    queries.estimateGate!.complete();
    await harness.idle(tester);
  }

  /// The card of the line that is asked.
  Finder get card => find.byKey(KochmodusAssignStep.cardKey);

  /// The row of the line [lineId].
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

  /// Taps the row of [lineId], then [action] in its sheet.
  Future<void> tapRowAction(String lineId, String action) async {
    await tap(row(lineId));
    await tapInSheet(action);
  }

  /// The cooking as stored.
  Future<CookRun> stored() => harness.storedRun(tester, vorbereitenRunId);

  /// The line [lineId] as stored.
  Future<CookRunLine> line(String lineId) async =>
      (await stored()).lineOf(lineId)!;

  /// Lets time pass, so that nothing asks again by itself.
  Future<void> waitAWhile() async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
  }
}

/// The ids of the foods that [line] takes from, in the order of its takes.
List<String> takenItemIds(CookRunLine line) => switch (line.settlement) {
  LineAssigned(:final takes) => [for (final take in takes) take.itemId],
  _ => const <String>[],
};

/// A row that says the weight we assume as its amount, "≈ 5 g", and the state
/// "nicht gewogen" (P43, P48, once the estimate has a weight).
final Matcher saysWeightRow = allOf(
  anyElement(matches(RegExp(r'^≈ [\d.,]+ g$'))),
  contains('nicht gewogen'),
);

/// A row whose state is "nicht gewogen", with or without the weight.
final Matcher saysStateRow = anyElement(startsWith('nicht gewogen'));
