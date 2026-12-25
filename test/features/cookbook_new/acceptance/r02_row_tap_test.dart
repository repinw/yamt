// R2: a row tap opens "Vorbereiten" only while a cooking runs.
//
// Changed 2026-12-23 (user: "ja, nichts passieren"): without a cooking a tap
// on a row opens nothing; the old test that a tap opens "Hast du das da?"
// there is replaced. Row tap, arrow and the page's own checks are also in
// r01_r02_page_rows_test.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_cached_network_image.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../../kochmodus/acceptance/p13_pick_fixtures.dart'
    show PickSeams, pickSearchOverrides;
import '../../kochmodus/acceptance/p13_pick_harness.dart' show pickOwn;
import '../../recipes/cook_run_fixtures.dart';
import 'acceptance_harness.dart';

const _lines = ['1 kg Kartoffeln', '1 l Gemüsebrühe', '2 Zwiebeln'];

void main() {
  final soup = savedRecipe(
    id: 'soup',
    name: 'Kartoffelsuppe',
    portions: 4,
    lines: _lines,
    assignment: assignmentOf(_lines, const []),
  );

  Finder broth() => find.descendant(
    of: find.byKey(const ValueKey<String>('recipe-ingredient-1')),
    matching: find.textContaining('Gemüsebrühe', findRichText: true),
  );

  Future<CookbookAcceptance> openSoup(WidgetTester tester) async {
    final app = await CookbookAcceptance.open(
      recipes: [soup],
      stock: [
        stockNamed('k', 'Kartoffeln'),
        stockNamed(
          'b',
          'Gemüsebrühe',
          imageUrl: 'https://example.test/bruehe.jpg',
          unit: InventoryAmountUnit.milliliter,
        ),
      ],
    );
    // The pick sheet is the shared search: its servers are fakes.
    app.extraOverrides = pickSearchOverrides(const PickSeams());
    await app.start(tester);
    await app.openRecipe(tester, 'soup');
    expect(broth(), findsOneWidget, reason: 'The row "1 l Gemüsebrühe".');
    return app;
  }

  /// A cooking of the soup, as the app stores it: Kochen only stores a run
  /// with the first answer in "Vorbereiten", so the test stores one itself.
  Future<void> startCooking(WidgetTester tester, CookbookAcceptance app) async {
    final run = buildCookRun(
      id: 'recipe-soup',
      recipeId: 'soup',
      lines: [
        for (final (index, text) in _lines.indexed)
          CookRunLine(
            id: 'line-$index',
            text: text,
            origin: CookLineOrigin.recipe,
            conversion: null,
            amount: null,
            amountPortions: null,
            amountUnit: null,
            settlement: const LineOpen(),
            weighed: null,
            potId: null,
            addedItemIds: const [],
          ),
      ],
    );
    await tester.runAsync(() => app.kitchen.runs.create(run));
    await app.settle(tester);
  }

  testWidgets('R2: without a cooking a tap on "1 l Gemüsebrühe" opens '
      'nothing and starts nothing', (tester) async {
    final app = await openSoup(tester);

    await tester.tap(broth());
    await app.settle(tester);

    expect(textIgnoringCase('Hast du das da?'), findsNothing);
    expect(find.byKey(KochmodusAssignStep.cardKey), findsNothing);
    expect(broth(), findsOneWidget, reason: 'The page stays as it is.');
    final run = await tester.runAsync(
      () => app.kitchen.runs.load('recipe-soup'),
    );
    expect(run, isNull, reason: 'The tap starts no cooking.');
  });

  testWidgets('R2: while a cooking runs, a tap on "1 l Gemüsebrühe" opens '
      '"Hast du das da?" for that line, and chooses nothing', (tester) async {
    final app = await openSoup(tester);
    await startCooking(tester, app);

    await tester.tap(broth());
    await app.settle(tester);

    final card = find.byKey(KochmodusAssignStep.cardKey);
    expect(card, findsOneWidget);
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('Gemüsebrühe', findRichText: true),
      ),
      findsOneWidget,
      reason: 'The card asks for the tapped line.',
    );
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('Kartoffeln', findRichText: true),
      ),
      findsNothing,
      reason: 'Not for the first line of the recipe.',
    );
    final run = await tester.runAsync(
      () => app.kitchen.runs.load('recipe-soup'),
    );
    expect(
      (run?.lines ?? const []).where((line) => line.settlement is LineAssigned),
      isEmpty,
      reason: 'The tap itself assigns no Vorrat item.',
    );
    await app.drainImageCache(tester);
  });

  testWidgets('R2: after "Hab ich" with an item with a photo the row shows '
      'the photo and "bereit"', (tester) async {
    final app = await openSoup(tester);
    await startCooking(tester, app);
    await tester.tap(broth());
    await app.settle(tester);
    expect(textIgnoringCase('Hast du das da?'), findsOneWidget);

    await tester.tap(find.byKey(KochmodusCardAnswers.haveKey));
    await app.settle(tester);
    await tester.tap(pickOwn('b'));
    await app.settle(tester);
    app.router.pop();
    await app.settle(tester);

    final row = find.byKey(const ValueKey<String>('recipe-ingredient-1'));
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.byType(AppCachedNetworkImage)),
      findsOneWidget,
    );
    expect(find.descendant(of: row, matching: find.text('bereit')), findsOne);
    expect(find.text('Aus deinem Vorrat gewählt'), findsNothing);
    await app.drainImageCache(tester);
  });
}
