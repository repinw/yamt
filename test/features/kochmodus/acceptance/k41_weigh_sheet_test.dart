import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';

import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'line_menu_harness.dart';
import 'recipe_step_acceptance_harness.dart';

// K41: the sheet "Wiegen" says the estimate in the tile's unit, takes the
// weight with "92 g übernehmen", and offers "Weglassen" ("Doch dazugeben" for
// a left-out line). The lines: "1 Zwiebel" (≈ 80 g), "40 ml Sojasoße" kept in
// ml (≈ 40 ml), "400 g Hack" (weight known), "Petersilie" (no weight).
const _lines = [
  '1 Zwiebel',
  '2 EL Sojasoße',
  '400 g Hack',
  'Petersilie',
  '40 ml Sojasoße',
];
const _foods = ['Zwiebel', 'Sojasoße', 'Hack', 'Petersilie', 'Sojasoße'];

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  Future<void> open(WidgetTester tester, {bool mise = false}) => openLines(
    tester,
    harness,
    lines: _lines,
    foods: _foods,
    settlements: [
      assigned({'onion': 1000}),
      assigned({'soy': 30}),
      assigned({'hack': 400}),
      assigned({'parsley': 1}),
      assigned({'soy': 40}),
    ],
    stock: [
      stockItem(
        'onion',
        6000,
        unit: InventoryAmountUnit.piece,
        scale: 1000,
        servingQuantity: 80,
        servingQuantityUnit: 'g',
      ).copyWith(name: 'Zwiebel'),
      stockItem(
        'soy',
        500,
        unit: InventoryAmountUnit.milliliter,
      ).copyWith(name: 'Sojasoße'),
      stockItem('hack', 2000).copyWith(name: 'Hack'),
      packItem('parsley', 3).copyWith(name: 'Petersilie'),
    ],
    mise: mise,
  );

  final sheet = find.byType(BottomSheet);
  Finder inSheet(Finder finder) => find.descendant(of: sheet, matching: finder);

  Future<void> openSheet(
    WidgetTester tester,
    int line, {
    bool mise = false,
  }) async {
    if (mise) {
      // On "Bereitlegen" a tile opens its menu; "Menge ändern" opens "Wiegen".
      await openWeighOnMise(tester, harness, 'line-$line');
    } else {
      await tester.tap(find.byKey(tileKey('line-$line')));
      await harness.idle(tester);
    }
    expect(sheet, findsOneWidget, reason: 'the sheet "Wiegen" opens');
  }

  Future<void> type(WidgetTester tester, List<int> digits) async {
    for (final digit in digits) {
      await tester.tap(inSheet(find.text('$digit')));
      await tester.pump();
    }
  }

  group('K41: the sheet "Wiegen"', () {
    testWidgets('K41: opens with the line and the estimate, no key with the '
        'estimate, and "Weglassen"', (tester) async {
      await open(tester);

      await openSheet(tester, 0);

      expect(inSheet(textExactly('Wiegen')), findsOneWidget);
      expect(inSheet(find.textContaining('1 Zwiebel')), findsWidgets);
      expect(
        inSheet(
          textExactly('Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 80 g.'),
        ),
        findsOneWidget,
      );
      expect(inSheet(find.textContaining('Etwa')), findsNothing);
      for (var digit = 0; digit <= 9; digit++) {
        expect(inSheet(find.text('$digit')), findsOneWidget, reason: '$digit');
      }
      expect(inSheet(find.byIcon(Icons.backspace_rounded)), findsOneWidget);
      // No key that takes the estimate: "80 g" stands on no key.
      expect(inSheet(textExactly('80 g')), findsNothing);
      // K81: the three stand behind "Optionen", the menu from here has no
      // "Menge ändern".
      expectOptionsBehindButton();
      await openWeighOptions(tester, harness);
      expect(offers('Menge ändern'), isFalse);
      expect(offers('Nicht wiegen'), isTrue);
      expect(offers('Weglassen'), isTrue);
      expect(offers('Doch dazugeben'), isFalse);
    });

    for (final (line, text) in [
      (1, 'Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 30 ml.'),
      (2, 'Hast du mehr oder weniger genommen?'),
      (4, 'Hast du mehr oder weniger genommen?'),
      (3, 'Wie viel hast du genommen?'),
    ]) {
      testWidgets('K41: the second line of "${_lines[line]}" reads "$text"', (
        tester,
      ) async {
        await open(tester);

        await openSheet(tester, line);

        expect(inSheet(textExactly(text)), findsOneWidget);
        expect(inSheet(find.textContaining('Etwa')), findsNothing);
        if (line == 1) {
          // Any space, the estimate does not break (K62).
          expect(
            inSheet(find.textContaining(RegExp(r'≈\s30\sg'))),
            findsNothing,
          );
        }
        if (line == 4) {
          expect(inSheet(find.textContaining('≈')), findsNothing);
          expect(
            joined(tester, find.byKey(tileKey('line-4'))),
            isNot(contains('≈')),
          );
        }
      });
    }

    testWidgets('K41: the main button follows what I type', (tester) async {
      await open(tester);
      await openSheet(tester, 0);

      final empty = inSheet(
        find.ancestor(
          of: find.text('Übernehmen'),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      );
      expect(empty, findsOneWidget);
      expect(tester.widget<ButtonStyleButton>(empty).onPressed, isNull);

      await type(tester, [9, 2]);
      expect(inSheet(find.text('92 g übernehmen')), findsOneWidget);

      await tester.tap(inSheet(find.byIcon(Icons.backspace_rounded)));
      await tester.pump();
      expect(inSheet(find.text('9 g übernehmen')), findsOneWidget);
    });

    testWidgets('K41: "92 g übernehmen" sets the weight of the line', (
      tester,
    ) async {
      await open(tester);
      await openSheet(tester, 0);
      await type(tester, [9, 2]);

      await tester.tap(inSheet(find.text('92 g übernehmen')));
      await harness.idle(tester);

      expect(sheet, findsNothing);
      expect((await stored(tester, harness)).lineOf('line-0')!.weighed, 92);
      expect(joined(tester, find.byKey(tileKey('line-0'))), contains('92'));
    });

    testWidgets('K41: "Weglassen" closes the sheet and the tile shows '
        '"weggelassen"; the recipe stays as it was', (tester) async {
      await open(tester);
      await openSheet(tester, 0);

      await tapLineEntry(tester, harness, 'Weglassen');

      expect(sheet, findsNothing);
      expect(
        joined(tester, find.byKey(tileKey('line-0'))),
        contains('weggelassen'),
      );
      expect(
        (await stored(tester, harness)).lineOf('line-0')!.settlement,
        isA<LineIgnored>(),
      );
      expect(harness.cook.templates.templates.single.recipeIngredients, _lines);
    });

    testWidgets('K41: a left-out line offers "Doch dazugeben" in the place of '
        '"Weglassen", which brings the line back as it was', (tester) async {
      await open(tester);
      await openSheet(tester, 0);
      await tapLineEntry(tester, harness, 'Weglassen');

      await openSheet(tester, 0);
      await openWeighOptions(tester, harness);
      expect(offers('Doch dazugeben'), isTrue);
      expect(offers('Weglassen'), isFalse);
      await tapLineEntry(tester, harness, 'Doch dazugeben');

      final line = (await stored(tester, harness)).lineOf('line-0')!;
      expect(line.settlement, isA<LineAssigned>());
      expect((line.settlement as LineAssigned).takes.single.itemId, 'onion');
      expect((line.settlement as LineAssigned).takes.single.amount, 1000);
      expect(
        joined(tester, find.byKey(tileKey('line-0'))),
        isNot(contains('weggelassen')),
      );
    });

    testWidgets('K41: closing the sheet changes nothing', (tester) async {
      await open(tester);
      final before = (await stored(tester, harness)).lineOf('line-0')!;
      await openSheet(tester, 0);
      await type(tester, [9, 2]);

      await tester.tapAt(const Offset(5, 5));
      await harness.idle(tester);

      expect(sheet, findsNothing);
      expect((await stored(tester, harness)).lineOf('line-0'), before);
    });

    testWidgets('K41: the same sheet opens from a tile on "Mise en place"', (
      tester,
    ) async {
      await open(tester, mise: true);
      expect(onMise, findsOneWidget);

      await openSheet(tester, 0, mise: true);

      expect(
        inSheet(
          textExactly('Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 80 g.'),
        ),
        findsOneWidget,
      );
      expectOptionsBehindButton();
    });

    testWidgets('K41: the same sheet opens from "Wiegen" in the view '
        '"Zutaten"', (tester) async {
      await open(tester);
      await tapText(tester, harness, 'Zutaten');

      final row = find.byKey(const ValueKey<String>('line-0'));
      await tester.tap(find.descendant(of: row, matching: find.text('Wiegen')));
      await harness.idle(tester);

      expect(sheet, findsOneWidget);
      expect(
        inSheet(
          textExactly('Wiegen ist freiwillig. Sonst rechnen wir mit ≈ 80 g.'),
        ),
        findsOneWidget,
      );
    });
  });
}
