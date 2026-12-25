import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_type_sheet.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../kochmodus_fixtures.dart';
import '../pick_window_keys.dart';
import '../presentation/kochmodus_cooking_harness.dart';
import 'kochen_harness.dart';
import 'kochen_lines_harness.dart';
import 'p13_pick_harness.dart' show PickSeams, pickOwn, pickSearchOverrides;
import 'recipe_step_acceptance_harness.dart';

// K51: a said or typed weight finds the line of exactly that name, also one
// that does not count. Each row runs by "Sprechen" and by "Schreiben". Rows
// that say "as today" are guards and may be green before the build.
enum _How { say, type }

void main() {
  late KochmodusCookingHarness harness;

  setUp(() async {
    // The window "Welches nimmst du?" needs the fakes of the search. The
    // estimate of "Nicht wiegen" fails here (P43), so such a line stays as
    // stored before the estimate: left out and marked.
    harness = await KochmodusCookingHarness.open()
      ..extraOverrides = pickSearchOverrides(
        const PickSeams(estimateFails: true),
      );
  });

  final stock = [
    stockItem('salt', 500).copyWith(name: 'Salz'),
    stockItem('meersalz', 500).copyWith(name: 'Meersalz'),
    stockItem('flour', 1000).copyWith(name: 'Mehl'),
    stockItem('kuemmel', 500).copyWith(name: 'Kümmel'),
    stockItem('onion', 6000).copyWith(name: 'Zwiebel rot'),
  ];

  Future<void> open(
    WidgetTester tester, {
    required List<String> lines,
    required List<String> foods,
    required List<LineSettlement> settlements,
    List<InventoryItem>? items,
    List<CookMealDraft> meals = const [],
  }) => openLines(
    tester,
    harness,
    lines: lines,
    foods: foods,
    settlements: settlements,
    stock: items ?? stock,
    meals: meals,
  );

  // The cook says or types [text] at the open cooking page.
  Future<void> tell(WidgetTester tester, _How how, String text) async {
    if (how == _How.say) {
      await tapText(tester, harness, 'Sprechen');
      harness.voice.say(text);
      await harness.idle(tester);
    } else {
      await tapText(tester, harness, 'Schreiben');
      await tester.enterText(find.byKey(KochmodusTypeSheet.fieldKey), text);
      // The button is on from the frame after the typing (K75).
      await tester.pump();
      await tester.tap(find.byKey(KochmodusTypeSheet.addKey));
      await harness.idle(tester);
    }
  }

  final question = find.byKey(pickWindowKey);

  Future<void> pick(WidgetTester tester, String itemId) async {
    await tester.tap(pickOwn(itemId));
    await harness.idle(tester);
  }

  Future<CookRunLine> line(WidgetTester tester, String id) async =>
      (await stored(tester, harness)).lineOf(id)!;

  Future<int> lineCount(WidgetTester tester) async =>
      (await stored(tester, harness)).lines.length;

  int? takenOf(CookRunLine line, String itemId) {
    final settlement = line.settlement;
    if (settlement is! LineAssigned) return null;
    for (final take in settlement.takes) {
      if (take.itemId == itemId) return take.amount;
    }
    return null;
  }

  for (final how in _How.values) {
    final by = how == _How.say ? 'say' : 'type';

    group('K51 ($by)', () {
      testWidgets('K51: "1 Prise Salz" that does not count, "5 g Salz": asks '
          '"Welches nimmst du?", a pick makes the line count with 5 g of it, '
          'no new line', (tester) async {
        await open(
          tester,
          lines: const ['1 Prise Salz'],
          foods: const ['Salz'],
          settlements: const [LineIgnored()],
        );

        await tell(tester, how, '5 g Salz');
        expect(question, findsOneWidget);
        await pick(tester, 'meersalz');

        final salt = await line(tester, 'line-0');
        expect(takenOf(salt, 'meersalz'), 5);
        expect(await lineCount(tester), 1, reason: 'no new line');
      });

      testWidgets('K51: the question closed without a pick changes nothing '
          'and "In den Vorrat legen" does not wait for it', (tester) async {
        await open(
          tester,
          lines: const ['1 Prise Salz', '200 g Mehl'],
          foods: const ['Salz', 'Mehl'],
          settlements: [
            const LineIgnored(),
            assigned({'flour': 200}),
          ],
          meals: const [
            CookMealDraft(
              potId: 'pan',
              name: 'Eintopf',
              count: 2,
              inPieces: false,
              grossWeight: 1077 + 400,
            ),
          ],
        );

        await tell(tester, how, '5 g Salz');
        expect(question, findsOneWidget);
        await tester.tapAt(const Offset(5, 5));
        await harness.idle(tester);

        expect((await line(tester, 'line-0')).settlement, isA<LineIgnored>());
        expect(await lineCount(tester), 2, reason: 'no new line');
        expect(
          joined(tester, find.byKey(tileKey('line-0'))),
          contains('nicht gewogen'),
        );
        await tapPlace(tester, harness, 'Portionen');
        final toStock = find.ancestor(
          of: find.text('In den Vorrat legen'),
          matching: find.bySubtype<ButtonStyleButton>(),
        );
        expect(toStock, findsOneWidget);
        expect(tester.widget<ButtonStyleButton>(toStock).onPressed, isNotNull);
      });

      testWidgets('K51: "Nicht wiegen" on my own pick, the page open ever '
          'since: no question, the line counts with 5 g of my pick', (
        tester,
      ) async {
        await open(
          tester,
          lines: const ['1 Prise Salz'],
          foods: const ['Salz'],
          settlements: [
            assigned({'meersalz': 1}),
          ],
        );
        await tester.tap(find.byKey(tileKey('line-0')));
        await harness.idle(tester);
        await tester.tap(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text('Nicht wiegen'),
          ),
        );
        await harness.idle(tester);

        await tell(tester, how, '5 g Salz');

        expect(question, findsNothing);
        final salt = await line(tester, 'line-0');
        expect(takenOf(salt, 'meersalz'), 5);
        expect(await lineCount(tester), 1);
      });

      testWidgets('K51: "1 Prise Salz" and "1 TL Meersalz", "5 g Salz": the '
          'line "1 Prise Salz" is meant', (tester) async {
        await open(
          tester,
          lines: const ['1 Prise Salz', '1 TL Meersalz'],
          foods: const ['Salz', 'Meersalz'],
          settlements: const [LineIgnored(), LineIgnored()],
        );

        await tell(tester, how, '5 g Salz');
        expect(question, findsOneWidget);
        await pick(tester, 'salt');

        expect(takenOf(await line(tester, 'line-0'), 'salt'), 5);
        expect(
          (await line(tester, 'line-1')).settlement,
          isA<LineIgnored>(),
          reason: 'Meersalz is not "Salz"',
        );
        expect(await lineCount(tester), 2);
      });

      testWidgets('K51: "1 TL Kümmel" left out, "3 g Kümmel": asks, a pick '
          'brings the line back with 3 g', (tester) async {
        await open(
          tester,
          lines: const ['1 TL Kümmel'],
          foods: const ['Kümmel'],
          settlements: const [LineIgnored()],
        );

        await tell(tester, how, '3 g Kümmel');
        expect(question, findsOneWidget);
        await pick(tester, 'kuemmel');

        expect(takenOf(await line(tester, 'line-0'), 'kuemmel'), 3);
        expect(await lineCount(tester), 1);
      });

      testWidgets('K51: "1 TL Kümmel" left out, the question closed without '
          'a pick: it stays "weggelassen"', (tester) async {
        await open(
          tester,
          lines: const ['1 TL Kümmel'],
          foods: const ['Kümmel'],
          settlements: const [LineIgnored()],
        );

        await tell(tester, how, '3 g Kümmel');
        await tester.tapAt(const Offset(5, 5));
        await harness.idle(tester);

        expect((await line(tester, 'line-0')).settlement, isA<LineIgnored>());
        expect(await lineCount(tester), 1);
      });

      testWidgets('K51: "1 TL Kümmel" left out by me on the open page: the '
          'item is known, no question, the line comes back with 3 g', (
        tester,
      ) async {
        await open(
          tester,
          lines: const ['1 TL Kümmel'],
          foods: const ['Kümmel'],
          settlements: [
            assigned({'kuemmel': 5}),
          ],
        );
        await tester.tap(find.byKey(tileKey('line-0')));
        await harness.idle(tester);
        await tester.tap(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text('Weglassen'),
          ),
        );
        await harness.idle(tester);

        await tell(tester, how, '3 g Kümmel');

        expect(question, findsNothing);
        expect(takenOf(await line(tester, 'line-0'), 'kuemmel'), 3);
        expect(await lineCount(tester), 1);
      });

      // Guards: as today.
      testWidgets('K51 (guard): "Salz" twice: no question, no change of the '
          'recipe', (tester) async {
        await open(
          tester,
          lines: const ['1 Prise Salz', '1 TL Salz'],
          foods: const ['Salz', 'Salz'],
          settlements: const [LineIgnored(), LineIgnored()],
        );

        await tell(tester, how, '5 g Salz');

        expect(question, findsNothing, reason: 'more than one line: as today');
        expect(harness.cook.templates.templates.single.recipeIngredients, [
          '1 Prise Salz',
          '1 TL Salz',
        ]);
      });

      testWidgets('K51 (guard): "Salz, Pfeffer" only is not the name "Salz"', (
        tester,
      ) async {
        await open(
          tester,
          lines: const ['Salz, Pfeffer'],
          foods: const ['Salz'],
          settlements: const [LineIgnored()],
        );

        await tell(tester, how, '5 g Salz');

        expect(question, findsNothing);
      });

      testWidgets('K51 (guard): "1 Prise Salz", "1 TL Salz" said is a measure, '
          'not a weight', (tester) async {
        await open(
          tester,
          lines: const ['1 Prise Salz'],
          foods: const ['Salz'],
          settlements: const [LineIgnored()],
        );

        await tell(tester, how, '1 TL Salz');

        expect(question, findsNothing);
      });

      testWidgets('K51 (guard): no line with "Zimt", "5 g Zimt" makes a new '
          'line', (tester) async {
        await open(
          tester,
          lines: const ['1 Prise Salz'],
          foods: const ['Salz'],
          settlements: const [LineIgnored()],
        );

        await tell(tester, how, '5 g Zimt');

        expect(question, findsNothing);
        final lines = (await stored(tester, harness)).lines;
        expect(lines, hasLength(2));
        expect(lines.last.text, contains('Zimt'));
      });

      testWidgets('K51: a second "5 g Zimt" adds to the open line of that '
          'name, 10 g, and asks nothing', (tester) async {
        await open(
          tester,
          lines: const ['1 Prise Salz'],
          foods: const ['Salz'],
          settlements: const [LineIgnored()],
        );

        await tell(tester, how, '5 g Zimt');
        await tell(tester, how, '5 g Zimt');

        expect(question, findsNothing);
        final lines = (await stored(tester, harness)).lines;
        final zimt = [
          for (final each in lines)
            if (each.text.contains('Zimt')) each,
        ];
        expect(zimt, hasLength(1), reason: 'no second line');
        expect(
          zimt.single.amount == 10 || zimt.single.weighed == 10,
          isTrue,
          reason: 'the weights add up: ${zimt.single.text}',
        );
      });

      testWidgets('K51 (guard): "1 Zwiebel" weighed 90 g, "Zwiebel 20 g": the '
          'weights add up, 110 g', (tester) async {
        await open(
          tester,
          lines: const ['1 Zwiebel'],
          foods: const ['Zwiebel'],
          settlements: [
            assigned({'onion': 90}),
          ],
        );
        await tester.tap(find.byKey(tileKey('line-0')));
        await harness.idle(tester);
        final sheet = find.byType(BottomSheet);
        for (final digit in ['9', '0']) {
          await tester.tap(
            find.descendant(of: sheet, matching: find.text(digit)),
          );
          await tester.pump();
        }
        await tester.tap(
          find.descendant(of: sheet, matching: find.text('90 g übernehmen')),
        );
        await harness.idle(tester);

        await tell(tester, how, 'Zwiebel 20 g');

        expect((await line(tester, 'line-0')).weighed, 110);
        expect(await lineCount(tester), 1);
      });
    });
  }
}
