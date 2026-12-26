import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_estimate_take.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/kochmodus/application/cooking_edit.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_view_builder.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_estimate_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';

// P43 (user 2026-12-26: "the line then takes what it needs now"): a
// "nicht gewogen" line with its estimated food takes what its need says now,
// whatever the cook changed: a count of handfuls, an amount of 0, the portions
// of a line whose need no unit of the food can say.

const _parser = TemplateIngredientParser();

/// The estimated food of this cooking, as a food in grams of [stock] g.
InventoryItem _grams(int stock) => stockItem(
  'est',
  stock,
).copyWith(name: 'Reis', aiEstimated: true, neverStocked: true);

/// The estimated food in pieces: one piece is one handful, the amount a
/// thousand per piece.
InventoryItem _handful() => stockItem(
  'est',
  1000,
  unit: InventoryAmountUnit.piece,
  scale: 1000,
).copyWith(name: 'Nüsse', aiEstimated: true, neverStocked: true);

/// A cooking of [portions] (written for [base]) with the one line [text],
/// "nicht gewogen" and taking [take] of the estimated food `est`.
CookRun _run(
  String text, {
  required int take,
  int portions = 2,
  int base = 2,
  CookLineOrigin origin = CookLineOrigin.recipe,
}) => buildCookRun(
  portions: portions,
  basePortions: base,
  lines: [
    textLine(
      'a',
      text,
      origin: origin,
      settlement: assigned({'est': take}),
      addedItemIds: const ['est'],
    ),
  ],
).withEstimateNotWeighed('a');

/// What the line takes of [food] for what its text and amount say now.
int _takes(CookRun run, InventoryItem food) {
  final line = run.lineOf('a')!;
  final need = cookLineNeed(
    run,
    line,
    parseKochmodusLine(_parser, run, line),
    firstItem: food,
  );
  return cookTakesFor(
    run: run,
    line: line,
    need: need,
    items: [food],
    otherReservations: const {},
  ).fold(0, (sum, take) => sum + take.amount);
}

/// "Für dieses Kochen ändern" to [portions], with the refill of the
/// controller reduced to `cookTakesFor` for [food].
CookRun _portions(CookRun run, int portions, InventoryItem food) =>
    CookingPortionsChange(portions).apply(run, (
      items: [food],
      otherReservations: const <String, int>{},
      parser: _parser,
      refill: (run, lineId, itemIds) => run.withTakes(lineId, [
        ItemTake(itemId: food.id, amount: _takes(run, food)),
      ]),
    ));

/// "Menge ändern" to [amount] on the line `a`, refilled like the controller.
CookRun _amount(CookRun run, int amount, InventoryItem food) =>
    CookingAmountChange('a', amount).apply(run, (
      items: [food],
      otherReservations: const <String, int>{},
      parser: _parser,
      refill: (run, lineId, itemIds) => run.withTakes(lineId, [
        ItemTake(itemId: food.id, amount: _takes(run, food)),
      ]),
    ));

int _take(CookRun run) =>
    (run.lineOf('a')!.settlement as LineAssigned).takes.single.amount;

void main() {
  group('P43: the need of an amount the cook changed', () {
    test('a count of handfuls on a food in pieces: 1 → 3 takes 3 pieces', () {
      final run = _run(
        '1 Handvoll Nüsse',
        take: 1000,
        origin: CookLineOrigin.added,
      ).withAmount('a', 3);

      expect(_takes(run, _handful()), 3000);
    });

    test('the same before it was changed: 1 handful takes 1 piece', () {
      final run = _run(
        '1 Handvoll Nüsse',
        take: 1000,
        origin: CookLineOrigin.added,
      );

      expect(_takes(run, _handful()), 1000);
    });

    test('an amount of 0 takes nothing, not the old take', () {
      final run = _run(
        '1 TL Zucker',
        take: 5,
        origin: CookLineOrigin.added,
      ).withAmount('a', 0);

      expect(_takes(run, _grams(5)), 0);
    });
  });

  group('P43: from 0 back to an amount', () {
    test('0 takes nothing, back to 2 TL gives the estimate of 2 TL again', () {
      final food = _grams(30);
      final plain = _run('2 TL Zucker', take: 10, origin: CookLineOrigin.added);
      final start = _run('1 TL Zucker', take: 5, origin: CookLineOrigin.added);

      final none = _amount(start, 0, food);
      final again = _amount(none, 2, food);

      expect(_take(none), 0);
      expect(_take(again), _takes(plain, food));
      expect(_take(again), greaterThan(0));
      expect(again.isNotWeighed('a'), isTrue);
    });
  });

  group('P43: the portions of an estimate whose need no unit can say', () {
    test('"2 Tassen Reis": 2 → 4 portions takes twice, 4 → 2 half of it', () {
      final food = _grams(300);
      final two = _run('2 Tassen Reis', take: 300);

      final four = _portions(two, 4, food);
      final back = _portions(four, 2, food);

      expect(_take(four), 600);
      expect(_take(back), 300);
      expect(four.isNotWeighed('a'), isTrue);
    });
  });

  group('P43: controls that stay', () {
    test('a real food with a gram need: twice the portions, twice the '
        'take, and back', () {
      final food = _grams(100);
      final two = _run('100 g Mehl', take: 100);

      final four = _portions(two, 4, food);
      final back = _portions(four, 2, food);

      expect(_take(four), 200);
      expect(_take(back), 100);
    });

    test('"≈ 3 g Salz" from the rough weight: 2 → 4 → 2 portions give 6 g '
        'and 3 g', () {
      final food = _grams(3);
      final two = buildCookRun(
        portions: 2,
        basePortions: 2,
        lines: [
          textLine(
            'a',
            'Salz',
            settlement: assigned({'est': 3}),
            addedItemIds: const ['est'],
            roughWeight: const CookRoughWeight(
              amount: 3,
              unit: TemplateIngredientUnit.gram,
            ),
          ),
        ],
      ).withEstimateNotWeighed('a');

      final four = _portions(two, 4, food);
      final back = _portions(four, 2, food);

      expect(_take(four), 6);
      expect(_take(back), 3);
    });

    test('a line whose text names no amount at all: its estimate grows '
        'with the portions and goes back (Q2)', () {
      final food = _grams(20);
      final two = _run('etwas Öl', take: 20);

      final four = _portions(two, 4, food);
      final back = _portions(four, 2, food);

      expect(_take(four), 40);
      expect(_take(back), 20);
    });
  });

  group('B1: "Gewicht fehlt" with a take of 0, then "Nicht wiegen"', () {
    // A plain food of the Vorrat picked by hand, kept in grams: "Walnüsse"
    // 200 g, taken for "1 Handvoll Nüsse" with 0 until the cook weighs.
    final walnuts = stockItem(
      'w',
      200,
    ).copyWith(name: 'Walnüsse', aiEstimated: true);

    for (final text in ['1 Handvoll Nüsse', 'Öl']) {
      test('"$text": answered without a food, an estimate is to come, and '
          'finishing is not blocked', () {
        final run = buildCookRun(
          lines: [
            textLine(
              'a',
              text,
              settlement: assigned({'w': 0}),
              addedItemIds: const ['w'],
            ),
          ],
        );

        final after = cookWithoutWeighing(run, 'a', {'w': walnuts}, const {});

        expect(after.isNotWeighed('a'), isTrue);
        expect(
          after.lineOf('a')!.settlement,
          isA<LineIgnored>(),
          reason: 'never a silent take of 0 as "nicht gewogen"',
        );
        expect(cookLineTakesNothing(after, after.lineOf('a')!), isFalse);
      });
    }

    test('a plain food the cook entered by hand in pieces (30 walnuts of '
        '5 g, take 0, "Gewicht fehlt"): "Nicht wiegen" takes the food from '
        'the line and waits for an estimate', () {
      final entered = stockItem(
        'w',
        30,
        unit: InventoryAmountUnit.piece,
        servingQuantity: 5,
        servingQuantityUnit: 'g',
      ).copyWith(name: 'Walnüsse', aiEstimated: true);
      final run = buildCookRun(
        lines: [
          textLine(
            'a',
            '1 Handvoll Nüsse',
            settlement: assigned({'w': 0}),
            addedItemIds: const ['w'],
          ),
        ],
      );

      final after = cookWithoutWeighing(run, 'a', {'w': entered}, const {});

      expect(after.isNotWeighed('a'), isTrue);
      expect(after.lineOf('a')!.settlement, isA<LineIgnored>());
      final view = buildKochmodusView(
        run: after,
        saved: true,
        ended: false,
        busy: false,
        reopened: false,
        finished: null,
        tab: null,
        items: [entered],
        otherReservations: const {},
        utensils: const [],
        parser: _parser,
      );
      expect(KochmodusEstimateFlow.toEstimate(view, 'a'), isNotNull);
    });

    test('the page asks the estimate for it (toEstimate)', () {
      final run = buildCookRun(
        lines: [
          textLine(
            'a',
            '1 Handvoll Nüsse',
            settlement: assigned({'w': 0}),
            addedItemIds: const ['w'],
          ),
        ],
      );
      final view = buildKochmodusView(
        run: run,
        saved: true,
        ended: false,
        busy: false,
        reopened: false,
        finished: null,
        tab: null,
        items: [walnuts],
        otherReservations: const {},
        utensils: const [],
        parser: _parser,
      );

      expect(KochmodusEstimateFlow.toEstimate(view, 'a'), isNotNull);
    });
  });

  group(
    'B2: "2 Tassen Reis" on a plain food in grams, then "Menge ändern"',
    () {
      final rice = stockItem(
        'w',
        1000,
      ).copyWith(name: 'Reis', aiEstimated: true);

      test('"Nicht wiegen" keeps 300 g, 4 Tassen take 600 g, back to 2 take '
          '300 g', () {
        final picked = buildCookRun(
          lines: [
            textLine(
              'a',
              '2 Tassen Reis',
              settlement: assigned({'w': 300}),
              addedItemIds: const ['w'],
            ),
          ],
        );
        final marked = cookWithoutWeighing(picked, 'a', {'w': rice}, const {});
        expect(_take(marked), 300);

        final four = _amount(marked, 4, rice);
        final back = _amount(four, 2, rice);

        expect(_take(four), 600);
        expect(_take(back), 300);
        expect(four.isNotWeighed('a'), isTrue);
      });
    },
  );

  group('B3: a food made for this cooking, the line not "nicht gewogen"', () {
    // "Mit KI schätzen" in one tap: 240 g made for the cooking.
    final made = _grams(240);
    CookRun oneTap() => buildCookRun(
      portions: 2,
      basePortions: 2,
      lines: [
        textLine(
          'a',
          '240 g Reis',
          settlement: assigned({'est': 240}),
          addedItemIds: const ['est'],
        ),
      ],
    );

    test('portions 2 → 4 take 480 g, back to 2 take 240 g', () {
      final four = _portions(oneTap(), 4, made);
      final back = _portions(four, 2, made);

      expect(_take(four), 480);
      expect(_take(back), 240);
    });

    test('"Menge ändern" to 480 g takes 480 g, beyond the food\'s own '
        'amount', () {
      final run = _amount(oneTap(), 480, made);

      expect(_take(run), 480);
    });

    test('a weighed "nicht gewogen" estimate whose weight is cleared '
        'follows the portions again', () {
      final weighed = oneTap().withEstimateNotWeighed('a').weigh('a', 100);
      final cleared = weighed.weigh('a', null);

      final four = _portions(cleared, 4, made);

      expect(_take(four), 480);
    });

    test('control: a real food with too little stock still opens the '
        'line (F16)', () {
      final real = stockItem('r', 100).copyWith(name: 'Reis');
      final run = buildCookRun(
        portions: 2,
        basePortions: 2,
        lines: [
          textLine('a', '240 g Reis', settlement: assigned({'r': 100})),
        ],
      );

      final four = _portions(run, 4, real);

      expect(
        four.lineOf('a')!.settlement,
        isA<LineOpen>(),
        reason: '480 g is more than the 100 g it has: the line opens',
      );
    });
  });

  group('Q2: "Salz und Pfeffer" without an amount', () {
    test('2 → 4 portions after it landed double the estimate, back halves '
        'it', () {
      final food = _grams(10);
      final two = buildCookRun(
        portions: 2,
        basePortions: 2,
        lines: [
          textLine(
            'a',
            'Salz und Pfeffer',
            settlement: assigned({'est': 10}),
            addedItemIds: const ['est'],
          ),
        ],
      ).withEstimateNotWeighed('a');

      final four = _portions(two, 4, food);
      final back = _portions(four, 2, food);

      expect(_take(four), 20);
      expect(_take(back), 10);
    });
  });

  test('CookingPortionsChange: an added "2,5 Zwiebeln" at 2 portions is 5 at '
      '4 portions (the part of a piece, not the rounded 3 doubled)', () {
    final run = buildCookRun(
      portions: 2,
      basePortions: 2,
      lines: [textLine('z', '2,5 Zwiebeln', origin: CookLineOrigin.added)],
    );

    final after = const CookingPortionsChange(4).apply(run, (
      items: const [],
      otherReservations: const <String, int>{},
      parser: _parser,
      refill: (run, lineId, itemIds) => run,
    ));

    expect(after.lineOf('z')!.amount, 5);
  });

  test('CookingPortionsChange: an added "1/2 Zitrone" at 2 portions is 1 at '
      '4 portions, not 2', () {
    final run = buildCookRun(
      portions: 2,
      basePortions: 2,
      lines: [textLine('z', '1/2 Zitrone', origin: CookLineOrigin.added)],
    );

    final after = const CookingPortionsChange(4).apply(run, (
      items: const [],
      otherReservations: const <String, int>{},
      parser: _parser,
      refill: (run, lineId, itemIds) => run,
    ));

    expect(after.lineOf('z')!.amount, 1);
  });

  // P28 (user 2026-12-26, "abziehen"): "Nicht wiegen" on a line that already
  // has a food the cook chose keeps it and takes the line's need from it.
  group('P28: "Nicht wiegen" keeps the pick and takes what the line needs', () {
    // My jar of [stock] g of Paprikapulver, real stock.
    InventoryItem jar(int stock, {String id = 'jar'}) =>
        stockItem(id, stock).copyWith(name: 'Paprikapulver');

    // "[text]" picked with [takes] (item id -> take), cooked for 2 as written.
    CookRun picked(
      String text,
      Map<String, int> takes, {
      List<String> added = const [],
      int? weighed,
      CookLineConversion? conversion,
    }) => buildCookRun(
      portions: 2,
      basePortions: 2,
      lines: [
        textLine(
          'a',
          text,
          settlement: assigned(takes),
          addedItemIds: added,
          weighed: weighed,
          conversion: conversion,
        ),
      ],
    );

    int take(CookRun run, [String id = 'jar']) =>
        (run.lineOf('a')!.settlement as LineAssigned).takes
            .where((take) => take.itemId == id)
            .fold(0, (sum, take) => sum + take.amount);

    KochmodusView viewOf(CookRun run, List<InventoryItem> items) =>
        buildKochmodusView(
          run: run,
          saved: true,
          ended: false,
          busy: false,
          reopened: false,
          finished: null,
          tab: null,
          items: items,
          otherReservations: const {},
          utensils: const [],
          parser: _parser,
        );

    for (final (label, added) in [
      ('a food from the Vorrat', const <String>[]),
      ('a scanned food added for the line', const ['jar']),
    ]) {
      test('$label, "6 g Paprikapulver" of a 100 g jar: the line keeps the '
          'jar, takes 6 g, "nicht gewogen", the page asks no estimate', () {
        final food = jar(100);
        final run = picked('6 g Paprikapulver', {'jar': 6}, added: added);

        final after = cookWithoutWeighing(run, 'a', {'jar': food}, const {});

        expect(after.isNotWeighed('a'), isTrue);
        expect(after.lineOf('a')!.settlement, isA<LineAssigned>());
        expect(take(after), 6);
        expect(after.reservations, {'jar': 6});
        expect(
          KochmodusEstimateFlow.toEstimate(viewOf(after, [food]), 'a'),
          isNull,
        );
      });
    }

    test('"2 TL Paprikapulver" with 3 g to the spoon: the same', () {
      final food = jar(100);
      final run = picked(
        '2 TL Paprikapulver',
        {'jar': 6},
        conversion: const CookLineConversion(
          amountPerPiece: 3,
          unit: TemplateIngredientUnit.gram,
        ),
      );

      final after = cookWithoutWeighing(run, 'a', {'jar': food}, const {});

      expect(after.isNotWeighed('a'), isTrue);
      expect(take(after), 6);
      expect(
        KochmodusEstimateFlow.toEstimate(viewOf(after, [food]), 'a'),
        isNull,
      );
    });

    test('picked and weighed 5 g, then "Nicht wiegen": the weight goes, the '
        'line takes 6 g', () {
      final food = jar(100);
      final run = picked('6 g Paprikapulver', {'jar': 5}, weighed: 5);

      final after = cookWithoutWeighing(run, 'a', {'jar': food}, const {});

      expect(after.lineOf('a')!.weighed, isNull);
      expect(after.isNotWeighed('a'), isTrue);
      expect(take(after), 6);
    });

    test('"Menge ändern" to 12 g and back: 12 g, then 6 g from the jar', () {
      final food = jar(100);
      final kept = cookWithoutWeighing(
        picked('6 g Paprikapulver', {'jar': 6}),
        'a',
        {'jar': food},
        const {},
      );

      final doubled = _amount(kept, 12, food);
      final back = _amount(doubled, 6, food);

      expect(take(doubled), 12);
      expect(doubled.isNotWeighed('a'), isTrue);
      expect(take(back), 6);
    });

    test('doubled portions and back: 12 g, then 6 g from the jar', () {
      final food = jar(100);
      final kept = cookWithoutWeighing(
        picked('6 g Paprikapulver', {'jar': 6}),
        'a',
        {'jar': food},
        const {},
      );

      final doubled = _portions(kept, 4, food);
      final back = _portions(doubled, 2, food);

      expect(take(doubled), 12);
      expect(take(back), 6);
    });

    test('only 4 g of the jar free, 6 g needed: no question, the line stays '
        'answered and takes the 6 g', () {
      final food = jar(4);
      final run = picked('6 g Paprikapulver', {'jar': 4});

      final after = cookWithoutWeighing(run, 'a', {'jar': food}, const {});

      expect(after.lineOf('a')!.settlement, isA<LineAssigned>());
      expect(after.isNotWeighed('a'), isTrue);
      expect(take(after), 6);
      expect(
        KochmodusEstimateFlow.toEstimate(viewOf(after, [food]), 'a'),
        isNull,
      );
    });

    test('"1 Handvoll Nüsse" picked in grams, whose need cannot be said: the '
        'pick goes, an estimate is asked for (as before)', () {
      final nuts = stockItem('nuts', 200).copyWith(name: 'Walnüsse');
      final run = picked('1 Handvoll Nüsse', {'nuts': 0});

      final after = cookWithoutWeighing(run, 'a', {'nuts': nuts}, const {});

      expect(after.lineOf('a')!.settlement, const LineIgnored());
      expect(after.isNotWeighed('a'), isTrue);
      expect(after.reservations, isEmpty);
      expect(
        KochmodusEstimateFlow.toEstimate(viewOf(after, [nuts]), 'a'),
        isNotNull,
      );
    });

    test('two picks on one line (4 g and 2 g): both stay, together 6 g', () {
      final a = jar(100);
      final b = jar(100, id: 'jar2');
      final run = picked('6 g Paprikapulver', {'jar': 4, 'jar2': 2});

      final after = cookWithoutWeighing(run, 'a', {
        'jar': a,
        'jar2': b,
      }, const {});

      expect(after.isNotWeighed('a'), isTrue);
      expect(take(after) + take(after, 'jar2'), 6);
      expect(take(after), greaterThan(0));
      expect(take(after, 'jar2'), greaterThan(0));
    });
  });
}
