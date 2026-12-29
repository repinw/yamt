import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_snack_bar_card.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import 'discard_free_harness.dart';

// Source: K81 in lib/features/inventory/CRITERIA.md, section "Aussortieren
// ohne Gründe" (issue #1041): a success message names the amount and the
// food, with a no-break space between a number and its unit.

void main() {
  // Item rows: item, what I enter, message. "Rückgängig" shows.
  final itemRows = <(InventoryItem, String, String)>[
    (skyr(500), '100', '${withUnit('100', 'g')} Skyr aussortiert.'),
    (milch(1000), '250', '${withUnit('250', 'ml')} Milch aussortiert.'),
    (eier(10), '3', '${withUnit('3', 'Stk')} Eier aussortiert.'),
    (eier(10), '1', '${withUnit('1', 'Stk')} Eier aussortiert.'),
    (eier(10), '0,5', '${withUnit('0,5', 'Stk')} Eier aussortiert.'),
  ];
  for (final (item, entered, message) in itemRows) {
    testWidgets(
      'K81, SB4: ${item.name}, $entered: "$message" with "Rückgängig"',
      (tester) async {
        await pumpDiscardFree(tester, items: [item], openItemId: item.id);
        await tapTrash(tester);

        await typeAmount(tester, entered);
        await tapAmountConfirm(tester);

        expectOneMessage(message);
        expect(find.text('Rückgängig'), findsOneWidget);
        final card = tester.widget<AppSnackBarCard>(
          find.byType(AppSnackBarCard),
        );
        expect(card.picture, isNotNull);
        expect(card.detail, isNull);
      },
    );
  }

  testWidgets('K81: all of "Skyr": "Skyr aussortiert." with "Rückgängig"', (
    tester,
  ) async {
    await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await tapAmountFill(tester);
    await tapAmountConfirm(tester);
    await tapQuestionDeed(tester);

    expectOneMessage('Skyr aussortiert.');
    expect(find.text('Rückgängig'), findsOneWidget);
  });

  testWidgets('K81: "Skyr" used up: "Skyr aussortiert." with "Rückgängig"', (
    tester,
  ) async {
    await pumpDiscardFree(tester, items: [skyr(0)]);
    await tapTrash(tester);
    await tapQuestionDeed(tester);

    expectOneMessage('Skyr aussortiert.');
    expect(find.text('Rückgängig'), findsOneWidget);
  });

  // Meal rows: meal, what I choose, message. No "Rückgängig".
  final mealRows = <(String, String, String)>[
    (
      'Linsensuppe',
      '1',
      '${withUnit('1', 'Portion')} Linsensuppe weggeworfen.',
    ),
    (
      'Linsensuppe',
      '3',
      '${withUnit('3', 'Portionen')} Linsensuppe weggeworfen.',
    ),
    (
      'Linsensuppe',
      '0,5',
      '${withUnit('0,5', 'Portionen')} Linsensuppe weggeworfen.',
    ),
    ('Pizza', '1', '${withUnit('1', 'Stück')} Pizza weggeworfen.'),
    ('Pizza', '2', '${withUnit('2', 'Stück')} Pizza weggeworfen.'),
  ];
  for (final (name, chosen, message) in mealRows) {
    testWidgets('K81: $name, $chosen: "$message" without "Rückgängig"', (
      tester,
    ) async {
      await pumpDiscardFree(
        tester,
        meals: [if (name == 'Pizza') pizza() else linsensuppe()],
      );
      await tapThrowAway(tester);

      await typePortions(tester, chosen);
      await tapPortionsConfirm(tester);

      expect(find.text(message), findsOneWidget);
      expect(find.text('Rückgängig'), findsNothing);
    });
  }

  testWidgets('K81: all of "Linsensuppe": "Linsensuppe weggeworfen." once, '
      'without "Rückgängig"', (tester) async {
    await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);
    await typePortions(tester, '4');
    await tapPortionsConfirm(tester);
    await tapQuestionDeed(tester);

    expect(find.text('Linsensuppe weggeworfen.'), findsOneWidget);
    expect(find.text('Rückgängig'), findsNothing);
  });
}
