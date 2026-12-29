// K33 to K37 for generic foods in the way in Vorrat: the plus takes a piece
// or asks, the list counts in pieces, the switch Stück/Gramm, saving.
import 'package:flutter/widgets.dart' show EditableText, Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/product_search_collection_view.dart';

import '../../../helpers/kcal_bar_handles.dart';
import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_scenario.dart';

Future<CollectApp> openVorrat(WidgetTester tester) async {
  final foods = [
    serverApfel,
    serverBanane,
    serverBirne,
    serverBrot,
    serverReisRoh,
    serverReisGekocht,
    serverMehl,
  ];
  return await openCollecting(
    tester,
    ways['Vorrat']!,
    off: await serverWith(eaten: foods, raw: foods, perWord: true),
  );
}

Future<void> collectTyped(WidgetTester tester, String word, String row) async {
  await typeSearch(tester, word);
  await collect(tester, row);
}

/// What the amount field of the sheet that is open holds.
String fieldText(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText).last).controller.text;

/// Opens the sheet of the amount of Apfel, collected as 1 Stück.
Future<void> openAppleSheet(WidgetTester tester) async {
  await openVorrat(tester);
  await collectTyped(tester, 'Apfel', 'Apfel');
  await openList(tester, 1);
  await tester.tap(find.bySemanticsLabel('Anzahl Apfel ändern'));
  await settle(tester);
}

Future<void> tapUnit(WidgetTester tester, String unit) async {
  await tester.tap(find.text(unit));
  await settle(tester);
}

void main() {
  group('K33 the plus in the Vorrat', () {
    for (final (word, food, amount) in [
      ('Apfel', 'Apfel', '1 Stück, 125 g'),
      ('Banane', 'Banane', '1 Stück, 120 g'),
      ('Birne', 'Birne', '1 Stück, 145 g'),
    ]) {
      searchTest('K33: the plus on $food takes $amount', (tester) async {
        await openVorrat(tester);
        await collectTyped(tester, word, food);

        expect(barOf(1), findsWidgets);
        expect(find.text(food), findsOneWidget, reason: 'bar, line 1');
        expect(find.text(amount), findsOneWidget, reason: 'bar, line 2');
        expect(find.text('In den Vorrat'), findsOneWidget);
      });
    }

    for (final (word, food) in [
      ('Brot', 'Brot'),
      ('Reis', 'Reis, gekocht'),
      ('Reis', 'Reis, roh'),
      ('Mehl', 'Mehl'),
    ]) {
      searchTest('K33: the plus on $food asks first, nothing is collected '
          'yet', (tester) async {
        await openVorrat(tester);
        await typeSearch(tester, word);
        await tester.tap(plusOf(food));
        await settle(tester);

        expect(find.text('Wie viel $food?'), findsOneWidget);
        expect(barOf(1), findsNothing);
      });
    }
  });

  group('K36 the question for the amount', () {
    searchTest('K36: Mehl: the choices "500 g" and "1 kg", and "Hinzufügen" '
        'waits for an amount', (tester) async {
      await openVorrat(tester);
      await typeSearch(tester, 'Mehl');
      await tester.tap(plusOf('Mehl'));
      await settle(tester);

      expect(find.text('Wie viel Mehl?'), findsOneWidget);
      expect(find.text('500 g'), findsOneWidget);
      expect(find.text('1 kg'), findsOneWidget);
      expect(find.text('Hinzufügen'), findsOneWidget, reason: 'S78');
      expect(buttonEnabled(tester, find.text('Hinzufügen')), isFalse);
      expect(find.text('Dazunehmen'), findsNothing, reason: 'S78');
      await typeInSheet(tester, '0');
      expect(buttonEnabled(tester, find.text('Hinzufügen')), isFalse);
    });

    searchTest('K36 (S84): a tap on "1 kg" collects Mehl, 1 kg, at once', (
      tester,
    ) async {
      await openVorrat(tester);
      await typeSearch(tester, 'Mehl');
      await tester.tap(plusOf('Mehl'));
      await settle(tester);
      await tester.tap(find.text('1 kg'));
      await settle(tester);

      expect(find.text('Wie viel Mehl?'), findsNothing, reason: 'closed');
      await openList(tester, 1);
      expect(find.text('Mehl'), findsOneWidget);
      expect(find.text('1 kg'), findsOneWidget);
    });

    searchTest('K36: typing 750 and "Hinzufügen" collect Mehl, 750 g', (
      tester,
    ) async {
      await openVorrat(tester);
      await typeSearch(tester, 'Mehl');
      await tester.tap(plusOf('Mehl'));
      await settle(tester);
      await typeInSheet(tester, '750');
      await tester.tap(find.text('Hinzufügen'));
      await settle(tester);

      await openList(tester, 1);
      expect(find.text('750 g'), findsOneWidget);
    });

    searchTest('K36: closing the sheet collects nothing', (tester) async {
      await openVorrat(tester);
      await typeSearch(tester, 'Mehl');
      await tester.tap(plusOf('Mehl'));
      await settle(tester);
      expect(find.text('Wie viel Mehl?'), findsOneWidget);
      await phoneBack(tester);

      expect(find.text('Wie viel Mehl?'), findsNothing);
      expect(barOf(1), findsNothing);
    });

    searchTest('K36: a drink asks in ml with "500 ml" and "1 l"', (
      tester,
    ) async {
      await openCollecting(
        tester,
        ways['Vorrat']!,
        off: await serverWith(eaten: [serverMilch]),
      );
      await typeSearch(tester, 'Milch');
      await tester.tap(plusOf('Milch'));
      await settle(tester);

      expect(find.text('Wie viel Milch?'), findsOneWidget);
      expect(find.text('500 ml'), findsOneWidget);
      expect(find.text('1 l'), findsOneWidget);
      expect(find.text('500 g'), findsNothing);
      expect(find.text('1 kg'), findsNothing);
    });
  });

  group('K34 and K35 pieces and grams of Apfel', () {
    searchTest('K35: the sheet shows Apfel, the amount, the switch Stück '
        '| Gramm and "Übernehmen"', (tester) async {
      await openAppleSheet(tester);

      expect(find.text('Stück'), findsOneWidget);
      expect(find.text('Gramm'), findsOneWidget);
      expect(find.text('Übernehmen'), findsOneWidget);
      expect(fieldText(tester), '1', reason: 'starts in the unit of the row');
    });

    for (final (typed, hint) in [
      ('6', 'zusammen 750 g'),
      ('1', 'zusammen 125 g'),
    ]) {
      searchTest('K35: $typed Stück say "$hint"', (tester) async {
        await openAppleSheet(tester);
        await typeInSheet(tester, typed);

        expect(find.text(hint), findsOneWidget);
      });
    }

    for (final (typed, hint) in [
      ('750', 'etwa 6 Stück'),
      ('800', 'etwa 6 Stück'),
      ('60', 'etwa 1 Stück'),
    ]) {
      searchTest('K35: $typed g say "$hint"', (tester) async {
        await openAppleSheet(tester);
        await tapUnit(tester, 'Gramm');
        await typeInSheet(tester, typed);

        expect(find.text(hint), findsOneWidget);
      });
    }

    searchTest('K35: 6 Stück switched to Gramm show 750', (tester) async {
      await openAppleSheet(tester);
      await typeInSheet(tester, '6');
      await tapUnit(tester, 'Gramm');

      expect(fieldText(tester), '750');
    });

    searchTest('K35: 800 g, to Stück (6), nothing changed, back to Gramm '
        'is 800 g again', (tester) async {
      await openAppleSheet(tester);
      await tapUnit(tester, 'Gramm');
      await typeInSheet(tester, '800');
      await tapUnit(tester, 'Stück');
      expect(fieldText(tester), '6');
      await tapUnit(tester, 'Gramm');

      expect(fieldText(tester), '800');
      expect(find.text('etwa 6 Stück'), findsOneWidget);
    });

    searchTest('K35: 800 g, to Stück, changed to 7, back to Gramm is 875 g', (
      tester,
    ) async {
      await openAppleSheet(tester);
      await tapUnit(tester, 'Gramm');
      await typeInSheet(tester, '800');
      await tapUnit(tester, 'Stück');
      await typeInSheet(tester, '7');
      expect(find.text('zusammen 875 g'), findsOneWidget);
      await tapUnit(tester, 'Gramm');

      expect(fieldText(tester), '875');
    });

    searchTest('K35: "Übernehmen" cannot be tapped while the amount is empty '
        'or 0', (tester) async {
      await openAppleSheet(tester);
      await typeInSheet(tester, '');
      expect(buttonEnabled(tester, find.text('Übernehmen')), isFalse);
      await typeInSheet(tester, '0');
      expect(buttonEnabled(tester, find.text('Übernehmen')), isFalse);
    });

    searchTest('K34: 6 Stück show "6 Stück" and "je 125 g" in the list', (
      tester,
    ) async {
      await openAppleSheet(tester);
      await typeInSheet(tester, '6');
      await tester.tap(find.text('Übernehmen'));
      await settle(tester);

      expect(find.text('6 Stück'), findsOneWidget);
      expect(find.text('je 125 g'), findsOneWidget);
    });

    searchTest('K35: "Übernehmen" in Gramm makes the row show 750 g', (
      tester,
    ) async {
      await openAppleSheet(tester);
      await tapUnit(tester, 'Gramm');
      await typeInSheet(tester, '750');
      await tester.tap(find.text('Übernehmen'));
      await settle(tester);

      expect(find.text('750 g'), findsOneWidget);
    });
  });

  group('K37 saving into the Vorrat', () {
    searchTest('K37: 6 Stück of Apfel and 1 kg Mehl are saved as 6 apples '
        'counted in pieces of 125 g and 1000 g Mehl', (tester) async {
      final app = await openVorrat(tester);
      await collectTyped(tester, 'Apfel', 'Apfel');
      await openList(tester, 1);
      await tester.tap(find.bySemanticsLabel('Anzahl Apfel ändern'));
      await settle(tester);
      await typeInSheet(tester, '6');
      await tester.tap(find.text('Übernehmen'));
      await settle(tester);
      await tester.tap(find.bySemanticsLabel('Zurück zur Suche'));
      await settle(tester);
      await typeSearch(tester, 'Mehl');
      await tester.tap(plusOf('Mehl'));
      await settle(tester);
      await tester.tap(find.text('1 kg'));
      await settle(tester);
      await tester.tap(find.text('In den Vorrat'));
      await settle(tester);

      final items = {for (final i in app.vorrat.items) i.name: i};
      expect(items.keys, unorderedEquals(['Apfel', 'Mehl']));
      final apples = items['Apfel']!;
      expect(apples.amountUnit, InventoryAmountUnit.piece);
      expect(apples.currentAmount / apples.amountScale, 6);
      expect(apples.servingQuantity, 125);
      final flour = items['Mehl']!;
      expect(flour.amountUnit, InventoryAmountUnit.gram);
      expect(flour.currentAmount, 1000);
    });

    searchTest('K37: Apfel entered as 750 g is saved as 750 g', (tester) async {
      final app = await openVorrat(tester);
      await collectTyped(tester, 'Apfel', 'Apfel');
      await openList(tester, 1);
      await tester.tap(find.bySemanticsLabel('Anzahl Apfel ändern'));
      await settle(tester);
      await tapUnit(tester, 'Gramm');
      await typeInSheet(tester, '750');
      await tester.tap(find.text('Übernehmen'));
      await settle(tester);
      await tester.tap(find.text('In den Vorrat'));
      await settle(tester);

      expect(app.vorrat.items, hasLength(1));
      final apples = app.vorrat.items.single;
      expect(apples.name, 'Apfel');
      expect(apples.amountUnit, InventoryAmountUnit.gram);
      expect(apples.currentAmount, 750);
    });
  });

  searchTest('K91: the collected list for the Vorrat has no kcal bar', (
    tester,
  ) async {
    await openVorrat(tester);
    await collectTyped(tester, 'Apfel', 'Apfel');
    await openList(tester, 1);

    final list = find.byType(ProductSearchCollectionView);
    expect(
      find.descendant(of: list, matching: find.text('Apfel')),
      findsWidgets,
    );
    expect(kcalBarsIn(list), findsNothing);
  });

  searchTest('K91: "Selbst eintragen" has no kcal bar', (tester) async {
    await openVorrat(tester);
    await tester.tap(
      find.byKey(const Key('product_search_hub_search_create_own_action')),
    );
    await settle(tester);

    expect(
      find.byKey(const Key('receipt_review_manual_name_field')),
      findsOneWidget,
    );
    expect(kcalBarsIn(), findsNothing);
  });
}
