import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../acceptance/p13_pick_fixtures.dart' show BrandHit, PickSeams;
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import 'kochmodus_cooking_harness.dart';
import 'kochmodus_held_support.dart';
import 'kochmodus_page_harness.dart';
import 'kochmodus_pick_support.dart';

// P11, P15, P17, K18: a line that holds a Vorrat food takes "Anderes nehmen"
// and finds a food in the search of the window "Welches nimmst du?".

const _runId = 'recipe-t1';

CookRun _run(List<CookRunLine> lines) => buildCookRun(
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const [],
  lines: lines,
);

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(
    WidgetTester tester,
    CookRun run,
    List<InventoryItem> items, {
    int pack = 500,
  }) async {
    usePickSeams(
      harness,
      PickSeams(brandHits: [BrandHit('fresh', 'Hack frisch', size: '$pack g')]),
    );
    await harness.stock(tester, items);
    await harness.store(tester, run);
    await openPage(
      tester,
      harness,
      const KochmodusAssignPage(recipeId: 't1'),
      locale: const Locale('de'),
      routes: [
        GoRoute(
          path: AppRoutes.homeCookRun,
          builder: (context, state) =>
              KochmodusPage.run(runId: state.pathParameters['runId']!),
        ),
      ],
    );
  }

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await harness.idle(tester);
  }

  Future<List<ItemTake>> takes(WidgetTester tester) async {
    final run = await harness.storedRun(tester, _runId);
    final line = run.lines.singleWhere((line) => line.id == 'a');
    return (line.settlement as LineAssigned).takes;
  }

  // The line holds the Vorrat food "mince" and offers "Anderes nehmen".
  Future<void> openCovered(
    WidgetTester tester,
    String text, {
    int pack = 500,
  }) async {
    await open(tester, _run([textLine('a', text), textLine('b', 'Milch')]), [
      namedStock('mince', 'Hack', 1000),
    ], pack: pack);
    await tap(tester, KochmodusCardAnswers.haveKey);
    await tap(tester, pickRowKey('mince'));
    await tap(tester, KochmodusEnteredCard.changeKey);
  }

  group('"Anderes nehmen" and then the search', () {
    final recipe = KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe);

    testWidgets('a found pack replaces the old food, and the question comes '
        'when the pack holds little more than the need', (tester) async {
      await openCovered(tester, '400 g Hack');

      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickBrandHit(tester, harness, 'Hack', 'fresh');

      expect(find.byKey(recipe), findsOneWidget);
      await tap(tester, recipe);

      final held = await takes(tester);
      expect(held, hasLength(1));
      expect(held.single.itemId, isNot('mince'));
      expect(held.single.amount, 400);
    });

    testWidgets('a pack that holds plenty asks nothing and is the only food', (
      tester,
    ) async {
      await openCovered(tester, '200 g Hack', pack: 1000);

      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickBrandHit(tester, harness, 'Hack', 'fresh');

      expect(find.byKey(recipe), findsNothing);
      final held = await takes(tester);
      expect(held, hasLength(1));
      expect(held.single.itemId, isNot('mince'));
      expect(held.single.amount, 200);
    });

    testWidgets('closing the window without a pick changes nothing', (
      tester,
    ) async {
      await openCovered(tester, '200 g Hack');
      final before = await takes(tester);

      await tap(tester, KochmodusCardAnswers.haveKey);
      expect(find.byKey(pickWindowKey), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await harness.idle(tester);

      expect(find.byKey(pickWindowKey), findsNothing);
      expect(await takes(tester), before);
    });

    testWidgets('"Zweite Packung" keeps the old food and adds the pack', (
      tester,
    ) async {
      await open(
        tester,
        _run([
          textLine('a', '400 g Hack', settlement: assigned({'mince': 300})),
        ]),
        [namedStock('mince', 'Hack', 300)],
        pack: 1000,
      );
      await tap(tester, KochmodusCardAnswers.secondPackKey);
      await pickBrandHit(tester, harness, 'Hack', 'fresh');

      final held = await takes(tester);
      expect(held.map((take) => take.itemId), contains('mince'));
      expect(held, hasLength(2));
      expect(held.fold<int>(0, (sum, take) => sum + take.amount), 400);
    });

    testWidgets('a page that is gone while the question is open stores the '
        "pack with the recipe's amount", (tester) async {
      await openCovered(tester, '400 g Hack');
      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickBrandHit(tester, harness, 'Hack', 'fresh');
      expect(find.byKey(recipe), findsOneWidget);

      // The cook leaves the page while the sheet is open.
      harness.router.go('/');
      await harness.idle(tester);
      await tester.pumpAndSettle();

      final held = await takes(tester);
      expect(held, hasLength(1));
      expect(held.single.itemId, isNot('mince'));
      expect(held.single.amount, 400);
      expect(
        harness.cook.inventory.items.map((item) => item.name),
        contains('Hack frisch'),
      );
    });
  });
}
