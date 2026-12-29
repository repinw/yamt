import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/inventory_stock_amount_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_assign_page.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_page.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_entered_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ingredient_row.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_ready_card.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_row_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../acceptance/p13_pick_fixtures.dart' show BrandHit, PickSeams;
import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import 'kochmodus_cooking_harness.dart';
import 'kochmodus_page_harness.dart';
import 'kochmodus_pick_support.dart';

const _runId = 'recipe-t1';

CookRun _run(List<CookRunLine> lines, {List<String>? steps}) => buildCookRun(
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: steps ?? const [],
  lines: lines,
);

InventoryItem _named(String id, String name, int amount) =>
    stockItem(id, amount).copyWith(name: name);

// The confirmation line keeps amounts and units together with no-break
// spaces.
String _held(String amount) => amount.replaceAll(' ', '\u00A0');

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(
    WidgetTester tester,
    CookRun run, {
    List<InventoryItem> items = const [],
    PickSeams seams = const PickSeams(),
    Locale locale = const Locale('en'),
  }) async {
    usePickSeams(harness, seams);
    await harness.stock(tester, items);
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

  Future<CookRun> stored(WidgetTester tester) =>
      harness.storedRun(tester, _runId);

  CookRunLine lineOf(CookRun run, String id) =>
      run.lines.singleWhere((line) => line.id == id);

  Finder onCard(String text) => find.descendant(
    of: find.byKey(KochmodusAssignStep.cardKey),
    matching: find.text(text),
  );

  String? state(WidgetTester tester, String lineId) => tester
      .widget<Text>(find.byKey(Key('ingredient_state_assign-$lineId')))
      .data;
  Finder badge(String lineId, IconData icon) => find.descendant(
    of: find.byKey(KochmodusIngredientRow.rowKey(lineId)),
    matching: find.byIcon(icon),
  );

  group('the card and the answers', () {
    testWidgets('the first unanswered ingredient is on the card', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', '500 g Hack'), textLine('b', 'Milch')]),
      );

      expect(onCard('Hack'), findsOneWidget);
      expect(onCard('Milch'), findsNothing);
      expect(find.byKey(KochmodusIngredientRow.rowKey('a')), findsOne);
      expect(find.byKey(KochmodusIngredientRow.rowKey('b')), findsOne);
    });

    testWidgets('"Kaufen" and "Weglassen" settle the line and move on', (
      tester,
    ) async {
      await open(
        tester,
        _run([
          textLine('a', '500 g Hack'),
          textLine('b', 'Milch'),
          textLine('c', '2 Eier'),
        ]),
      );

      await tap(tester, KochmodusCardAnswers.shopKey);
      expect(onCard('Milch'), findsOneWidget);
      await tap(tester, KochmodusCardAnswers.ignoreKey);
      expect(onCard('Eier'), findsOneWidget);

      final run = await stored(tester);
      expect(lineOf(run, 'a').settlement, isA<LineShopping>());
      expect(lineOf(run, 'b').settlement, isA<LineIgnored>());
      expect(lineOf(run, 'c').settlement, isA<LineOpen>());
    });

    testWidgets('a tap on a row of "Alle Zutaten" puts it on the card, the '
        'row shows the state of its answer', (tester) async {
      await open(
        tester,
        _run([
          textLine('a', '500 g Hack'),
          textLine('b', 'Milch'),
          textLine('c', '2 Eier'),
          textLine('d', '1 Zwiebel'),
        ]),
      );
      await tap(tester, KochmodusCardAnswers.shopKey);
      await tap(tester, KochmodusCardAnswers.ignoreKey);
      final l10n = harness.l10n(tester);
      expect(state(tester, 'a'), l10n.kochmodusRowShopping);
      expect(state(tester, 'b'), l10n.kochmodusRowIgnored);
      expect(badge('c', Icons.check_rounded), findsNothing);

      // An open row puts its line on the card; the card can be closed.
      await tap(tester, KochmodusIngredientRow.rowKey('d'));
      expect(onCard('Zwiebel'), findsOneWidget);
      expect(find.byKey(KochmodusIngredientCard.closeKey), findsOneWidget);
      await tap(tester, KochmodusIngredientCard.closeKey);
      expect(onCard('Eier'), findsOneWidget);

      // An answered row opens the sheet of its line (P4), not the card.
      await tap(tester, KochmodusIngredientRow.rowKey('a'));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(onCard('Hack'), findsNothing);
    });

    testWidgets('a line that does not count starts left out, the cook can '
        'switch it through the sheet of its row', (tester) async {
      await open(
        tester,
        _run([
          textLine('a', '1 Prise Salz', settlement: const LineIgnored()),
          textLine('b', 'Milch'),
        ]).copyWith(notWeighed: const {}),
      );
      expect(onCard('Milch'), findsOneWidget);
      expect(state(tester, 'a'), harness.l10n(tester).kochmodusRowIgnored);

      await tap(tester, KochmodusIngredientRow.rowKey('a'));
      // "Weglassen" is offered for it (user 2026-12-24), "Kaufen" too.
      await tester.tap(
        find.byKey(
          ValueKey<String>('kochmodus-row-${KochmodusRowAction.shop.name}'),
        ),
      );
      await harness.idle(tester);

      expect(lineOf(await stored(tester), 'a').settlement, isA<LineShopping>());
    });

    testWidgets('an assignment that takes nothing is still asked, the page '
        'is not ready', (tester) async {
      await open(
        tester,
        _run([
          textLine('a', '250 g Mehl', settlement: assigned({'pack': 0})),
        ]),
        items: [packItem('pack', 2).copyWith(name: 'Mehl')],
      );

      expect(find.byKey(KochmodusIngredientCard.amountKey), findsOneWidget);
      expect(find.byKey(KochmodusReadyCard.mainKey), findsNothing);
      expect(find.byKey(KochmodusCardAnswers.haveKey), findsOneWidget);
    });
  });

  group('a picked food that holds too little', () {
    Future<void> pickShort(WidgetTester tester) async {
      await open(
        tester,
        _run([textLine('a', '500 g Hack'), textLine('b', 'Milch')]),
        items: [_named('mince', 'Hack', 400)],
        locale: const Locale('de'),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('mince'));
      // P15: the window closes; the card offers the three choices.
      expect(find.byKey(pickWindowKey), findsNothing);
      expect(textRead('Zweite Packung'), findsOneWidget);
    }

    testWidgets('"Nur 400 g nehmen" takes what is there', (tester) async {
      await pickShort(tester);
      await tester.tap(textRead('Nur 400 g nehmen'));
      await harness.idle(tester);

      final run = await stored(tester);
      final line = lineOf(run, 'a');
      final takes = (line.settlement as LineAssigned).takes;
      expect(takes.single.itemId, 'mince');
      expect(takes.single.amount, 400);
      expect(line.amount, 400);
      expect(run.lineOf(cookRestLineId('a')), isNull);
      expect(find.byKey(KochmodusCardAnswers.buyRestKey), findsNothing);
    });

    testWidgets('"100 g kaufen" takes what is there and puts the rest on '
        'the shopping list', (tester) async {
      await pickShort(tester);
      await tester.tap(textRead('100 g kaufen'));
      await harness.idle(tester);

      final run = await stored(tester);
      final takes = (lineOf(run, 'a').settlement as LineAssigned).takes;
      expect(takes.single.amount, 400);
      final rest = run.lineOf(cookRestLineId('a'));
      expect(rest?.text, '100 g Hack');
      expect(rest?.settlement, isA<LineShopping>());
    });
  });

  group('too little in the Vorrat', () {
    CookRun short() => _run([
      textLine('a', '500 g Hack', settlement: assigned({'mince': 300})),
    ]);
    final mince = _named('mince', 'Hack', 300);

    testWidgets('offers the rest, a second pack and only what is there', (
      tester,
    ) async {
      await open(tester, short(), items: [mince]);

      expect(find.byKey(KochmodusCardAnswers.buyRestKey), findsOneWidget);
      expect(find.byKey(KochmodusCardAnswers.secondPackKey), findsOneWidget);
      expect(find.byKey(KochmodusCardAnswers.takeOnlyKey), findsOneWidget);
    });

    testWidgets('"200 g kaufen" puts the rest on the shopping list', (
      tester,
    ) async {
      await open(tester, short(), items: [mince]);

      await tap(tester, KochmodusCardAnswers.buyRestKey);

      final run = await stored(tester);
      expect(lineOf(run, 'a').amount, 300);
      final rest = lineOf(run, cookRestLineId('a'));
      expect(rest.settlement, isA<LineShopping>());
      expect(rest.text, '200 g Hack');
    });

    testWidgets('"Nur 300 g nehmen" takes what is there and the line is '
        'answered', (tester) async {
      await open(tester, short(), items: [mince]);

      await tap(tester, KochmodusCardAnswers.takeOnlyKey);

      final run = await stored(tester);
      expect(lineOf(run, 'a').amount, 300);
      expect(
        run.lines.where((line) => line.id == cookRestLineId('a')),
        isEmpty,
      );
      expect(find.byKey(KochmodusReadyCard.mainKey), findsOneWidget);
    });

    testWidgets('"Zweite Packung" fills the rest from another food', (
      tester,
    ) async {
      await open(
        tester,
        short(),
        items: [mince, _named('beef', 'Hack Bio', 400)],
      );

      await tap(tester, KochmodusCardAnswers.secondPackKey);
      // P15: the window opens again without the food the line holds.
      expect(find.byKey(pickWindowKey), findsOneWidget);
      expect(find.byKey(pickRowKey('mince')), findsNothing);
      await tester.tap(find.byKey(pickRowKey('beef')));
      await harness.idle(tester);

      final takes =
          (lineOf(await stored(tester), 'a').settlement as LineAssigned).takes;
      expect(takes.fold<int>(0, (sum, take) => sum + take.amount), 500);
      expect(takes.map((take) => take.itemId), containsAll(['mince', 'beef']));
    });
  });

  group('"Anderes nehmen" on a covered line', () {
    final mince = _named('mince', 'Hack', 1000);
    final beef = _named('beef', 'Hack Bio', 1000);

    Future<void> openCovered(WidgetTester tester) async {
      await open(
        tester,
        _run([textLine('a', '300 g Hack'), textLine('b', 'Milch')]),
        items: [mince, beef],
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('mince'));
      // Back on the card, the line is covered and offers another food.
      await tap(tester, KochmodusEnteredCard.changeKey);
    }

    Finder tapped(String id) => find.descendant(
      of: find.byKey(pickRowKey(id)),
      matching: find.byType(CircleAvatar),
    );

    testWidgets('opens the picker with nothing tapped', (tester) async {
      await openCovered(tester);
      final l10n = harness.l10n(tester);

      expect(
        find.descendant(
          of: find.byKey(KochmodusCardAnswers.haveKey),
          matching: find.text(l10n.kochmodusTakeOther),
        ),
        findsOneWidget,
      );
      await tap(tester, KochmodusCardAnswers.haveKey);

      expect(find.byKey(pickRowKey('mince')), findsOne);
      expect(tapped('mince'), findsNothing);
      expect(tapped('beef'), findsNothing);
      expect(find.text('Zweite Packung'), findsNothing);
    });

    testWidgets('the tapped food replaces the old one', (tester) async {
      await openCovered(tester);

      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('beef'));

      final takes =
          (lineOf(await stored(tester), 'a').settlement as LineAssigned).takes;
      expect(takes.map((take) => take.itemId), ['beef']);
      expect(takes.single.amount, 300);
    });
  });

  group('a guessed spoon above its stock', () {
    CookRun spoon(String text, int take) => _run([
      textLine('a', text, settlement: assigned({'z': take})),
    ]);

    testWidgets(
      'offers "Nur 8 g nehmen" first, no shopping, one tap takes it',
      (tester) async {
        await open(
          tester,
          spoon('1 EL Zimt', 15),
          items: [_named('z', 'Zimt', 8)],
        );
        final l10n = harness.l10n(tester);

        expect(find.byKey(KochmodusAssignStep.cardKey), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(KochmodusCardAnswers.takeOnlyKey),
            matching: find.text(l10n.kochmodusAmountTakeOnly(_held('8 g'))),
          ),
          findsOneWidget,
        );
        expect(find.byKey(KochmodusCardAnswers.shopKey), findsNothing);
        expect(find.byKey(KochmodusCardAnswers.buyRestKey), findsNothing);
        expect(find.byKey(KochmodusCardAnswers.haveKey), findsOneWidget);
        expect(find.byKey(KochmodusCardAnswers.ignoreKey), findsOneWidget);
        expect(find.byKey(KochmodusReadyCard.mainKey), findsNothing);

        await tap(tester, KochmodusCardAnswers.takeOnlyKey);

        final takes =
            (lineOf(await stored(tester), 'a').settlement as LineAssigned)
                .takes;
        expect(takes.map((take) => (take.itemId, take.amount)), [('z', 8)]);
        expect(find.byKey(KochmodusReadyCard.mainKey), findsOneWidget);
      },
    );

    testWidgets('with nothing left the card offers to buy the rest', (
      tester,
    ) async {
      // Another cooking holds the 4 g that are left.
      await harness.store(
        tester,
        buildCookRun(
          id: 'recipe-t2',
          recipeId: 't2',
          lines: [
            textLine('o', '4 g Zimt', settlement: assigned({'z': 4})),
          ],
        ),
      );
      await open(
        tester,
        spoon('1/2 TL Zimt', 3),
        items: [_named('z', 'Zimt', 4)],
      );

      expect(find.byKey(KochmodusCardAnswers.buyRestKey), findsOneWidget);
      expect(find.byKey(KochmodusCardAnswers.takeOnlyKey), findsNothing);
    });
  });

  group('a line that waits for a weight while cooking', () {
    testWidgets('says "Gewicht fehlt" in its row, with no check', (
      tester,
    ) async {
      await open(
        tester,
        _run([
          // No recipe weight of a carrot: nothing is taken until it is
          // weighed while cooking.
          textLine('a', '1 Möhre', settlement: assigned({'carrot': 0})),
          textLine('b', 'Milch'),
        ]),
        items: [_named('carrot', 'Möhre', 500)],
      );
      final l10n = harness.l10n(tester);

      expect(
        find.descendant(
          of: find.byKey(KochmodusIngredientRow.rowKey('a')),
          matching: find.text(l10n.kochmodusWeightMissing),
        ),
        findsOneWidget,
      );
      expect(badge('a', Icons.check_rounded), findsNothing);
    });

    testWidgets('is still reached through "Menge ändern" of its row', (
      tester,
    ) async {
      await open(
        tester,
        _run([
          textLine('a', '1 Möhre', settlement: assigned({'carrot': 0})),
          textLine('b', 'Milch'),
        ]),
        items: [_named('carrot', 'Möhre', 500)],
      );
      final l10n = harness.l10n(tester);

      await tap(tester, KochmodusIngredientRow.rowKey('a'));
      await tester.tap(
        find.byKey(
          ValueKey<String>('kochmodus-row-${KochmodusRowAction.amount.name}'),
        ),
      );
      await harness.idle(tester);

      expect(find.text(l10n.kochmodusWeighAskAmount), findsOneWidget);
    });
  });

  group('the finished card', () {
    CookRun settled({List<CookRunLine> extra = const []}) => _run(
      [
        textLine('a', '800 g Reis', settlement: assigned({'rice': 800})),
        ...extra,
      ],
      steps: const ['Kochen'],
    );

    testWidgets('with nothing to buy: Kochen and the guide choice', (
      tester,
    ) async {
      await open(tester, settled(), items: [_named('rice', 'Reis', 1000)]);
      final l10n = harness.l10n(tester);

      expect(find.text(l10n.kochmodusAssignSettledTitle), findsOneWidget);
      expect(find.byKey(KochmodusReadyCard.guideKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(KochmodusReadyCard.mainKey),
          matching: find.text(l10n.kochmodusAssignCook),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows the energy and the three macros of one portion', (
      tester,
    ) async {
      await open(tester, settled(), items: [_named('rice', 'Reis', 1000)]);
      final l10n = harness.l10n(tester);
      Finder onFinishedCard(Finder finder) => find.descendant(
        of: find.byKey(KochmodusAssignStep.cardKey),
        matching: finder,
      );

      // 800 g for 4 portions at 100 kcal, 1 g each per 100 g: kcal, then F,
      // KH, E (user 2026-12-23).
      final fat = l10n.caloriesFatShortLetter;
      final carbs = l10n.macroGramsCarbsShort;
      final protein = l10n.caloriesProteinShortLetter;
      final values = RegExp(
        r'^200\skcal\s+' +
            fat +
            r'\s2\sg\s+' +
            carbs +
            r'\s2\sg\s+' +
            protein +
            r'\s2\sg\s*$',
      );
      expect(
        onFinishedCard(
          find.byWidgetPredicate(
            (widget) =>
                widget is RichText &&
                values.hasMatch(widget.text.toPlainText()),
          ),
        ),
        findsOne,
      );
      expect(
        onFinishedCard(find.text(l10n.kochmodusReadyPerPortion(4))),
        findsOneWidget,
      );
    });

    testWidgets('with an estimated line the energy and the label say so', (
      tester,
    ) async {
      await open(
        tester,
        settled(
          extra: [
            textLine('b', '1 EL Honig', settlement: assigned({'honey': 15})),
          ],
        ),
        items: [_named('rice', 'Reis', 1000), _named('honey', 'Honig', 500)],
      );
      final l10n = harness.l10n(tester);

      expect(find.byKey(KochmodusReadyCard.mainKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(KochmodusAssignStep.cardKey),
          matching: find.textContaining('≈'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(KochmodusAssignStep.labelKey),
          // On two lines the dot goes and a line break takes its place (K136).
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Text &&
                (widget.data ?? '').replaceFirst('\n', ' · ') ==
                    l10n.kochmodusNutritionPortionEstimated,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(KochmodusAssignStep.labelKey),
          matching: find.text(l10n.kochmodusNutritionPer('portion')),
        ),
        findsNothing,
      );
    });

    testWidgets('without an estimated line the plain forms stay', (
      tester,
    ) async {
      await open(tester, settled(), items: [_named('rice', 'Reis', 1000)]);
      final l10n = harness.l10n(tester);

      expect(
        find.descendant(
          of: find.byKey(KochmodusAssignStep.cardKey),
          matching: find.textContaining('≈'),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(KochmodusAssignStep.labelKey),
          matching: find.text(l10n.kochmodusNutritionPer('portion')),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.kochmodusNutritionPortionEstimated), findsNothing);
    });

    testWidgets('with something to buy: "Erst einkaufen", no macros', (
      tester,
    ) async {
      await open(
        tester,
        settled(
          extra: [textLine('b', 'Milch', settlement: const LineShopping())],
        ),
        items: [_named('rice', 'Reis', 1000)],
      );
      final l10n = harness.l10n(tester);

      expect(find.text(l10n.kochmodusAssignAlmostTitle), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(KochmodusReadyCard.mainKey),
          matching: find.text(l10n.kochmodusAssignPause),
        ),
        findsOneWidget,
      );
      expect(find.byKey(KochmodusReadyCard.guideKey), findsNothing);
      expect(find.text(l10n.caloriesProteinLabel), findsNothing);
      expect(find.text(l10n.caloriesCarbsLabel), findsNothing);
      expect(find.text(l10n.caloriesFatLabel), findsNothing);
    });

    testWidgets('a take without complete nutrition shows no macros', (
      tester,
    ) async {
      await open(
        tester,
        settled(),
        items: [
          stockItem('rice', 1000, nutrition: null).copyWith(name: 'Reis'),
        ],
      );
      final l10n = harness.l10n(tester);

      expect(find.text(l10n.kochmodusAssignSettledTitle), findsOneWidget);
      expect(find.text(l10n.caloriesProteinLabel), findsNothing);
    });
  });

  group('the food label under "Alles bereit"', () {
    CookRun settled({List<CookRunLine> extra = const []}) => _run(
      [
        textLine('a', '800 g Reis', settlement: assigned({'rice': 800})),
        ...extra,
      ],
      steps: const ['Kochen'],
    );

    Finder inLabel(Finder finder) => find.descendant(
      of: find.byKey(KochmodusAssignStep.labelKey),
      matching: finder,
    );

    testWidgets('stands under the card of one portion, with no per-100 '
        'column', (tester) async {
      await open(tester, settled(), items: [_named('rice', 'Reis', 1000)]);
      final l10n = harness.l10n(tester);

      expect(find.byKey(KochmodusAssignStep.labelKey), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(KochmodusAssignStep.labelKey)).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(KochmodusAssignStep.cardKey)).dy,
        ),
      );
      final table = tester.widget<EatLabelTable>(
        inLabel(find.byType(EatLabelTable)),
      );
      expect(table.eatenHeader, l10n.kochmodusNutritionPer('portion'));
      expect(table.per100Header, isNull);
      expect(
        inLabel(find.text(l10n.kochmodusNutritionPer('portion'))),
        findsOne,
      );
      // 800 g at 100 kcal and 1 g each per 100 g, over 4 portions.
      expect(table.rows.first.eaten, contains('200'));
      expect(inLabel(find.text(l10n.caloriesProteinLabel)), findsOneWidget);
      expect(inLabel(find.text(l10n.caloriesCarbsLabel)), findsOneWidget);
      expect(inLabel(find.text(l10n.caloriesFatLabel)), findsOneWidget);
    });

    testWidgets('is not there with something to buy', (tester) async {
      await open(
        tester,
        settled(
          extra: [textLine('b', 'Milch', settlement: const LineShopping())],
        ),
        items: [_named('rice', 'Reis', 1000)],
      );

      expect(find.byKey(KochmodusAssignStep.labelKey), findsNothing);
    });

    testWidgets('is not there while a line is open', (tester) async {
      await open(
        tester,
        settled(extra: [textLine('b', 'Milch')]),
        items: [_named('rice', 'Reis', 1000)],
      );

      expect(find.byKey(KochmodusAssignStep.labelKey), findsNothing);
    });

    testWidgets('right after "Hab ich" it comes after the confirmation', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', '300 g Reis')], steps: const ['Kochen']),
        items: [_named('rice', 'Reis', 1000)],
      );
      expect(find.byKey(KochmodusAssignStep.labelKey), findsNothing);

      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('rice'));

      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      expect(find.byKey(KochmodusAssignStep.labelKey), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(KochmodusAssignStep.labelKey)).dy,
        greaterThan(
          tester.getBottomLeft(find.byKey(KochmodusEnteredCard.cardKey)).dy,
        ),
      );
    });
  });

  group('"+" in the top bar', () {
    testWidgets('adds the typed text as an open line', (tester) async {
      await open(
        tester,
        _run([textLine('e', 'Zimt', settlement: const LineIgnored())]),
      );
      final l10n = harness.l10n(tester);
      expect(find.text(l10n.kochmodusAssignSettledTitle), findsOneWidget);

      await tap(tester, KochmodusAssignPage.addLineKey);
      await tester.enterText(
        find.byKey(KochmodusTypeSheet.fieldKey),
        '  Reis  ',
      );
      await tester.pump();
      await tap(tester, KochmodusTypeSheet.addKey);

      final run = await stored(tester);
      expect(run.lines, hasLength(2));
      expect(run.lines.last.text, 'Reis');
      expect(run.lines.last.origin, CookLineOrigin.added);
      expect(run.lines.last.settlement, isA<LineOpen>());
      expect(onCard('Reis'), findsOneWidget);
    });
  });

  group('the line that says what was entered', () {
    // A food that is not in the Vorrat yet: a full pack of 1 kg.
    Future<void> findFood(WidgetTester tester, {bool german = true}) async {
      await open(
        tester,
        _run([textLine('a', '500 g Hack'), textLine('b', 'Milch')]),
        seams: const PickSeams(brandHits: [BrandHit('found', 'Hack frisch')]),
        locale: german ? const Locale('de') : const Locale('en'),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickBrandHit(tester, harness, 'Hack', 'found');
    }

    testWidgets('after a full pack it names the food, the pack and what '
        'stays', (tester) async {
      await findFood(tester);
      // 500 g of a 1 kg pack: the cook is asked how much he takes first.
      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe),
      );
      final l10n = harness.l10n(tester);

      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(KochmodusEnteredCard.cardKey),
          matching: find.text('Hack frisch'),
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          l10n.kochmodusEnteredPack(
            _held('1.000 g'),
            _held('500 g'),
            _held('500 g'),
          ),
        ),
        findsOneWidget,
      );
      expect(onCard('Milch'), findsOneWidget);
    });

    testWidgets('after an estimated food it says the values are estimated', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', '500 g Hack'), textLine('b', 'Milch')]),
        locale: const Locale('de'),
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await pickByEstimate(tester, harness);
      final l10n = harness.l10n(tester);

      expect(
        find.text(l10n.kochmodusEnteredEstimated(_held('500 g'))),
        findsOneWidget,
      );
    });

    testWidgets('after a Vorrat pick it says so, and the next answer takes '
        'the line away', (tester) async {
      await open(
        tester,
        _run([textLine('a', '300 g Hack'), textLine('b', 'Milch')]),
        items: [_named('home', 'Fleisch', 800)],
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('home'));
      final l10n = harness.l10n(tester);

      expect(
        find.text(
          l10n.kochmodusEnteredFromStockTake(_held('300 g'), _held('800 g')),
        ),
        findsOneWidget,
      );
      // The Vorrat food stays in the Vorrat; the line takes from it.
      final take =
          (lineOf(await stored(tester), 'a').settlement as LineAssigned)
              .takes
              .single;
      expect(take.itemId, 'home');
      expect(
        harness.cook.inventory.items.map((item) => item.id),
        contains('home'),
      );

      await tap(tester, KochmodusCardAnswers.ignoreKey);

      expect(find.byKey(KochmodusEnteredCard.cardKey), findsNothing);
    });

    testWidgets('"Ändern" of a Vorrat food puts the line back on the card', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', '300 g Hack'), textLine('b', 'Milch')]),
        items: [_named('home', 'Fleisch', 800)],
      );
      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('home'));
      expect(onCard('Milch'), findsOneWidget);

      await tap(tester, KochmodusEnteredCard.changeKey);

      expect(onCard('Hack'), findsOneWidget);
      expect(find.byType(InventoryStockAmountPage), findsNothing);
    });

    testWidgets('"Ändern" of a new food opens the amount page', (tester) async {
      await findFood(tester);
      await tap(
        tester,
        KochmodusTakeSheet.answerKey(KochmodusTakeAnswer.recipe),
      );

      await tap(tester, KochmodusEnteredCard.changeKey);

      expect(find.byType(InventoryStockAmountPage), findsOneWidget);
    });

    testWidgets('a food picked in the Vorrat picker is reported with what '
        'the line takes of it', (tester) async {
      await open(
        tester,
        _run([textLine('a', '300 g Hack'), textLine('b', 'Milch')]),
        items: [_named('mince', 'Hack', 800)],
      );
      final l10n = harness.l10n(tester);

      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('mince'));

      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      expect(
        find.text(
          l10n.kochmodusEnteredFromStockTake(_held('300 g'), _held('800 g')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the answers keep their place when the line comes', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('a', '300 g Hack'), textLine('b', '300 g Mehl')]),
        items: [_named('mince', 'Hack', 800)],
      );
      final before = tester.getTopLeft(
        find.byKey(KochmodusCardAnswers.haveKey),
      );

      await tap(tester, KochmodusCardAnswers.haveKey);
      await tap(tester, pickRowKey('mince'));

      expect(find.byKey(KochmodusEnteredCard.cardKey), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(KochmodusCardAnswers.haveKey)),
        before,
      );
    });
  });

  group('the room for the hints', () {
    // Open lines have no hint; the answers stay where they are.
    double haveY(WidgetTester tester) =>
        tester.getTopLeft(find.byKey(KochmodusCardAnswers.haveKey)).dy;

    testWidgets('the answers keep their y position for 0 and 1 hints', (
      tester,
    ) async {
      await open(
        tester,
        _run([textLine('one', '200 g Reis'), textLine('none', '300 g Mehl')]),
      );
      await tap(tester, KochmodusIngredientRow.rowKey('one'));
      expect(onCard('Reis'), findsOneWidget);
      final noHint = haveY(tester);

      await tap(tester, KochmodusIngredientRow.rowKey('none'));
      expect(onCard('Mehl'), findsOneWidget);

      expect(haveY(tester), noHint);
    });
  });

  group('small screens', () {
    for (final scale in [1.3, 2.0, 3.0]) {
      testWidgets('do not overflow at 320 px and text scale $scale', (
        tester,
      ) async {
        await harness.store(
          tester,
          _run([textLine('a', '500 g Hack'), textLine('b', 'Milch')]),
        );

        await harness.pumpAssign(
          tester,
          't1',
          width: 320,
          textScale: scale,
          locale: const Locale('de'),
        );

        expect(tester.takeException(), isNull);
        expect(find.byKey(KochmodusAssignStep.cardKey), findsOneWidget);
      });
    }
  });
}
