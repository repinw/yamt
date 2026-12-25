import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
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
    CookRun run, {
    List<InventoryItem> items = const [],
    CookRun? other,
    PickSeams seams = const PickSeams(),
    Locale locale = const Locale('en'),
  }) async {
    usePickSeams(harness, seams);
    await harness.stock(tester, items);
    if (other != null) await harness.store(tester, other);
    await harness.store(tester, run);
    await openPage(
      tester,
      harness,
      const KochmodusAssignPage(recipeId: 't1'),
      locale: locale,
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

  Finder onCard(String text) => find.descendant(
    of: find.byKey(KochmodusAssignStep.cardKey),
    matching: find.text(text),
  );

  group('milk of several words is no stand-in for pudding rice', () {
    testWidgets('"Hab ich" shows the milk under all, not as a suggestion, and '
        'the card names no stock before', (tester) async {
      final milk = stockItem(
        'milk',
        1000,
        unit: InventoryAmountUnit.milliliter,
      ).copyWith(name: 'Fettarme H-Milch');
      await open(
        tester,
        _run([textLine('a', '250 g Milchreis')]),
        items: [milk],
        other: otherRun({'milk': 1000}),
      );
      final l10n = harness.l10n(tester);

      expect(onCard('Fettarme H-Milch'), findsNothing);
      expect(
        find.text(l10n.kochmodusPickerHeldFor('Pfannkuchen')),
        findsNothing,
      );

      await tap(tester, KochmodusCardAnswers.haveKey);

      expect(find.byKey(pickRowKey('milk')), findsOneWidget);
      expect(find.text('Passt vielleicht'), findsNothing);
      expect(find.text(l10n.kochmodusPickerSuggested), findsNothing);
    });
  });

  group('every matching Vorrat food is planned for something else', () {
    final rice = namedStock('rice', 'Reis', 800);

    CookRun mine() =>
        _run([textLine('a', '500 g Reis'), textLine('b', 'Milch')]);

    testWidgets('the card claims nothing about the food', (tester) async {
      await open(tester, mine(), items: [rice], other: otherRun({'rice': 800}));

      expect(
        find.descendant(
          of: find.byKey(KochmodusAssignStep.cardKey),
          matching: find.textContaining('Pfannkuchen'),
        ),
        findsNothing,
      );
    });
  });

  group('the only match is planned for something else', () {
    final rice = namedStock('rice', 'Reis', 800);
    // The server finds the pack of the same product the Vorrat holds, and a
    // fresh one with another barcode.
    const hit = BrandHit('fresh', 'Reis frisch');

    CookRun mine({List<CookRunLine> extra = const []}) =>
        _run([textLine('a', '500 g Reis'), ...extra]);

    Future<void> openAndSearch(
      WidgetTester tester, {
      CookRun? other,
      List<CookRunLine> extra = const [],
    }) async {
      await open(
        tester,
        mine(extra: extra),
        items: [rice],
        other: other,
        seams: const PickSeams(brandHits: [hit]),
        locale: const Locale('de'),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      // The Vorrat shows the planned rice at once; the search is in the same
      // window.
      expect(find.byKey(pickRowKey('rice')), findsOneWidget);
      await pickBrandHit(tester, harness, 'Reis', 'fresh');
      // 500 g of a 1 kg pack: the cook is asked how much he takes.
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
      for (final answer in [
        KochmodusTakeAnswer.recipe,
        KochmodusTakeAnswer.all,
        KochmodusTakeAnswer.other,
      ]) {
        expect(
          find.byKey(KochmodusTakeSheet.answerKey(answer)),
          findsOneWidget,
        );
      }
      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe),
      );
    }

    Future<void> expectNewPackTaken(WidgetTester tester) async {
      final run = await harness.storedRun(tester, 'recipe-t1');
      final takes =
          (run.lines.singleWhere((line) => line.id == 'a').settlement
                  as LineAssigned)
              .takes;
      // The pack goes in under a new id; the planned one stays untouched.
      expect(takes, hasLength(1));
      expect(takes.single.itemId, isNot('rice'));
      expect(takes.single.amount, 500);
      expect(
        harness.cook.inventory.items.map((item) => item.name),
        containsAll(['Reis', 'Reis frisch']),
      );
      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
    }

    testWidgets('a new pack from the search is taken, not the planned one', (
      tester,
    ) async {
      await openAndSearch(tester, other: otherRun({'rice': 800}));

      await expectNewPackTaken(tester);
    });

    testWidgets('the same holds when another line of this cooking took it', (
      tester,
    ) async {
      await openAndSearch(
        tester,
        extra: [
          textLine('b', '800 g Reis', settlement: assigned({'rice': 800})),
        ],
      );

      await expectNewPackTaken(tester);
    });
  });

  group('a line without an amount and a food that is planned', () {
    testWidgets('does not say "verplant", and the cook can choose the food', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', 'Pfeffer'), textLine('b', 'Milch')]),
        items: [namedStock('pepper', 'Pfeffer', 500)],
        other: otherRun({'pepper': 500}),
        locale: const Locale('de'),
      );
      final l10n = harness.l10n(tester);

      await tap(tester, KochmodusCardAnswers.haveKey);

      expect(find.byKey(pickRowKey('pepper')), findsOneWidget);
      expect(find.text(l10n.kochmodusPickerHeld), findsNothing);
      expect(
        find.text(l10n.kochmodusPickerHeldFor('Pfannkuchen')),
        findsNothing,
      );
      // The food covers a line without an amount: the tap picks it.
      await tap(tester, pickRowKey('pepper'));
      final run = await harness.storedRun(tester, 'recipe-t1');
      final line = run.lines.singleWhere((line) => line.id == 'a');
      expect((line.settlement as LineAssigned).takes.single.itemId, 'pepper');
    });
  });

  group('the picker names what is planned', () {
    final held = namedStock('rice', 'Reis', 800);
    final free = namedStock('free', 'Reis Bio', 500);
    final noodles = namedStock('noodles', 'Nudeln', 100);

    CookRun mine({List<CookRunLine> extra = const []}) =>
        _run([textLine('a', '500 g Reis'), ...extra]);

    Future<void> openPicker(
      WidgetTester tester, {
      CookRun? other,
      List<CookRunLine> extra = const [],
    }) async {
      await open(
        tester,
        mine(extra: extra),
        items: [held, free, noodles],
        other: other,
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
    }

    testWidgets('says for which cooking, not a red "missing"', (tester) async {
      await openPicker(tester, other: otherRun({'rice': 800}));
      final l10n = harness.l10n(tester);

      final row = find.byKey(pickRowKey('rice'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(
          of: row,
          matching: find.text(l10n.kochmodusPickerHeldFor('Pfannkuchen')),
        ),
        findsOneWidget,
      );
      expect(find.byKey(pickRowKey('free')), findsOneWidget);
    });

    testWidgets('says just "planned" when the cooking itself holds it', (
      tester,
    ) async {
      await openPicker(
        tester,
        extra: [
          textLine('b', '800 g Reis', settlement: assigned({'rice': 800})),
        ],
      );
      final l10n = harness.l10n(tester);

      expect(
        find.descendant(
          of: find.byKey(pickRowKey('rice')),
          matching: find.text(l10n.kochmodusPickerHeld),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows every Vorrat food at once, the name matches first', (
      tester,
    ) async {
      await openPicker(tester, other: otherRun({'rice': 800}));
      final l10n = harness.l10n(tester);

      expect(find.text(l10n.kochmodusPickerSuggested), findsOneWidget);
      expect(find.text(l10n.kochmodusPickerAll), findsOneWidget);
      expect(find.byKey(pickRowKey('noodles')), findsOneWidget);
      // Too little of a food that is no match is no red "missing".
      expect(
        find.descendant(
          of: find.byKey(pickRowKey('noodles')),
          matching: find.textContaining('missing'),
        ),
        findsNothing,
      );
    });
  });
}
