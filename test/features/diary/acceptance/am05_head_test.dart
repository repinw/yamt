import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Key;
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/item_icon_finders.dart' show entryWithIcon;
import '../../inventory/acceptance/eat_head_handles.dart';
import '../../inventory/acceptance/eat_head_pages.dart' show phone;
import '../../inventory/acceptance/eat_list_fixtures.dart';
import 'am_harness.dart';

// Source: AM5 in lib/features/diary/CRITERIA.md (rewritten 2026-12-24, "wir
// nehmen kopf 1."): the top of the diary entry page and the plan page is the
// shared head of inventory K125 to K133. Haferflocken: 60 g, per 100 g 7 g
// Fett, 58,7 g Kohlenhydrate, 13,5 g Eiweiß, by Kölln, with a product photo.

CalorieEntry _hafer({bool plan = false}) =>
    (plan ? plannedHaferflocken() : haferflocken()).copyWith(
      per100Carbs: 58.7,
      // The stored total of 60 g follows the new value (60 x 58,7 / 100).
      totalCarbs: 35.22,
      imageUrl: 'https://example.invalid/hafer.jpg',
    );

List<String> _macros(WidgetTester tester) => [
  for (final macro in macroWords.keys) headMacro(tester, macro).value,
];

CalorieEntry _combined(String name, List<CalorieEntryBundleComponent> parts) =>
    CalorieEntry.bundle(
      id: entryId,
      userId: 'user-1',
      name: name,
      mealType: MealType.lunch,
      totalKcal: 200,
      totalProtein: 12,
      totalCarbs: 30,
      totalFat: 4,
      bundleSourcePreparedMealId: 'combined',
      bundleConsumedPortions: 1,
      bundleTotalPortions: 1,
      bundleComponents: parts,
      loggedAt: DateTime(2026, 12, 12, 12),
      createdAt: DateTime(2026, 12, 12, 12),
      updatedAt: DateTime(2026, 12, 12, 12),
    );

CalorieEntryBundleComponent _part(String name) => CalorieEntryBundleComponent(
  name: name,
  amountLabel: '100 g',
  totalKcal: 100,
  totalProtein: 6,
  totalCarbs: 15,
  totalFat: 2,
);

void main() {
  setUpAll(loadAppFonts);

  group('AM5: the top of the diary pages follows the shared head', () {
    testWidgets('AM5: Haferflocken: the top row (close, "Heute" above '
        '"Frühstück", "Verschieben", "Planen"), below it the photo on the '
        'left, right of it the name and "Kölln"', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openEntry(tester, _hafer());
      expect(find.text('Haferflocken'), findsWidgets);
      expectHead(tester, name: 'Haferflocken', line: 'Kölln');
      expectTopRowOrder(tester);
      expect(textsUnder(tester, whenText), ['Heute', 'Frühstück']);
      expect(find.text('Verschieben'), findsOneWidget);
      expect(find.text('Planen'), findsOneWidget);
      expect(find.byKey(eatPictureKindKey('photo')), findsOneWidget);
    });

    testWidgets('AM5: under them "Fett 4,2 g", "Kohlenhydrate 35,2 g", '
        '"Eiweiß 8,1 g"; after I tap the number and type 80 they read 5,6 g, '
        '47 g and 10,8 g', (tester) async {
      phone(tester);
      await openEntry(tester, _hafer());
      expect(find.text('Haferflocken'), findsWidgets);
      expect(_macros(tester), ['4,2 g', '35,2 g', '8,1 g']);
      expect(stripText(tester, eatHeadStrip), '223 kcal');
      expect(
        [for (final macro in macroWords.keys) headMacro(tester, macro).word],
        ['Fett', 'Kohlenhydrate', 'Eiweiß'],
      );
      expectMacrosFollowTable(tester);
      await tapNumber(tester);
      await typeNumber(tester, '80');
      expect(_macros(tester), ['5,6 g', '47 g', '10,8 g']);
      expect(stripText(tester, eatHeadStrip), '298 kcal');
      expectMacrosFollowTable(tester);
    });

    testWidgets('AM5: the table is always open; the head scrolls with the '
        'page, only the top row stays (inventory K128)', (tester) async {
      phone(tester);
      await openEntry(tester, _hafer());
      expect(find.text('Nährwerte'), findsOneWidget);
      await raiseKeyboard(tester);
      final topRow = tester.getRect(find.byKey(eatHeadTopRowKey));
      final picture = headPictureRect(tester);
      final macros = tester.getRect(find.byKey(eatHeadMacrosKey));
      final table = tester.getTopLeft(find.text('Nährwerte')).dy;
      await scrollPart(tester, 120);
      expect(pageScrolled(tester), greaterThan(20), reason: 'it moved');
      final moved = table - tester.getTopLeft(find.text('Nährwerte')).dy;
      expect(
        picture.top - headPictureRect(tester).top,
        closeTo(moved, 1),
        reason: 'the picture moves with the table',
      );
      expect(
        macros.top - tester.getRect(find.byKey(eatHeadMacrosKey)).top,
        closeTo(moved, 1),
        reason: 'the macros move with the table',
      );
      expect(tester.getRect(find.byKey(eatHeadTopRowKey)), topRow);
    });

    testWidgets('AM5: I tap the number and the keyboard opens: the page '
        'shows the kcal and the macros above the dock (inventory K150)', (
      tester,
    ) async {
      phone(tester);
      await openEntry(tester, _hafer());
      expect(find.text('Haferflocken'), findsWidgets);
      await closeAndLowerKeyboard(tester);
      await scrollPart(tester, 120);
      await tapAndRaise(tester, find.byKey(eatDockNumberKey));
      expect(keyboardOpen(tester), isTrue);
      expectKcalAndMacrosInSight(tester, reason: 'on the entry page');
    });

    testWidgets('AM5: the same holds on the plan page', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openPlan(tester, _hafer(plan: true));
      expect(find.text('Haferflocken'), findsWidgets);
      expectHead(tester, name: 'Haferflocken', line: 'Kölln');
      expect(_macros(tester), ['4,2 g', '35,2 g', '8,1 g']);
      expectMacrosFollowTable(tester);
      // The plan page keeps the pill.
      expect(
        textOf(tester, const Key('eat_page_when_button')),
        endsWith(' · Frühstück'),
      );
      expect(find.text('Verschieben'), findsNothing);
    });
  });

  group('AM5: the picture and the macros per entry', () {
    testWidgets('AM5: "Banane" from the search, no photo: the drawn banana '
        'on a tile; the macros are those of the number', (tester) async {
      phone(tester);
      await openEntry(
        tester,
        entryWithIcon(plainEntry('Banane', amount: 120), 'banane'),
      );
      expect(find.text('Banane'), findsWidgets);
      expect(find.byKey(eatPictureKindKey('icon')), findsOneWidget);
      expectMacrosFollowTable(tester);
    });

    testWidgets('AM5: Schnelleintrag "Kuchen", 300 kcal, no macros typed: '
        '"K" on a tile, "0 g" three times', (tester) async {
      phone(tester);
      await openEntry(tester, kuchen());
      expect(find.text('Kuchen'), findsWidgets);
      expect(find.byKey(eatPictureKindKey('letter')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(eatHeadPictureKey),
          matching: find.text('K'),
        ),
        findsOneWidget,
      );
      expect(_macros(tester), ['0 g', '0 g', '0 g']);
      expect(stripText(tester, eatHeadStrip), '300 kcal');
    });

    testWidgets('AM5: portions of a cooked meal of four foods, no photo of '
        "its own: the four foods, 2 x 2; the macros are the entry's total", (
      tester,
    ) async {
      phone(tester);
      mockImageCache(tester);
      await openEntry(
        tester,
        chiliEntry(at: DateTime(2026, 12, 12, 12)),
        meals: [chiliOf()],
      );
      expect(find.text('Chili sin Carne'), findsWidgets);
      for (var i = 0; i < 4; i++) {
        expect(find.byKey(eatHeadTileKey(i)), findsOneWidget);
      }
      expect(find.byKey(eatHeadTileKey(4)), findsNothing);
      expectMacrosFollowTable(tester);
    });

    testWidgets('AM5: a combined meal of "Skyr Natur" and "Banane": the two '
        'foods side by side', (tester) async {
      phone(tester);
      await openEntry(
        tester,
        _combined('Skyr Natur + Banane', [
          _part('Skyr Natur'),
          _part('Banane'),
        ]),
      );
      expect(find.text('Skyr Natur + Banane'), findsWidgets);
      final a = tester.getRect(find.byKey(eatHeadTileKey(0)));
      final b = tester.getRect(find.byKey(eatHeadTileKey(1)));
      expect(a.top, closeTo(b.top, 1));
      expect(b.left, greaterThan(a.right));
      expect(find.byKey(eatHeadTileKey(2)), findsNothing);
      expectMacrosFollowTable(tester);
    });

    testWidgets('AM5: the plan page of portions of the cooked meal shows the '
        'four foods too', (tester) async {
      phone(tester);
      mockImageCache(tester);
      await openPlan(
        tester,
        chiliEntry(at: DateTime(2026, 12, 13, 12)),
        meals: [chiliOf()],
      );
      expect(find.text('Chili sin Carne'), findsWidgets);
      expect(find.byKey(eatHeadTileKey(3)), findsOneWidget);
      expectMacrosFollowTable(tester);
    });
  });
}
