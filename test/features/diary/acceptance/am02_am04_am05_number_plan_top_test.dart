import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_bundle_component.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_portions_row.dart';

import 'am_harness.dart';

// Sources: AM2 and AM4 in lib/features/diary/CRITERIA.md, section
// "Essen-Seite aus dem Tagebuch" (#1062).

/// What one portion of Chili sin Carne holds, as a diary entry keeps it.
const _chiliParts = [
  CalorieEntryBundleComponent(
    name: 'Kidneybohnen',
    amountLabel: '150 g',
    totalKcal: 250,
    totalProtein: 16,
    totalCarbs: 25,
    totalFat: 2,
  ),
  CalorieEntryBundleComponent(
    name: 'Mais',
    amountLabel: '100 g',
    totalKcal: 100,
    totalProtein: 3,
    totalCarbs: 10,
    totalFat: 1,
  ),
  CalorieEntryBundleComponent(
    name: 'Tomaten',
    amountLabel: '130 g',
    totalKcal: 110,
    totalProtein: 11,
    totalCarbs: 5,
    totalFat: 10,
  ),
];

void main() {
  group('AM2: what the number and the portion list show on a diary entry', () {
    testWidgets('AM2: counted as 2x "Brotscheibe" of 40 g: number 2, field '
        '"Brotscheibe (40 g)", list Gramm, Brotscheibe 40 g, + Neue Portion', (
      tester,
    ) async {
      await openEntry(
        tester,
        haferflocken(
          name: 'Brot',
          amount: 80,
          portionAmount: 40,
          portionLabel: 'Brotscheibe',
        ),
      );
      expectDock(tester);
      expect(numberText(tester), '2');
      expect(portionFieldText(tester), 'Brotscheibe (40 g)');
      expect(await listOf(tester), [
        'Gramm',
        'Brotscheibe (40 g)',
        '+ Neue Portion',
      ]);
    });

    testWidgets('AM2: on the "Brotscheibe" entry I pick "Gramm": the number '
        'reads 80', (tester) async {
      await openEntry(
        tester,
        haferflocken(
          name: 'Brot',
          amount: 80,
          portionAmount: 40,
          portionLabel: 'Brotscheibe',
        ),
      );
      expectDock(tester);
      await openPortionList(tester);
      await pickPortion(tester, 'Gramm');
      expect(numberText(tester), '80');
      expect(portionFieldText(tester), 'Gramm');
    });

    testWidgets('AM2: Milch 200 ml from the Vorrat: number 200, field '
        '"Milliliter", the list is exactly "Milliliter" and "+ Neue Portion"', (
      tester,
    ) async {
      await openEntry(
        tester,
        plainEntry(
          'Milch',
          amount: 200,
          unit: ConsumedUnit.milliliters,
          itemId: 'milch',
        ),
        vorrat: [milch()],
      );
      expectDock(tester);
      expect(numberText(tester), '200');
      expect(portionFieldText(tester), 'Milliliter');
      expect(await listOf(tester), ['Milliliter', '+ Neue Portion']);
    });

    testWidgets('AM2: Eier, 2 Stück, no weight per piece known: number 2, '
        'field "Stück", the list is exactly "Stück", no "+ Neue Portion"', (
      tester,
    ) async {
      await openEntry(
        tester,
        // What the eat page stores for 2 Eier without a weight: 1 g per piece,
        // no values (see formatDiaryMealPortionLabel).
        plainEntry('Eier', amount: 2, per100Kcal: 0, itemId: 'eier').copyWith(
          per100Protein: 0,
          per100Carbs: 0,
          per100Fat: 0,
          portionAmount: 1.0,
          portionLabel: 'Stück',
        ),
        vorrat: [eier()],
      );
      expectDock(tester);
      expect(numberText(tester), '2');
      expect(portionFieldText(tester), 'Stück');
      expect(await listOf(tester), ['Stück']);
    });

    testWidgets('AM2: a KI estimate eaten into the diary, 350 g: number 350, '
        '"Gramm", the list is "Gramm" and "+ Neue Portion"', (tester) async {
      await openEntry(tester, plainEntry('Gulasch', amount: 350));
      expectDock(tester);
      expect(numberText(tester), '350');
      expect(portionFieldText(tester), 'Gramm');
      expect(await listOf(tester), ['Gramm', '+ Neue Portion']);
    });

    testWidgets('AM2: "Skyr Natur" 150 g from the Vorrat, Portion 150 g: '
        'number 150, "Gramm", the list has the portion of the item', (
      tester,
    ) async {
      await openEntry(
        tester,
        plainEntry('Skyr Natur', amount: 150, itemId: 'skyr'),
        vorrat: [skyr(left: 400)],
      );
      expectDock(tester);
      expect(numberText(tester), '150');
      expect(portionFieldText(tester), 'Gramm');
      expect(await listOf(tester), [
        'Gramm',
        'Portion (150 g)',
        '+ Neue Portion',
      ]);
    });

    testWidgets('AM2: a portion I named for the food shows on its diary '
        'entry, among the portions', (tester) async {
      final memory = EatMemory()
        ..seedOwn(
          'Haferflocken',
          brand: 'Kölln',
          label: 'Schüssel',
          weight: 40,
        );
      await openEntry(tester, haferflocken(), memory: memory);
      expectDock(tester);
      expect(await listOf(tester), [
        'Gramm',
        'Schüssel (40 g)',
        '+ Neue Portion',
      ]);
    });

    testWidgets('AM2: a portion I named for another food is not listed', (
      tester,
    ) async {
      final memory = EatMemory()
        ..seedOwn('Skyr Natur', label: 'Schüssel', weight: 40);
      await openEntry(tester, haferflocken(), memory: memory);
      expectDock(tester);
      expect(await listOf(tester), ['Gramm', '+ Neue Portion']);
    });

    testWidgets('AM2: Schnelleintrag "Kuchen": no number, no list, no '
        'keyboard', (tester) async {
      await openEntry(tester, kuchen());
      expect(find.byKey(eatDockNumberKey), findsNothing);
      expect(find.byKey(eatDockPortionFieldKey), findsNothing);
      expect(keyboardOpen(tester), isFalse);
    });

    testWidgets('AM2: portions of a cooked meal of the Vorrat: no number, no '
        'list, no keyboard', (tester) async {
      final at = DateTime(2026, 12, 12, 12);
      await openEntry(
        tester,
        CalorieEntry.bundle(
          id: entryId,
          userId: 'user-1',
          name: 'Chili sin Carne',
          mealType: MealType.lunch,
          totalKcal: 460,
          totalProtein: 30,
          totalCarbs: 40,
          totalFat: 13,
          bundleSourcePreparedMealId: 'chili',
          bundleConsumedPortions: 1,
          bundleTotalPortions: 3,
          bundleComponents: _chiliParts,
          loggedAt: at,
          createdAt: at,
          updatedAt: at,
        ),
      );
      expect(find.byKey(eatDockNumberKey), findsNothing);
      expect(find.byKey(eatDockPortionFieldKey), findsNothing);
      expect(keyboardOpen(tester), isFalse);
    });
  });

  group('AM4: the plan page', () {
    testWidgets('AM4: a plan of 2 portions Chili sin Carne (380 g each): the '
        'dock shows 2 with "Portion (380 g)", no row "Portionen − 2 +"', (
      tester,
    ) async {
      final at = DateTime(2026, 12, 13, 12);
      await openPlan(
        tester,
        CalorieEntry.bundle(
          id: entryId,
          userId: 'user-1',
          name: 'Chili sin Carne',
          mealType: MealType.lunch,
          totalKcal: 920,
          totalProtein: 60,
          totalCarbs: 80,
          totalFat: 26,
          bundleSourcePreparedMealId: 'chili',
          bundleConsumedPortions: 2,
          bundleTotalPortions: 3,
          bundleComponents: _chiliParts,
          loggedAt: at,
          createdAt: at,
          updatedAt: at,
        ),
        meals: [chili()],
      );
      expectDock(tester);
      expect(numberText(tester), '2');
      expect(portionFieldText(tester), 'Portion (380 g)');
      expect(find.text('Portionen'), findsNothing);
      expect(find.byKey(EatMealPortionsRow.increaseKey), findsNothing);
      expect(find.byKey(EatMealPortionsRow.decreaseKey), findsNothing);
      expect(find.byKey(eatDockBinKey), findsNothing);
      expect(await listOf(tester), isNot(contains('Anders teilen')));
    });

    testWidgets('AM4: a plan of a cooked meal holds whole portions only: 1,5 '
        'locks "Plan speichern", 2 unlocks it', (tester) async {
      final at = DateTime(2026, 12, 13, 12);
      await openPlan(
        tester,
        CalorieEntry.bundle(
          id: entryId,
          userId: 'user-1',
          name: 'Chili sin Carne',
          mealType: MealType.lunch,
          totalKcal: 920,
          totalProtein: 60,
          totalCarbs: 80,
          totalFat: 26,
          bundleSourcePreparedMealId: 'chili',
          bundleConsumedPortions: 1,
          bundleTotalPortions: 3,
          bundleComponents: _chiliParts,
          loggedAt: at,
          createdAt: at,
          updatedAt: at,
        ),
        meals: [chili()],
      );
      expectDock(tester);
      await tapNumber(tester);
      await typeNumber(tester, '1,5');
      expect(mainText(tester), contains('Plan speichern'));
      expect(mainEnabled(tester), isFalse, reason: '1,5 portions');
      await typeNumber(tester, '');
      await pressKeys(tester, ['delete', 'delete', 'delete', '2']);
      expect(numberText(tester), '2');
      expect(mainText(tester), contains('Plan speichern'));
      expect(mainEnabled(tester), isTrue, reason: '2 whole portions');
    });

    testWidgets('AM4: "Plan speichern" with 80 does not count as last time', (
      tester,
    ) async {
      final memory = EatMemory();
      await openPlan(tester, plannedHaferflocken(), memory: memory);
      expectDock(tester);
      await tapNumber(tester);
      await typeNumber(tester, '80');
      expect(mainText(tester), contains('Plan speichern'));
      await tapMain(tester);
      expect(memory.recorded, isEmpty, reason: 'a plan is not eaten');
      expect(memory.lastOf('Haferflocken', brand: 'Kölln'), isNull);
    });

    testWidgets('AM4: "Wie geplant gegessen" of a plan for today counts as '
        'last time: 60 g', (tester) async {
      final memory = EatMemory();
      await openPlan(tester, plannedTodayHaferflocken(), memory: memory);
      expectDock(tester);
      expect(mainText(tester), contains('Wie geplant gegessen'));
      await tapMain(tester);
      final last = memory.lastOf('Haferflocken', brand: 'Kölln');
      expect(last?.amount, 60);
      expect(last?.unit, ConsumedUnit.grams);
    });

    testWidgets('AM4: a plan of Haferflocken 60 g for tomorrow: the dock shows '
        '60, Gramm and "Wie geplant gegessen"; after 80 "Plan speichern"', (
      tester,
    ) async {
      await openPlan(tester, plannedHaferflocken());
      expectDock(tester);
      expect(numberText(tester), '60');
      expect(portionFieldText(tester), 'Gramm');
      expect(mainText(tester), contains('Wie geplant gegessen'));

      await tapNumber(tester);
      await typeNumber(tester, '80');
      expect(mainText(tester), contains('Plan speichern'));
    });

    testWidgets('AM4: no bin in the dock of the plan page, no "Anders teilen" '
        'in the list', (tester) async {
      await openPlan(tester, plannedHaferflocken());
      expectDock(tester);
      expect(find.byKey(eatDockBinKey), findsNothing);
      expect(await listOf(tester), isNot(contains('Anders teilen')));
    });

    testWidgets('AM4: "Auch planen für…" and "Aus Plan entfernen" stay under '
        'the table, not in the dock', (tester) async {
      await openPlan(tester, plannedHaferflocken());
      expectDock(tester);
      final dock = find.byKey(eatDockKey);
      for (final text in ['Auch planen für…', 'Aus Plan entfernen']) {
        expect(find.text(text), findsOneWidget, reason: text);
        expect(
          find.descendant(of: dock, matching: find.text(text)),
          findsNothing,
          reason: '$text is above the dock',
        );
      }
    });

    for (final (day, line) in [
      (DateTime(2026, 12, 13, 8), 'Geht erst am 13. Dez.'),
      // The row "2 January -> Geht erst am 2. Jan." is not driven: the plan
      // page of the harness opens only plans of the days it lists.
    ]) {
      testWidgets('K114: the plan of $day for a later day: the grey line '
          '"$line" stands in the dock above the locked main button '
          '"Wie geplant gegessen"; never "Ab dem geplanten Tag", never '
          '"morgen"', (tester) async {
        await openPlan(tester, haferflocken(at: day));
        expectDock(tester);
        final shown = find.text(line);
        expect(shown, findsOneWidget);
        expect(
          find.descendant(of: find.byKey(eatDockKey), matching: shown),
          findsOneWidget,
          reason: 'the line stands in the dock',
        );
        expect(
          tester.getBottomLeft(shown).dy,
          lessThanOrEqualTo(tester.getTopLeft(mainButton).dy + 1),
          reason: 'above the main button',
        );
        expect(mainText(tester), 'Wie geplant gegessen');
        expect(mainEnabled(tester), isFalse, reason: 'locked');
        expect(find.text('Ab dem geplanten Tag'), findsNothing);
        expect(find.textContaining('Geht erst morgen'), findsNothing);
      });
    }
  });

  // AM5 (rewritten 2026-12-24, head 1) moved to am05_head_test.dart.
}
