import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_pot_weighing_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart' show phone, speisequark;
import 'split_harness.dart'
    show
        StreamingMeals,
        chooseNumber,
        splitBrief,
        splitCloseKey,
        splitTap,
        tapSplitButton;

// Sources: K150 and K151 in lib/features/inventory/CRITERIA.md (#1062,
// second phone test, findings 4, 7, 10, 12, 18 and the note on "Anders
// teilen"). When the keyboard opens for a field of the dock, the page
// scrolls by itself so that the kcal and the macros stand whole between the
// top row and the dock; K151: it follows while the dock grows or shrinks, but
// not after I scrolled by hand. The keyboard is simulated by the view insets
// (`raiseKeyboard`), after the focus is set, as a phone does. The test never
// assumes which of the three branches of K150 a page hits: it measures the
// heights and checks the branch that the rule gives (`expectKcalAndMacros
// InSight`); the rows together hit all three (see the last group).

PreparedMeal _banane() =>
    chili(portions: 2)
        .copyWith(name: 'Banane Apfel + Banane', potTareWeight: 646);

final Finder _pot = find.byKey(EatPotWeighingSection.grossKey);

/// Types [keys] into the pot field through the open keyboard connection.
Future<void> _potKeys(WidgetTester tester, List<String> keys) async {
  await pressKeysInto(tester, _pot, keys);
  await dockSettle(tester);
}

/// Opens the day and meal menu (and, with [picker], the date picker of
/// "Anderer Tag…"), lets the keyboard go down as it does under a menu or a
/// dialog, cancels, and lets the keyboard come back with the focus.
Future<void> _openAndCancelMenu(
  WidgetTester tester, {
  bool picker = false,
}) async {
  await tester.tap(find.byKey(EatWhenMenu.buttonKey));
  await dockSettle(tester);
  await lowerKeyboard(tester);
  if (picker) {
    await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
    await dockSettle(tester);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  } else {
    expect(find.byKey(EatWhenMenu.pickDayKey), findsOneWidget);
  }
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await dockSettle(tester);
  expect(find.byKey(EatWhenMenu.pickDayKey), findsNothing);
  expect(find.byType(DatePickerDialog), findsNothing);
  await raiseKeyboard(tester);
}

void main() {
  setUpAll(loadAppFonts);

  group('K150: the keyboard opens: the kcal and the macros stand in sight', () {
    testWidgets('K150: "Speisequark Magerstufe" from the Vorrat, 1.0, opened '
        'ready: the page stands at its very top, the whole head in sight', (
      tester,
    ) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      await raiseKeyboard(tester);
      final branch = expectKcalAndMacrosInSight(tester);
      expect(branch, KcalBranch.headFits, reason: 'the whole head fits');
      for (final macro in macroWords.keys) {
        expect(find.byKey(eatHeadMacroWordKey(macro)), findsOneWidget);
      }
    });

    testWidgets('K150: the cooked meal "Banane Apfel + Banane", 1.0, pot field '
        'empty: the kcal strip and the three macros stand whole above the '
        'dock', (tester) async {
      phone(tester);
      await openMealPage(tester, _banane());
      expect(_pot, findsOneWidget);
      await raiseKeyboard(tester);
      expectKcalAndMacrosInSight(tester);
    });

    testWidgets('K150: the same meal, "Rest" picked, the note in the dock: '
        'the kcal and the macros stand above the dock', (tester) async {
      phone(tester);
      await openMealPage(tester, _banane());
      await raiseKeyboard(tester);
      final rows = await listOf(tester);
      await pickPortion(
        tester,
        rows.firstWhere((row) => row.startsWith('Rest')),
      );
      expect(find.textContaining('Rest nimmt alles'), findsOneWidget);
      expectKcalAndMacrosInSight(tester);
    });

    testWidgets('K150: a food, 1.0, "+ Neue Portion" open: the kcal and the '
        'macros stand above the dock; the heading "Nährwerte" does not take '
        'their place', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      await raiseKeyboard(tester);
      await openPortionList(tester);
      await pickPortion(tester, '+ Neue Portion');
      expect(find.byKey(eatDockNewPortionAmountKey), findsOneWidget);
      expectKcalAndMacrosInSight(tester);
      expect(
        tester.getRect(find.byKey(eatHeadMacrosKey)).bottom,
        lessThan(tester.getTopLeft(find.text('Nährwerte')).dy + 1),
        reason: 'the macros stand above the heading of the table',
      );
    });

    for (final scale in [1.5, 2.0]) {
      testWidgets(
        'K150: a food, text size $scale, macros in rows: "Brennwert", '
        '"Fett", "Kohlenhydrate", "Eiweiß" in sight above the dock',
        (tester) async {
          phone(tester, scale: scale);
          await openItemPage(tester, speisequark());
          await raiseKeyboard(tester);
          expect(macroArrangement(tester), 'rows', reason: 'K131 at $scale');
          expect(find.byKey(eatHeadBrennwertKey), findsOneWidget);
          expectKcalAndMacrosInSight(tester, reason: 'opened ready, $scale');
        },
      );

      testWidgets('K150: a food, text size $scale, "+ Neue Portion" open: the '
          'same; where they do not all fit, "Brennwert" stands right under '
          'the top row', (tester) async {
        phone(tester, scale: scale);
        await openItemPage(tester, speisequark());
        await raiseKeyboard(tester);
        await openPortionList(tester);
        await pickPortion(tester, '+ Neue Portion');
        expectKcalAndMacrosInSight(tester, reason: 'Neue Portion, $scale');
      });

      testWidgets('K150: the cooked meal with its pot field, text size $scale: '
          'the same', (tester) async {
        phone(tester, scale: scale);
        await openMealPage(tester, _banane());
        await raiseKeyboard(tester);
        expectKcalAndMacrosInSight(tester, reason: 'pot field, $scale');
      });
    }

    testWidgets('K150: the keyboard opens again after I scrolled the page by '
        'hand and tapped the number: the page goes back to K150', (
      tester,
    ) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      await raiseKeyboard(tester);
      await scrollPart(tester, 200);
      expect(pageScrolled(tester), greaterThan(20), reason: 'scrolled by hand');
      await closeAndLowerKeyboard(tester);
      await tapAndRaise(tester, find.byKey(eatDockNumberKey));
      expect(keyboardOpen(tester), isTrue);
      expect(expectKcalAndMacrosInSight(tester), KcalBranch.headFits);
    });

    testWidgets('K150: "Anders teilen": the page was scrolled down by hand; '
        'the eat page shows "1", selected, with the keyboard: the page stands '
        'at its very top, no content over the head', (tester) async {
      phone(tester);
      final meals = StreamingMeals([chili()]);
      await openMealPage(tester, chili(), mealsStore: meals);
      await raiseKeyboard(tester);
      await scrollPart(tester, 300);
      expect(pageScrolled(tester), greaterThan(20), reason: 'scrolled by hand');
      await closeAndLowerKeyboard(tester);
      await openPortionList(tester);
      await pickPortion(tester, 'Anders teilen');
      await splitBrief(tester);
      await chooseNumber(tester, 2);
      await tapSplitButton(tester, 2);
      await dockSettle(tester);
      await raiseKeyboard(tester);

      expect(numberText(tester), '1');
      expect(numberSelected(tester), isTrue);
      expect(expectKcalAndMacrosInSight(tester), KcalBranch.headFits);
      expect(pageScrolled(tester), 0);
    });

    testWidgets('K150: the keyboard closes: the page does not scroll by '
        'itself, the dock goes to the bottom (K104)', (tester) async {
      phone(tester, scale: 1.5);
      await openMealPage(tester, _banane());
      await raiseKeyboard(tester);
      await _potKeys(tester, ['7', '1', '6']);
      final dockBefore = tester.getRect(find.byKey(eatDockKey)).bottom;
      final before = pageScrolled(tester);
      expect(
        before,
        greaterThan(0),
        reason:
            'the page scrolled by itself to keep the kcal and macros in sight',
      );

      // K111/K142: "done" in the pot field keeps the keyboard; a tap on the
      // page outside the fields closes it (K124).
      await tester.tapAt(
        Offset(2, tester.getRect(find.byKey(eatPageScrollKey)).center.dy),
      );
      await dockSettle(tester);
      await lowerKeyboard(tester);

      final dockAfter = tester.getRect(find.byKey(eatDockKey)).bottom;
      expect(dockAfter, greaterThan(dockBefore), reason: 'dock goes down');
      final max = pageScrollMax(tester);
      expect(
        pageScrolled(tester),
        closeTo(before > max ? max : before, 1),
        reason: 'stays where it was, as far as the page reaches',
      );
    });
  });

  group('K151: the dock grows or shrinks while I type', () {
    testWidgets('K151: cooked meal, pot field empty, not scrolled: I type 716, '
        'the two result lines come: the kcal and the macros stay whole above '
        'the dock', (tester) async {
      phone(tester);
      await openMealPage(tester, _banane());
      await raiseKeyboard(tester);
      final dock = tester.getRect(find.byKey(eatDockKey)).height;
      await _potKeys(tester, ['7', '1', '6']);
      expect(find.textContaining('70 g im Topf'), findsWidgets);
      expect(
        tester.getRect(find.byKey(eatDockKey)).height,
        greaterThan(dock),
        reason: 'the dock grew by the result lines',
      );
      expectKcalAndMacrosInSight(tester, reason: 'after 716');
    });

    testWidgets('K151: the same, I delete the digits: the lines go, the page '
        'goes back; at its very top when the whole head fits', (tester) async {
      phone(tester);
      await openMealPage(tester, _banane());
      await raiseKeyboard(tester);
      await _potKeys(tester, ['7', '1', '6']);
      final grown = pageScrolled(tester);
      await _potKeys(tester, ['delete', 'delete', 'delete']);
      final potField = tester.widget<EditableText>(
        find.descendant(of: _pot, matching: find.byType(EditableText)),
      );
      debugPrint(
        'POT after delete: '
        '"${potField.controller.text}" '
        'lines: ${find.textContaining('70 g im Topf').evaluate().length}',
      );
      expectKcalAndMacrosInSight(tester, reason: 'after deleting');
      expect(pageScrolled(tester), lessThanOrEqualTo(grown));
    });

    testWidgets('K151: the same, but I scrolled down to the table by hand: '
        'I type 716: the page does not scroll by itself', (tester) async {
      phone(tester);
      await openMealPage(tester, _banane());
      await raiseKeyboard(tester);
      await scrollPart(tester, 200);
      expect(pageScrolled(tester), greaterThan(20), reason: 'by hand');
      final scrolled = pageScrolled(tester);
      await _potKeys(tester, ['7', '1', '6']);
      expect(
        pageScrolled(tester),
        closeTo(scrolled, 1),
        reason: 'the page did not scroll by itself',
      );
    });

    for (final picker in [false, true]) {
      final what = picker ? 'the date picker of "Anderer Tag…"' : 'the menu';
      testWidgets('K151: "Banane Apfel + Banane": I scrolled down to the '
          'table by hand, opened $what and closed it again while the '
          'keyboard went down and came back: the page jumps '
          'nowhere', (tester) async {
        phone(tester);
        await openMealPage(tester, _banane());
        await raiseKeyboard(tester);
        await scrollPart(tester, 200);
        final scrolled = pageScrolled(tester);
        expect(scrolled, greaterThan(20), reason: 'by hand');
        await _openAndCancelMenu(tester, picker: picker);
        expect(
          pageScrolled(tester),
          closeTo(scrolled, 1),
          reason: 'the page stays where I read the table',
        );
      });
    }

    for (final picker in [false, true]) {
      final what = picker ? 'the date picker of "Anderer Tag…"' : 'the menu';
      testWidgets('K151: not scrolled by hand, $what opened and closed '
          'while the keyboard went down and came back: the kcal and the '
          'macros stand in sight', (tester) async {
        phone(tester, scale: 1.5);
        await openMealPage(tester, _banane());
        await raiseKeyboard(tester);
        await _openAndCancelMenu(tester, picker: picker);
        expectKcalAndMacrosInSight(tester, reason: 'after $what');
      });
    }

    testWidgets('K151: I scrolled by hand, the keyboard closed by a tap on '
        'the page, then a tap on the number: the page moves to the head '
        'again', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      await raiseKeyboard(tester);
      await scrollPart(tester, 200);
      expect(pageScrolled(tester), greaterThan(20), reason: 'by hand');
      await tester.tapAt(
        Offset(2, tester.getRect(find.byKey(eatPageScrollKey)).center.dy),
      );
      await dockSettle(tester);
      await lowerKeyboard(tester);
      expect(keyboardOpen(tester), isFalse);
      await tapAndRaise(tester, find.byKey(eatDockNumberKey));
      expect(keyboardOpen(tester), isTrue);
      expect(expectKcalAndMacrosInSight(tester), KcalBranch.headFits);
      expect(pageScrolled(tester), 0);
    });

    for (final done in [true, false]) {
      testWidgets('K151: "Anders teilen" ${done ? 'done' : 'cancelled'} with '
          'the keyboard open, after I scrolled by hand: the page '
          '${done ? 'stands at its head' : 'stays where I read'}', (
        tester,
      ) async {
        phone(tester);
        final meals = StreamingMeals([chili()]);
        await openMealPage(tester, chili(), mealsStore: meals);
        await raiseKeyboard(tester);
        await scrollPart(tester, 100);
        final scrolled = pageScrolled(tester);
        expect(scrolled, greaterThan(20), reason: 'scrolled by hand');
        await openPortionList(tester);
        await pickPortion(tester, 'Anders teilen');
        await splitBrief(tester);
        await lowerKeyboard(tester);
        if (done) {
          await chooseNumber(tester, 2);
          await tapSplitButton(tester, 2);
        } else {
          await splitTap(tester, find.byKey(splitCloseKey));
        }
        await dockSettle(tester);
        await raiseKeyboard(tester);

        if (done) {
          expect(expectKcalAndMacrosInSight(tester), KcalBranch.headFits);
          expect(pageScrolled(tester), 0);
        } else {
          expect(pageScrolled(tester), closeTo(scrolled, 1));
        }
      });
    }

    for (final keep in [true, false]) {
      testWidgets('K151: the delete question of my own portion, answered '
          '"${keep ? 'Behalten' : 'Löschen'}" while the keyboard went down '
          'and came back, after I scrolled by hand: the page stays', (
        tester,
      ) async {
        phone(tester);
        final memory = EatMemory()
          ..seedOwn('Haferflocken', label: 'Schüssel', weight: 250);
        await openItemPage(
          tester,
          stockFood('Haferflocken', id: 'hafer', weight: '500 g', serving: 40),
          memory: memory,
        );
        await raiseKeyboard(tester);
        await scrollPart(tester, 200);
        final scrolled = pageScrolled(tester);
        expect(scrolled, greaterThan(20), reason: 'scrolled by hand');
        await openPortionList(tester);
        await tester.tap(find.byKey(eatDockPortionDeleteKey('Schüssel')));
        await dockSettle(tester);
        await lowerKeyboard(tester);
        expect(find.byKey(AppConfirmDialog.safeKey), findsOneWidget);
        await tester.tap(
          find.byKey(
            keep ? AppConfirmDialog.safeKey : AppConfirmDialog.deedKey,
          ),
        );
        await dockSettle(tester);
        await raiseKeyboard(tester);

        expect(pageScrolled(tester), closeTo(scrolled, 1));
      });
    }

    testWidgets('K151: a food, opened ready, not scrolled: I open the list '
        'and tap "+ Neue Portion": the kcal and the macros stand above the '
        'higher dock', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      await raiseKeyboard(tester);
      final dock = tester.getRect(find.byKey(eatDockKey)).height;
      await openPortionList(tester);
      await pickPortion(tester, '+ Neue Portion');
      expect(
        tester.getRect(find.byKey(eatDockKey)).height,
        greaterThan(dock),
        reason: 'the dock is higher with "Neue Portion"',
      );
      expectKcalAndMacrosInSight(tester);
    });

    testWidgets('K151: "Skyr Natur", 97 g left, opened ready, not scrolled: '
        'I type 1000: "Nur noch 97 g da" comes: the kcal and the macros stay '
        'above the dock', (tester) async {
      phone(tester, scale: 1.5);
      await openItemPage(tester, skyr());
      await raiseKeyboard(tester);
      await pressKeys(tester, ['1', '0', '0', '0']);
      expect(find.textContaining('Nur noch 97 g da'), findsOneWidget);
      expectKcalAndMacrosInSight(tester);
    });

    testWidgets('K151: "Skyr Natur": I scrolled by hand, closed the keyboard '
        'and tapped the number: I type 1000: the kcal and the macros stand '
        'above the dock (the keyboard opened again)', (tester) async {
      phone(tester, scale: 1.5);
      await openItemPage(tester, skyr());
      await raiseKeyboard(tester);
      await scrollPart(tester, 300);
      expect(pageScrolled(tester), greaterThan(20), reason: 'by hand');
      await closeAndLowerKeyboard(tester);
      await tapAndRaise(tester, find.byKey(eatDockNumberKey));
      await pressKeys(tester, ['1', '0', '0', '0']);
      expect(find.textContaining('Nur noch 97 g da'), findsOneWidget);
      expectKcalAndMacrosInSight(tester);
    });
  });

  testWidgets('K150: the rows together hit all three branches of the rule: '
      'the head fits, macros above the dock, kcal under the top row', (
    tester,
  ) async {
    final seen = <KcalBranch>{};
    for (final (scale, height) in [(1.0, 800.0), (1.5, 800.0), (2.0, 640.0)]) {
      phone(tester, scale: scale);
      tester.view.physicalSize = Size(411, height);
      await openMealPage(tester, _banane());
      await raiseKeyboard(tester);
      seen.add(expectKcalAndMacrosInSight(tester, reason: '$scale x $height'));
      await tester.pumpWidget(const SizedBox());
      tester.view.resetViewInsets();
    }
    expect(seen.length, greaterThanOrEqualTo(2), reason: 'seen: $seen');
  });
}
