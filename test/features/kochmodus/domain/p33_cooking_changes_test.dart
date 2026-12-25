// P33: what counts as a change of a finished cooking against its base, one
// test per row of the table. The base is what the cooking started with: the
// recipe lines of the run (`CookRunLine.text` of the origin `recipe`) for the
// portions `basePortions`, scaled to the portions at the end.
//
// The public entry the builder provides (proposal of the tester):
//   lib/features/kochmodus/domain/cooking_changes.dart
//   List<RecipeDifferencePart> cookingParts(cookingLines(run))
// in the order of the base's lines, added lines at the end, empty when
// nothing counts. The card line is `recipeDifferenceText` of these parts.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/recipe_difference_text.dart';
import 'package:yamt/features/kochmodus/domain/cooking_changes.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../acceptance/kochen_harness.dart';
import '../acceptance/p33_harness.dart';
import '../presentation/kochmodus_cooking_harness.dart';

typedef _Change = CookRun Function(CookRun run);

CookRunLine _added(String id, String text) => cookedLine(
  id,
  text,
  settlement: LineAssigned(const [ItemTake(itemId: 'cream', amount: 50)]),
);

CookRunLine _restOnList(String text) => CookRunLine(
  id: 'line-0-rest',
  text: text,
  origin: CookLineOrigin.added,
  conversion: null,
  amount: null,
  amountPortions: null,
  amountUnit: null,
  settlement: const LineShopping(),
  weighed: null,
  potId: null,
  addedItemIds: const [],
);

void main() {
  late AppLocalizations de;

  setUpAll(() async {
    de = await AppLocalizations.delegate.load(const Locale('de'));
  });

  // [expected] null: no change. [lines] is the base; [portions] the portions
  // at the end.
  void row(
    String what,
    _Change change,
    String? expected, {
    List<String> lines = kochenLines,
    int portions = 4,
  }) {
    test('P33: $what', () {
      final run = endRun(lines: lines, portions: portions, change: change);

      final parts = cookingParts(cookingLines(run));

      if (expected == null) {
        expect(parts, isEmpty);
      } else {
        final text = recipeDifferenceText(
          RecipeDifference(portions: null, parts: parts, stepsChanged: false),
          de,
        );
        expect(text, expected);
      }
    });
  }

  CookRun Function(CookRun) weigh(int at, int grams) =>
      (run) => run.weigh(lineId(at), grams);
  CookRun Function(CookRun) amount(int at, int n) =>
      (run) => run.withAmount(lineId(at), n);
  CookRun Function(CookRun) leaveOut(int at) =>
      (run) => run.settle(lineId(at), const LineIgnored());

  row('nothing changed', (run) => run, null);
  row('Hack weighed 503 g', weigh(hack, 503), null);
  row('Hack weighed 455 g (9 % less)', weigh(hack, 455), null);
  row(
    'Hack weighed 450 g (exactly 10 % less)',
    weigh(hack, 450),
    'Hack 450 statt 500 g',
  );
  row('Hack weighed 549 g (9.8 % more)', weigh(hack, 549), null);
  row(
    'Hack weighed 550 g (exactly 10 % more)',
    weigh(hack, 550),
    'Hack 550 statt 500 g',
  );
  row(
    'Hack set to 400 g with "Menge ändern"',
    amount(hack, 400),
    'Hack 400 statt 500 g',
  );
  row('"400 g Hack" said', amount(hack, 400), 'Hack 400 statt 500 g');
  row(
    'Hack weighed 300 g, then 100 g more said (400 g in the pot)',
    weigh(hack, 400),
    'Hack 400 statt 500 g',
  );
  row('Öl weighed 11 g', weigh(oel, 11), 'Öl 11 statt 10 g');
  row('Reis: "Nur 180 g nehmen"', amount(reis, 180), 'Reis 180 statt 240 g');
  row(
    'Reis: "60 g kaufen", the line stays 240 g',
    (run) => run.addLine(_restOnList('60 g Reis')),
    null,
  );
  row(
    'Spitzkohl weighed 1,2 kg',
    weigh(spitzkohl, 1200),
    'Spitzkohl 1,2 kg statt 800 g',
  );
  row(
    'cooked for 6, every amount as the base makes for 6',
    (run) => run,
    null,
    portions: 6,
  );
  row(
    'cooked for 6, Hack weighed 800 g (6.7 % more than 750 g)',
    weigh(hack, 800),
    null,
    portions: 6,
  );
  row(
    'cooked for 6, Hack weighed 825 g (10 % more)',
    weigh(hack, 825),
    'Hack 825 statt 750 g',
    portions: 6,
  );
  row(
    'Möhren weighed 210 g at 6 portions',
    weigh(moehren, 210),
    'Möhren 210 statt 300 g',
    portions: 6,
  );
  row('"1 Zwiebel" set to 2', amount(zwiebel, 2), 'Zwiebel 2 statt 1');
  row('"1 Zwiebel" weighed 90 g', weigh(zwiebel, 90), null);
  row(
    '"2 Zehen Knoblauch", "3 Zehen Knoblauch" said',
    amount(knoblauch, 3),
    'Knoblauch 3 statt 2 Zehen',
  );
  row('"2 TL Paprikapulver" weighed 5 g', weigh(paprika, 5), null);
  row(
    '"2 TL Paprikapulver" "Nicht wiegen"',
    (run) => run.withNotWeighed(lineId(paprika)),
    null,
  );
  row(
    '"1 Prise Salz" (starts open, P43), "5 g Salz" said',
    weigh(0, 5),
    null,
    lines: const ['1 Prise Salz'],
  );
  row(
    '"etwas Petersilie" weighed 30 g',
    weigh(0, 30),
    null,
    lines: const ['etwas Petersilie'],
  );
  row('Kümmel "Weglassen"', leaveOut(kuemmel), 'ohne Kümmel');
  row(
    'Kümmel "Weglassen", then "Auswahl zurücknehmen" and "Hab ich"',
    (run) => leaveOut(kuemmel)(run).withTakes(lineId(kuemmel), const [
      ItemTake(itemId: 'kuemmel', amount: 5),
    ]),
    null,
  );
  row(
    'Spitzkohl "Austauschen" to "Chinakohl", 800 g',
    (run) => run.withSwap(lineId(spitzkohl), 'Chinakohl'),
    'Chinakohl statt Spitzkohl',
  );
  row(
    'Hack "Austauschen" to "Hähnchenhack", 400 g',
    (run) => run
        .withSwap(lineId(hack), 'Hähnchenhack')
        .withAmount(lineId(hack), 400),
    '400 g Hähnchenhack statt 500 g Hack',
  );
  row(
    'Spitzkohl "Austauschen", then "Auswahl zurücknehmen"',
    (run) => run
        .withSwap(lineId(spitzkohl), 'Chinakohl')
        .withoutSwap(lineId(spitzkohl)),
    null,
  );
  row(
    'Hack "Hab ich" with the Vorrat food "Rinderhack 5 % Fett"',
    (run) => run.withTakes(lineId(hack), const [
      ItemTake(itemId: 'rinderhack', amount: 500),
    ]),
    null,
  );
  row(
    'Sojasoße "Kaufen", not weighed',
    (run) => run.settle(lineId(soja), const LineShopping()),
    null,
  );
  row(
    '"Zutat hinzufügen" "50 g Sahne"',
    (run) => run.addLine(_added('a1', '50 g Sahne')),
    '+ Sahne',
  );
  row(
    '"50 g Sahne" added, then "Weglassen"',
    (run) => run
        .addLine(_added('a1', '50 g Sahne'))
        .settle('a1', const LineIgnored()),
    null,
  );
  row(
    '"50 g Sahne" added, then "Nicht wiegen"',
    (run) => run.addLine(_added('a1', '50 g Sahne')).withNotWeighed('a1'),
    '+ Sahne',
  );
  row(
    '"5 g Zimt" said, no line has that name',
    (run) => run.addLine(_added('a2', '5 g Zimt')),
    '+ Zimt',
  );
  row(
    'Hack 400 g, Kümmel weggelassen, "50 g Sahne" added: the base\'s order, '
        'added lines at the end',
    (run) => leaveOut(kuemmel)(
      amount(hack, 400)(run.addLine(_added('a1', '50 g Sahne'))),
    ),
    'Hack 400 statt 500 g · ohne Kümmel · + Sahne',
  );
}
