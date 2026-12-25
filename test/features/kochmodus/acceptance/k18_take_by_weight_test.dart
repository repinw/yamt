import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import '../presentation/kochmodus_page_harness.dart';
import 'recipe_step_acceptance_harness.dart';

/// The answer "Beim Kochen wiegen" (K18). The enum value
/// `KochmodusTakeAnswer.later` does not exist yet, so the key is spelled out.
const laterKey = ValueKey<String>('kochmodus-take-later');

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  CookRun run(List<CookRunLine> lines) => buildCookRun(
    pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
    steps: const [],
    lines: lines,
  );

  InventoryItem food(
    String id,
    String name,
    int amount, {
    InventoryAmountUnit unit = InventoryAmountUnit.gram,
  }) => stockItem(id, amount, unit: unit).copyWith(name: name);

  Future<void> open(
    WidgetTester tester,
    CookRunLine line,
    List<InventoryItem> items,
  ) async {
    await harness.stock(tester, items);
    await harness.store(tester, run([line, textLine('b', 'Milch')]));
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

  Future<void> pick(WidgetTester tester, String itemId) async {
    await tap(tester, KochmodusCardAnswers.haveKey);
    await tap(tester, pickRowKey(itemId));
  }

  Future<CookRunLine> lineA(WidgetTester tester) async =>
      (await harness.storedRun(
        tester,
        'recipe-t1',
      )).lines.singleWhere((line) => line.id == 'a');

  final sheet = find.byType(KochmodusTakeSheet);
  Finder answer(KochmodusTakeAnswer a) =>
      find.byKey(KochmodusTakeSheet.answerKey(a));

  /// The three answers of a K18 sheet: no "wie im Rezept", "[all] · alles",
  /// "Andere Menge", "Beim Kochen wiegen".
  void expectWeightAnswers(WidgetTester tester, String all) {
    expect(sheet, findsOneWidget);
    expect(answer(KochmodusTakeAnswer.recipe), findsNothing);
    expect(
      joined(tester, answer(KochmodusTakeAnswer.all)),
      contains('$all · alles'),
    );
    expect(
      joined(tester, answer(KochmodusTakeAnswer.other)),
      contains('Andere Menge'),
    );
    expect(
      joined(tester, find.byKey(laterKey)),
      contains('Beim Kochen wiegen'),
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.textContaining('wie im Rezept'),
      ),
      findsNothing,
    );
  }

  group('K18: the sheet opens for a food kept by weight', () {
    final rows = <(String, String, InventoryItem, String)>[
      (
        '1 Zwiebel',
        'Zwiebel rot, 500 g',
        food('f', 'Zwiebel rot', 500),
        '500 g',
      ),
      (
        '2 EL Mayonnaise',
        'Mayonnaise, 250 ml',
        food('f', 'Mayonnaise', 250, unit: InventoryAmountUnit.milliliter),
        '250 ml',
      ),
      ('1 Dose Mais', 'Mais, 285 g', food('f', 'Mais', 285), '285 g'),
      ('Salz', 'Salz, 1000 g', food('f', 'Salz', 1000), '1 kg'),
    ];
    for (final (text, label, item, all) in rows) {
      testWidgets('K18: "$text" with $label asks how much', (tester) async {
        await open(tester, textLine('a', text), [item]);

        await pick(tester, 'f');

        expectWeightAnswers(tester, all);
      });
    }
  });

  group('K18: the sheet stays away', () {
    testWidgets('K18: a line already weighed at 90 g asks nothing', (
      tester,
    ) async {
      await open(tester, textLine('a', '1 Zwiebel', weighed: 90), [
        food('f', 'Zwiebel rot', 500),
      ]);

      await pick(tester, 'f');

      expect(sheet, findsNothing);
      expect((await lineA(tester)).weighed, 90);
    });
  });

  group('K18: lines that count in the unit of the food are unchanged', () {
    testWidgets('K18: 400 g Nudeln on 500 g opens with "400 g · wie im '
        'Rezept"', (tester) async {
      await open(tester, textLine('a', '400 g Nudeln'), [
        food('f', 'Nudeln', 500),
      ]);

      await pick(tester, 'f');

      expect(sheet, findsOneWidget);
      expect(
        joined(tester, answer(KochmodusTakeAnswer.recipe)),
        contains('400 g · wie im Rezept'),
      );
    });

    testWidgets('K18: 200 g Nudeln on 1 kg asks nothing', (tester) async {
      await open(tester, textLine('a', '200 g Nudeln'), [
        food('f', 'Nudeln', 1000),
      ]);

      await pick(tester, 'f');

      expect(sheet, findsNothing);
    });
  });

  group('K18: what each answer leaves on the line', () {
    Future<void> openOnion(WidgetTester tester) async {
      await open(tester, textLine('a', '1 Zwiebel'), [
        food('f', 'Zwiebel rot', 500),
      ]);
      await pick(tester, 'f');
    }

    void expectWaitsForWeighing(WidgetTester tester) {
      final card = find.byKey(KochmodusEnteredCard.cardKey);
      expect(
        joined(tester, card),
        contains('Aus dem Vorrat. 500 g da. Gewogen wird beim Kochen.'),
      );
    }

    testWidgets('K18: "500 g · alles" weighs the line at 500 g', (
      tester,
    ) async {
      await openOnion(tester);

      await tap(tester, KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.all));

      expect((await lineA(tester)).weighed, 500);
      expect(
        joined(tester, find.byType(KochmodusAssignPage)),
        isNot(contains('Gewogen wird beim Kochen')),
      );
    });

    testWidgets('K18: "Andere Menge" opens "Wiegen" for 1 Zwiebel', (
      tester,
    ) async {
      await openOnion(tester);

      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.other),
      );

      expect(find.byKey(KochmodusWeighSheet.confirmKey), findsOneWidget);
      expect(
        joined(tester, find.byType(KochmodusWeighSheet)),
        contains('Zwiebel'),
      );
    });

    testWidgets('K18: "Andere Menge", 90 g, confirm weighs the line at 90 g', (
      tester,
    ) async {
      await openOnion(tester);

      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.other),
      );
      for (final digit in [9, 0]) {
        await tester.tap(find.byKey(KochmodusWeighSheet.digitKey(digit)));
        await tester.pump();
      }
      await tap(tester, KochmodusWeighSheet.confirmKey);

      expect((await lineA(tester)).weighed, 90);
    });

    // Changed 2026-12-25 (was: as "Beim Kochen wiegen"): closing stores
    // nothing, the line is as before the pick.
    void expectNothingStored(WidgetTester tester, CookRunLine line) {
      expect(line.weighed, isNull);
      expect(line.settlement, isA<LineOpen>());
      expect(
        joined(tester, find.byType(KochmodusAssignPage)),
        isNot(contains('Gewogen wird beim Kochen')),
      );
    }

    testWidgets('K18: "Andere Menge", closing "Wiegen" stores nothing', (
      tester,
    ) async {
      await openOnion(tester);

      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.other),
      );
      await tester.tapAt(const Offset(5, 5));
      await harness.idle(tester);

      expect(find.byKey(KochmodusWeighSheet.confirmKey), findsNothing);
      expectNothingStored(tester, await lineA(tester));
    });

    testWidgets('K18: "Beim Kochen wiegen" leaves no weight and says so', (
      tester,
    ) async {
      await openOnion(tester);

      await tap(tester, laterKey);

      expect((await lineA(tester)).weighed, isNull);
      expectWaitsForWeighing(tester);
    });

    testWidgets('K18: closing the sheet stores nothing', (tester) async {
      await openOnion(tester);
      expect(sheet, findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await harness.idle(tester);

      expect(sheet, findsNothing);
      expectNothingStored(tester, await lineA(tester));
    });
  });
}
