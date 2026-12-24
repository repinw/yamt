import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_entry_delete_dialogs.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import '../../inventory/acceptance/eat_dock_handles.dart';
import 'am06_harness.dart';

// Sources: AM6 and AM2 ("no limit") in lib/features/diary/CRITERIA.md, section
// "Essen-Seite aus dem Tagebuch" (#1062), the rows of D2 that name food made
// only to be eaten, and inventory K109 (the new row).
//
// The entry in every test of the first groups comes out of the REAL eat of the
// product search hub, never from a hand-built CalorieEntry: the phone test of
// 2026-12-24 showed the stock question and a Vorrat row "Banane, 30 g" for an
// entry that a hand-built entry (no Vorrat item) cannot reproduce.

const _stockQuestion =
    'Möchtest du das Nahrungsmittel wieder in den Vorrat '
    'zurücklegen?';
const _exhausted =
    'Menge geändert. Dein Vorrat hat nicht gereicht und ist jetzt leer.';

/// The ways a food is eaten straight into the diary without a rest kept. They
/// all run through the one completion of the product search hub and differ
/// in the item the editor hands over (as in K6 of the inventory criteria).
final _ways = <(String, InventoryItem Function())>[
  (
    'brand "Banane" from the search',
    () => foundFood('Banane').copyWith(brand: 'Chiquita'),
  ),
  ('generic food "Apfel" from the search', () => foundFood('Apfel')),
  (
    'a product after a barcode scan, not in the Vorrat',
    () => foundFood('Joghurt').copyWith(barcode: '4006381333931'),
  ),
  ('a KI estimate by text or photo', () => foundFood('Lasagne')),
];

/// Eats [food] ([grams] g, no rest kept) through the hub and opens the
/// details page of the stored entry. Returns the app and what the Vorrat
/// held right after the eat.
Future<(DirectDiaryEatApp, List<VorratRow>)> _eatAndOpen(
  WidgetTester tester,
  InventoryItem food, {
  int grams = 130,
}) async {
  final app = await pumpRealEat(tester);
  await eatStraightIntoDiary(tester, eatNowResult(food, grams));
  expect(app.diary.entries, hasLength(1), reason: 'the real eat saved it');
  final after = await vorratRows(app);
  await openDetailsOf(tester, app, storedEntry(app).id);
  return (app, after);
}

void main() {
  for (final (way, food) in _ways) {
    group('AM6: $way, eaten with no rest kept', () {
      testWidgets('AM6: 130 g changed to 100 g: saved, nothing goes into the '
          'Vorrat, "Eintrag aktualisiert"', (tester) async {
        final (app, after) = await _eatAndOpen(tester, food());
        final name = storedEntry(app).name;

        await changeAmountTo(tester, '100');

        expect(storedEntry(app).consumedAmount, 100);
        expect(
          await stockOf(app, name),
          isEmpty,
          reason: 'no "$name" with stock lands in the Vorrat',
        );
        expect(await vorratRows(app), after, reason: 'the Vorrat is unchanged');
        expect(find.text('Eintrag aktualisiert'), findsWidgets);
      });

      testWidgets('AM6: 130 g changed to 200 g: saved, nothing taken, no '
          '"Nur noch" line, no "nicht gereicht"', (tester) async {
        final (app, after) = await _eatAndOpen(tester, food());

        await dockEnterAmount(tester, '200');
        await settleDirectEat(tester);
        expect(find.textContaining('Nur noch '), findsNothing);
        expect(mainEnabled(tester), isTrue, reason: 'no limit (K109)');
        await tapDockMain(tester);

        expect(storedEntry(app).consumedAmount, 200);
        expect(await vorratRows(app), after, reason: 'the Vorrat is unchanged');
        expect(find.text(_exhausted), findsNothing);
        expect(find.text('Eintrag aktualisiert'), findsWidgets);
      });

      testWidgets('D2/AM6: "Eintrag entfernen" shows the confirm dialog with '
          'its name, never the stock question', (tester) async {
        final (app, after) = await _eatAndOpen(tester, food());
        final name = storedEntry(app).name;

        await tapBin(tester);

        expect(
          questionIsOpen(),
          isTrue,
          reason: 'the confirm dialog "$name entfernen?"',
        );
        expect(find.text('$name entfernen?'), findsWidgets);
        expect(find.text(_stockQuestion), findsNothing);
        expect(find.byKey(diaryEntryReturnToInventoryButtonKey), findsNothing);
        expect(find.text('In den Vorrat zurücklegen'), findsNothing);
        expect(app.diary.entries, hasLength(1), reason: 'nothing deleted yet');

        await tapDeed(tester, settle: false);
        await settleBriefly(tester);

        expect(app.diary.entries, isEmpty);
        expect(await vorratRows(app), after, reason: 'the Vorrat is unchanged');
        expect(find.text('Eintrag entfernt'), findsWidgets);
      });
    });
  }

  group('AM6: "Rückgängig"', () {
    final banane = () => foundFood('Banane').copyWith(brand: 'Chiquita');

    testWidgets('AM6: "Banane" 130 g changed to 100 g, then "Rückgängig": '
        '130 g again, no "Banane" in the Vorrat', (tester) async {
      final (app, after) = await _eatAndOpen(tester, banane());
      await changeAmountTo(tester, '100');
      expect(find.text('Rückgängig'), findsWidgets);

      await tester.tap(find.text('Rückgängig').last);
      await settleDirectEat(tester);

      expect(storedEntry(app).consumedAmount, 130);
      expect(await stockOf(app, 'Banane'), isEmpty);
      expect(await vorratRows(app), after);
    });

    testWidgets('AM6: "Banane" 130 g changed to 200 g, then "Rückgängig": '
        '130 g again, no "Banane" in the Vorrat', (tester) async {
      final (app, after) = await _eatAndOpen(tester, banane());
      await dockEnterAmount(tester, '200');
      await settleDirectEat(tester);
      expect(find.textContaining('Nur noch '), findsNothing, reason: 'K109');
      await tapDockMain(tester);
      expect(storedEntry(app).consumedAmount, 200);
      expect(find.text('Rückgängig'), findsWidgets);

      await tester.tap(find.text('Rückgängig').last);
      await settleDirectEat(tester);

      expect(storedEntry(app).consumedAmount, 130);
      expect(await stockOf(app, 'Banane'), isEmpty);
      expect(await vorratRows(app), after);
    });

    testWidgets('AM6: "Banane" removed with the confirm dialog, then '
        '"Rückgängig": the entry is back with 130 g, no "Banane" in the '
        'Vorrat', (tester) async {
      final (app, after) = await _eatAndOpen(tester, banane());
      await tapBin(tester);
      expect(questionIsOpen(), isTrue, reason: 'the confirm dialog');
      await tapDeed(tester, settle: false);
      await settleBriefly(tester);
      expect(app.diary.entries, isEmpty);

      await tester.tap(find.text('Rückgängig').last);
      await settleDirectEat(tester);

      expect(app.diary.entries, hasLength(1));
      expect(storedEntry(app).consumedAmount, 130);
      expect(await stockOf(app, 'Banane'), isEmpty);
      expect(await vorratRows(app), after);
    });
  });

  group('AM2/K109: no limit for food made only to be eaten', () {
    testWidgets('AM2: "Banane" 130 g from the search takes 500 g without a '
        'line, the main button can be tapped', (tester) async {
      final (app, after) = await _eatAndOpen(
        tester,
        foundFood('Banane').copyWith(brand: 'Chiquita'),
      );

      await dockEnterAmount(tester, '500');
      await settleDirectEat(tester);

      expect(find.textContaining('Nur noch '), findsNothing);
      expect(mainEnabled(tester), isTrue);
      await tapDockMain(tester);
      expect(storedEntry(app).consumedAmount, 500);
      expect(await vorratRows(app), after);
    });
  });

  group('AM6: entries stored before 2026-12-24 follow the rule too', () {
    /// A row that the bug put into the Vorrat: "Banane", 30 g left, with the
    /// mark, and the entry of 130 g that names it (stored before the fix).
    Future<DirectDiaryEatApp> stored(WidgetTester tester) async {
      final row = foundFood('Banane').copyWith(
        id: 'old-banane',
        brand: 'Chiquita',
        initialAmount: 130,
        currentAmount: 30,
        weight: '130 g',
        neverStocked: true,
      );
      final at = DateTime.now();
      final entry = CalorieEntry.create(
        id: 'old-entry',
        userId: 'user-1',
        name: 'Banane',
        brand: 'Chiquita',
        mealType: MealType.lunch,
        consumedAmount: 130,
        consumedUnit: ConsumedUnit.grams,
        per100Kcal: 150,
        per100Protein: 8,
        per100Carbs: 15,
        per100Fat: 6,
        loggedAt: at,
        createdAt: at,
        updatedAt: at,
        sourceInventoryItemId: 'old-banane',
        sourceInventoryAmountToRestore: 130,
      );
      final app = await pumpRealEat(tester, items: [row], entries: [entry]);
      await openDetailsOf(tester, app, 'old-entry');
      return app;
    }

    testWidgets('AM6: stored entry of a marked item, 130 g changed to 100 g: '
        'the marked row gets nothing back', (tester) async {
      final app = await stored(tester);
      final before = await vorratRows(app);

      await changeAmountTo(tester, '100');

      expect(storedEntry(app).consumedAmount, 100);
      expect(await vorratRows(app), before);
      expect(find.text('Eintrag aktualisiert'), findsWidgets);
    });

    testWidgets('AM6: stored entry of a marked item, 130 g changed to 200 g: '
        'nothing taken from the 30 g, no "nicht gereicht"', (tester) async {
      final app = await stored(tester);
      final before = await vorratRows(app);

      await dockEnterAmount(tester, '200');
      await settleDirectEat(tester);
      expect(find.textContaining('Nur noch '), findsNothing);
      await tapDockMain(tester);

      expect(storedEntry(app).consumedAmount, 200);
      expect(await vorratRows(app), before);
      expect(find.text(_exhausted), findsNothing);
    });

    testWidgets('D2/AM6: stored entry of a marked item: "Eintrag entfernen" '
        'shows the confirm dialog, not the stock question', (tester) async {
      final app = await stored(tester);
      final before = await vorratRows(app);

      await tapBin(tester);

      expect(questionIsOpen(), isTrue);
      expect(find.text('Banane entfernen?'), findsWidgets);
      expect(find.text('In den Vorrat zurücklegen'), findsNothing);
      await tapDeed(tester);
      await settleDirectEat(tester);
      expect(app.diary.entries, isEmpty);
      expect(await vorratRows(app), before);
    });
  });

  group('AM6 counter-cases: food that really came from the Vorrat', () {
    InventoryItem pack() => foundFood('Magerquark').copyWith(
      id: 'quark',
      receiptId: 'receipt-1',
      weight: '500 g',
      initialAmount: 500,
      currentAmount: 500,
    );

    testWidgets('AM6: eaten from a Vorrat pack, 130 g changed to 100 g: the '
        '30 g go back to the pack', (tester) async {
      final app = await pumpRealEat(tester, items: [pack()]);
      await eatFromVorrat(tester, app, 'quark', 130);
      expect((await vorratRows(app)).single.amount, 370);
      await openDetailsOf(tester, app, storedEntry(app).id);

      await changeAmountTo(tester, '100');

      expect(storedEntry(app).consumedAmount, 100);
      expect((await vorratRows(app)).single.amount, 400);
    });

    testWidgets('AM6: eaten from a Vorrat pack, 130 g changed to 200 g: 70 g '
        'more are taken from the pack', (tester) async {
      final app = await pumpRealEat(tester, items: [pack()]);
      await eatFromVorrat(tester, app, 'quark', 130);
      await openDetailsOf(tester, app, storedEntry(app).id);

      await changeAmountTo(tester, '200');

      expect(storedEntry(app).consumedAmount, 200);
      expect((await vorratRows(app)).single.amount, 300);
    });

    testWidgets('D2/AM6: eaten from a Vorrat pack: "Eintrag entfernen" shows '
        'the stock question; "In den Vorrat zurücklegen" gives the 130 g '
        'back', (tester) async {
      final app = await pumpRealEat(tester, items: [pack()]);
      await eatFromVorrat(tester, app, 'quark', 130);
      await openDetailsOf(tester, app, storedEntry(app).id);

      await tapBin(tester);

      expect(questionIsOpen(), isFalse, reason: 'not the confirm dialog');
      expect(find.text(_stockQuestion), findsOneWidget);
      await tester.tap(find.byKey(diaryEntryReturnToInventoryButtonKey));
      await settleDirectEat(tester);
      expect(app.diary.entries, isEmpty);
      expect((await vorratRows(app)).single.amount, 500);
    });

    testWidgets('AM6: from the search with the rest kept (200 g rest in the '
        'Vorrat), 130 g changed to 100 g: 30 g go back to that rest', (
      tester,
    ) async {
      final app = await pumpRealEat(tester);
      final food = foundFood('Magerquark')
          .copyWith(weight: '330 g', initialAmount: 330, currentAmount: 330);
      await startEatingStraightIntoDiary(tester, eatNowResult(food, 130));
      await tester.tap(find.text('In den Vorrat'));
      await settleDirectEat(tester);
      expect((await stockOf(app, 'Magerquark')).map((row) => row.amount), [
        200,
      ], reason: 'the rest of 200 g lies in the Vorrat');
      await openDetailsOf(tester, app, storedEntry(app).id);

      await changeAmountTo(tester, '100');

      expect(storedEntry(app).consumedAmount, 100);
      expect((await stockOf(app, 'Magerquark')).map((row) => row.amount), [
        230,
      ]);
    });

    testWidgets('D2/AM6: from the search with the rest kept: "Eintrag '
        'entfernen" shows the stock question', (tester) async {
      final app = await pumpRealEat(tester);
      final food = foundFood('Magerquark')
          .copyWith(weight: '330 g', initialAmount: 330, currentAmount: 330);
      await startEatingStraightIntoDiary(tester, eatNowResult(food, 130));
      await tester.tap(find.text('In den Vorrat'));
      await settleDirectEat(tester);
      await openDetailsOf(tester, app, storedEntry(app).id);

      await tapBin(tester);

      expect(questionIsOpen(), isFalse);
      expect(find.text(_stockQuestion), findsOneWidget);
    });
  });

  group('AM6/D2: a combined meal of "Skyr Natur" (Vorrat) and "Banane" '
      '(search)', () {
    InventoryItem skyr() => foundFood('Skyr Natur').copyWith(
      id: 'skyr',
      receiptId: 'receipt-1',
      weight: '500 g',
      initialAmount: 500,
      currentAmount: 500,
    );

    Future<DirectDiaryEatApp> eatCombined(WidgetTester tester) async {
      final app = await pumpRealEat(tester, items: [skyr()]);
      await eatCombinedWithFoundFood(
        tester,
        app,
        'skyr',
        200,
        foundFood('Banane').copyWith(brand: 'Chiquita'),
        100,
      );
      expect(app.diary.entries, hasLength(1), reason: 'the meal is eaten');
      return app;
    }

    testWidgets('D2/AM6: "Eintrag entfernen" shows the stock question; '
        '"In den Vorrat zurücklegen" gives back only the Skyr, nothing of '
        '"Banane" lands in the Vorrat', (tester) async {
      final app = await eatCombined(tester);
      final bananeBefore = await stockOf(app, 'Banane');
      expect(bananeBefore, isEmpty);
      await openDetailsOf(tester, app, storedEntry(app).id);

      await tapBin(tester);

      expect(questionIsOpen(), isFalse, reason: 'not the confirm dialog');
      expect(find.byKey(diaryEntryReturnToInventoryButtonKey), findsOneWidget);
      await tester.tap(find.byKey(diaryEntryReturnToInventoryButtonKey));
      await settleDirectEat(tester);

      expect(app.diary.entries, isEmpty);
      expect((await stockOf(app, 'Skyr Natur')).map((row) => row.amount), [
        500,
      ], reason: 'the Skyr is back');
      expect(await stockOf(app, 'Banane'), isEmpty);
    });
  });
}
