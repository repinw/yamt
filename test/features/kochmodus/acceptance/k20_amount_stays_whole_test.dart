// K20 (Look) of lib/features/kochmodus/CRITERIA.md (user 2026-12-17, "A: ganz
// zeigen"; phone test 2026-12-19: at text size 2.0 the button read
// "Nur 250 / g / nehmen"): in the ingredient cards of "Zuweisen" every label
// and button that holds an amount keeps the number and its unit on one line,
// at any text size. The text around the amount may wrap; "250 g" never splits.
//
// The page opens over a stored cooking at a phone width, at text scale 1.0,
// 1.3 and 2.0. Every paragraph on the card that holds a number with a unit is
// checked, so a label this test does not name cannot split either.
//
// Red for the right reason today: the amount and its unit are joined with a
// plain space, so a narrow button or line breaks between "250" and "g".
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_assign_step.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_answers.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/look_text_checks.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../kochmodus_fixtures.dart';
import '../presentation/kochmodus_cooking_harness.dart';

// A number with its unit, as the cards show them.
final _amountWithUnit = RegExp(r'\d+(?:[.,]\d+)? (?:g|kg|ml|l)(?![\wäöü])');

// A number and its unit with a plain space between them, which a line may
// break at.
final _breakableAmount = RegExp(r'\d (?:g|kg|ml|l)(?![\wäöü])');

InventoryItem _named(String id, String name, int amount) =>
    stockItem(id, amount).copyWith(name: name);

CookRun _run(List<CookRunLine> lines) => buildCookRun(
  pots: CookPotsChosen(pots: const [cookPotA], inCans: false),
  steps: const [],
  lines: lines,
);

void main() {
  late KochmodusCookingHarness harness;

  // A new household per test: the harness opens one router only.
  setUp(() async {
    harness = await KochmodusCookingHarness.open();
  });

  /// Opens the page; the first line is on the card.
  Future<void> open(
    WidgetTester tester,
    double scale,
    double width,
    String text,
    Map<String, int> stock,
    List<InventoryItem> items,
  ) async {
    await harness.stock(tester, items);
    await harness.store(
      tester,
      _run([textLine('a', text, settlement: assigned(stock))]),
    );
    await harness.pumpAssign(
      tester,
      't1',
      width: width,
      textScale: scale,
      locale: const Locale('de'),
    );
  }

  // Phone widths from a small phone to a wide one. The test font is wider than
  // the real one, so a sweep finds the width at which the real phone broke.
  const widths = [280.0, 320.0, 360.0];

  /// Drops the overflow stripe of a long row in the list below the card: it is
  /// not what these tests are about.
  void dropOverflow(WidgetTester tester) {
    final error = tester.takeException();
    if (error != null) {
      expect(error.toString(), contains('overflowed'));
    }
  }

  /// Fails if a number with its unit splits in any paragraph on the card.
  /// Returns how many amounts were found.
  int expectAmountsWhole(WidgetTester tester) {
    var checked = 0;
    final joinedByPlainSpace = <String>[];
    final card = find.byKey(KochmodusAssignStep.cardKey);
    expect(card, findsOneWidget, reason: 'the card is on the page');
    final paragraphs = find.descendant(
      of: card,
      matching: find.byType(RichText),
    );
    for (final element in paragraphs.evaluate()) {
      final raw = (element.widget as RichText).text.toPlainText();
      // The test font is wider than the real one and breaks at other places,
      // so the join itself is checked too: a no-break space between number
      // and unit, as the phone needs it.
      if (_breakableAmount.hasMatch(raw)) joinedByPlainSpace.add(raw);
      final words = plainWords(raw);
      final amounts = {
        for (final match in _amountWithUnit.allMatches(words)) match[0]!,
      };
      if (amounts.isEmpty) continue;
      // An amount wider than its box even on a line of its own cannot stay
      // whole, so the layout check skips it; the join above still holds.
      expectPartsOnOneLine(
        tester,
        find.byWidget(element.widget),
        amounts.toList(),
      );
      checked += amounts.length;
    }
    expect(
      joinedByPlainSpace,
      isEmpty,
      reason: 'number and unit are joined with a plain space in these texts',
    );
    return checked;
  }

  for (final scale in [1.0, 1.3, 2.0]) {
    for (final width in widths) {
      final at = 'at text scale $scale, width $width';

      testWidgets('K20: "Nur 250 g nehmen", "250 g kaufen" and "Es fehlen '
          '250 g" keep the amount whole $at', (tester) async {
        await open(
          tester,
          scale,
          width,
          '500 g Hack',
          {'mince': 250},
          [_named('mince', 'Hack', 250)],
        );
        dropOverflow(tester);

        expect(find.byKey(KochmodusCardAnswers.takeOnlyKey), findsOneWidget);
        expect(find.byKey(KochmodusCardAnswers.buyRestKey), findsOneWidget);
        expect(paragraphOf('Nur 250 g nehmen'), findsOneWidget);
        expect(paragraphOf('250 g kaufen'), findsOneWidget);
        expect(
          paragraphWhere((w) => w.contains('Es fehlen 250 g')),
          findsWidgets,
        );
        expect(expectAmountsWhole(tester), greaterThan(0));
      });

      testWidgets('K20: the free stock "von 500 g" of a picked food keeps '
          'the amount whole $at', (tester) async {
        await open(
          tester,
          scale,
          width,
          '400 g Haferflocken',
          {'oats': 400},
          [_named('oats', 'Haferflocken', 500)],
        );
        dropOverflow(tester);

        expect(
          paragraphWhere((w) => w.contains('von 500 g')),
          findsWidgets,
          reason: 'the row says how much of the food is free (P10)',
        );
        expect(expectAmountsWhole(tester), greaterThan(0));
      });
    }
  }
}
