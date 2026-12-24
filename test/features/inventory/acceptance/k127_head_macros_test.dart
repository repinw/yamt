import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';

// Source: K127 in lib/features/inventory/CRITERIA.md (#1062): the three macros
// and the kcal strip in the head are the right column of the table, at every
// moment. The values of the examples are the criterion's.

/// The three values of the head, as text.
List<String> _macros(WidgetTester tester) => [
  for (final macro in macroWords.keys) headMacro(tester, macro).value,
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K127: Speisequark from the Vorrat, "Gramm", 200: 0,4 g, 8,2 g, '
      '24 g', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    // The table shows today what the criterion says: the scenario is right.
    await dockEnterAmount(tester, '200');
    expect(tableRows(tester)['Fett']?.eaten, '0,4 g');
    expect(_macros(tester), ['0,4 g', '8,2 g', '24 g']);
    expectMacrosFollowTable(tester);
  });

  testWidgets('K127: I type 1, 8, 0: after every key the head equals the '
      'table; at 180 g: 0,4 g, 7,4 g, 21,6 g', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    await dockEnterAmount(tester, '200');
    await tapNumber(tester);
    for (final key in ['1', '8', '0']) {
      await pressKeys(tester, [key]);
      expectMacrosFollowTable(tester, reason: 'after the key $key');
      expectKcalFollowTable(tester);
    }
    expect(numberText(tester), '180');
    expect(tableRows(tester)['Kohlenhydrate']?.eaten, '7,4 g');
    expect(_macros(tester), ['0,4 g', '7,4 g', '21,6 g']);
  });

  testWidgets('K127: after a key press that deletes the number the head '
      'still equals the table', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    await dockEnterAmount(tester, '200');
    await tapNumber(tester);
    await pressKeys(tester, ['delete']);
    expect(find.text('Speisequark Magerstufe'), findsWidgets);
    expectMacrosFollowTable(tester, reason: 'with an empty number');
  });

  testWidgets('K127: the kcal strip: "170 kcal" for 250 g, "122 kcal" for '
      '180 g', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    await dockEnterAmount(tester, '250');
    expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
    expect(textOf(tester, eatHeadKcalKey), '170 kcal');
    expectKcalFollowTable(tester);
    await dockEnterAmount(tester, '180');
    expect(textOf(tester, eatHeadKcalKey), '122 kcal');
  });

  for (final packages in [1, 2]) {
    testWidgets('K127: "In den Vorrat", pack 500 g, "Packungen" $packages: '
        'one pack: 1 g, 20,5 g, 60 g and "340 kcal"', (tester) async {
      phone(tester);
      await openStockAddPage(tester, speisequark(), packages: packages);
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      expect(tableRows(tester)['Fett']?.eaten, '1 g');
      expect(_macros(tester), ['1 g', '20,5 g', '60 g']);
      expectMacrosFollowTable(tester);
      expect(textOf(tester, eatHeadKcalKey), '340 kcal');
    });
  }

  testWidgets('K127: "Apfel" from the search, 2 x "Klein (90 g)" = 180 g: '
      '0,9 g, 21,1 g, 0,7 g', (tester) async {
    phone(tester);
    await openApfelPage(tester, server: serverApfelHead);
    await dockEnterAmount(tester, '180');
    expect(tableRows(tester)['Fett']?.eaten, '0,9 g');
    expect(_macros(tester), ['0,9 g', '21,1 g', '0,7 g']);
    expectMacrosFollowTable(tester);
  });

  testWidgets('K127: "Eier", 2 "Stück", no weight per piece: the table shows '
      '"–", so does the head', (tester) async {
    phone(tester);
    await openItemPage(tester, eier());
    await dockEnterAmount(tester, '2');
    expect(find.text('Eier'), findsWidgets);
    expect(tableRows(tester)['Fett']?.eaten ?? '–', '–');
    expect(_macros(tester), ['–', '–', '–']);
    expectMacrosFollowTable(tester);
    expect(find.byKey(eatHeadMacroWordKey('fat')), findsOneWidget);
    expect(find.byKey(eatHeadKcalKey), findsNothing, reason: 'no strip');
    expect(find.textContaining('– kcal'), findsNothing);
  });

  testWidgets('K127: a product without a fat value: Fett "–", the other two '
      'follow the table', (tester) async {
    phone(tester);
    final item = speisequark().copyWith(
      nutrition: const GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: 68,
        per100Carbs: 4.1,
        per100Protein: 12,
      ),
    );
    await openItemPage(tester, item);
    await dockEnterAmount(tester, '200');
    expect(tableRows(tester).containsKey('Fett'), isFalse);
    expect(headMacro(tester, 'fat').value, '–');
    expect(headMacro(tester, 'fat').word, 'Fett');
    expect(headMacro(tester, 'carbs').value, '8,2 g');
    expect(headMacro(tester, 'protein').value, '24 g');
    expectMacrosFollowTable(tester);
  });

  testWidgets('K127: a food without any values: no table, "–" three times, '
      'no kcal strip', (tester) async {
    phone(tester);
    final item = speisequark().copyWith(nutrition: null);
    await openItemPage(tester, item);
    expect(find.text('Speisequark Magerstufe'), findsWidgets);
    expect(tableRows(tester), isEmpty);
    expect(_macros(tester), ['–', '–', '–']);
    expect(find.byKey(eatHeadKcalKey), findsNothing);
  });

  testWidgets('K127: diary Schnelleintrag "Kuchen", 300 kcal, no macros '
      'typed: "0 g" three times, as its table', (tester) async {
    phone(tester);
    await openEntry(tester, kuchen());
    expect(find.text('Kuchen'), findsWidgets);
    expect(_macros(tester), ['0 g', '0 g', '0 g']);
    expectMacrosFollowTable(tester);
    expect(textOf(tester, eatHeadKcalKey), '300 kcal');
  });

  testWidgets('K127: Kombinieren: a food without a protein value in the '
      'meal: Eiweiß "–", the other two follow the meal table', (tester) async {
    phone(tester);
    await openKombinieren(tester, mealFood('gouda', 'Gouda', protein: 25), [
      mealFood('brot', 'Brot', protein: null),
    ]);
    expect(find.text('Gouda'), findsWidgets);
    expect(headMacro(tester, 'protein').value, '–');
    expectMacrosFollowTable(tester);
    expectKcalFollowTable(tester);
  });

  testWidgets('K127: Kombinieren, the four foods of board Z1: "470 kcal", '
      'as its table', (tester) async {
    phone(tester);
    await openKombinieren(
      tester,
      mealFood('bohnen', 'Kidneybohnen', kcal: 105),
      [
        mealFood('mais', 'Mais', kcal: 80.7143),
        mealFood('tomaten', 'Tomaten, gehackt', kcal: 20),
        mealFood('zwiebel', 'Zwiebel', kcal: 27.7778),
      ],
    );
    expect(find.text('Kidneybohnen'), findsWidgets);
    await setRowAmount(tester, 'bohnen', '240');
    await setRowAmount(tester, 'mais', '140');
    await setRowAmount(tester, 'tomaten', '400');
    await setRowAmount(tester, 'zwiebel', '90');
    expect(textOf(tester, eatHeadKcalKey), '470 kcal');
    expectKcalFollowTable(tester);
  });

  testWidgets('K127: a picture without kcal strip when the food has no table '
      'row for energy: the picture takes the strips room, 112 x 116', (
    tester,
  ) async {
    phone(tester);
    await openItemPage(tester, speisequark().copyWith(nutrition: null));
    expect(find.byKey(eatHeadKcalKey), findsNothing);
    final image = tester.getRect(find.byKey(eatHeadImageKey));
    expect(image.width, closeTo(112, 1));
    expect(image.height, closeTo(116, 1));
  });

  testWidgets('K127: the head macros follow a pick of a portion', (
    tester,
  ) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    await openPortionList(tester);
    await pickPortion(tester, 'Gramm');
    expect(find.text('Speisequark Magerstufe'), findsWidgets);
    expectMacrosFollowTable(tester, reason: 'after picking "Gramm"');
  });

  testWidgets('K127: the head macros and the table follow each other on the '
      'diary entry and plan pages', (tester) async {
    phone(tester);
    await openEntry(tester, haferflocken());
    expect(find.text('Haferflocken'), findsWidgets);
    expectMacrosFollowTable(tester);
    expectKcalFollowTable(tester);
  });
}
