import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_pot_weighing_section.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart' show phone;

// Source: K142 and K143 in lib/features/inventory/CRITERIA.md (#1062,
// findings 26 and 27): "Chili sin Carne" weighed in its pot, empty pot 646 g,
// the field "Topf auf der Waage" open. While I type no error shows; it shows
// after the done key, after leaving the field or after three seconds without
// a key (changed 2026-12-25, finding 9: one second was too short). A weight not
// heavier than the pot is locked (main button and "Planen")
// before the error shows. "Planen" never vanishes while I type; the dock keeps
// its height. The field is a filled field with "g", the word is "Topf".

const _error = 'Nicht schwerer als der leere Topf';

PreparedMeal _pot() => chili(portions: 2).copyWith(potTareWeight: 646);

final Finder _pot646 = find.byKey(EatPotWeighingSection.grossKey);

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_pot646, text);
  await tester.pump(const Duration(milliseconds: 50));
}

void _expectPlan(WidgetTester tester) => expect(
  find.byKey(EatPagePlanButton.planKey),
  findsOneWidget,
  reason: '"Planen" stays in its place',
);

double _dockHeight(WidgetTester tester) =>
    tester.getSize(find.byKey(eatDockKey)).height;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K142: type 7, then 79: no error line, "Planen" and the main '
      'button stay, locked, the dock keeps its height', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    expect(_pot646, findsOneWidget);
    final height = _dockHeight(tester);
    for (final typed in ['7', '79']) {
      await _type(tester, typed);
      expect(find.text(_error), findsNothing, reason: 'while typing $typed');
      expect(mainEnabled(tester), isFalse, reason: 'locked at $typed');
      _expectPlan(tester);
      expect(_dockHeight(tester), height, reason: 'no growing at $typed');
    }
  });

  testWidgets('K142: type 7, 9, 1 (791): no error, the main button can be '
      'tapped', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    for (final typed in ['7', '79', '791']) {
      await _type(tester, typed);
    }
    expect(find.text(_error), findsNothing);
    expect(mainEnabled(tester), isTrue);
    _expectPlan(tester);
  });

  testWidgets("K142, F5: 500 and the keyboard's done key: the error shows, "
      'both stay locked', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    expect(find.text(_error), findsNothing, reason: 'not yet');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    expect(mainEnabled(tester), isFalse);
    _expectPlan(tester);
  });

  testWidgets('K142: 500 and a tap on the number (leaving the field): the '
      'error shows', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    await tapNumber(tester);
    expect(find.text(_error), findsOneWidget);
    expect(mainEnabled(tester), isFalse);
  });

  testWidgets('K142: 500 and one second without a key: no error yet (changed '
      '2026-12-25); both stay locked; after three seconds the error shows', (
    tester,
  ) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.text(_error), findsNothing, reason: 'one second: not yet');
    expect(mainEnabled(tester), isFalse);
    _expectPlan(tester);
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(_error), findsOneWidget, reason: 'three seconds');
    expect(mainEnabled(tester), isFalse);
    _expectPlan(tester);
  });

  testWidgets('K142: 7, 1, two seconds, then 6 (716): no error shows between '
      'the digits, then the main button can be tapped', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await pressKeysInto(tester, _pot646, ['7', '1']);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(_error), findsNothing, reason: 'two seconds at 71');
    await pressKeysInto(tester, _pot646, ['6']);
    await dockSettle(tester);
    expect(fieldText(tester, _pot646), '716', reason: 'the keys arrived');
    expect(find.text(_error), findsNothing);
    expect(mainEnabled(tester), isTrue);
  });

  testWidgets('K142: after the error: 8, 0, 0 stay red until the weight is '
      'heavier than 646 g; at 800 it is gone and both can be tapped', (
    tester,
  ) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    await _type(tester, '8');
    expect(find.text(_error), findsOneWidget, reason: 'stays at 8');
    expect(mainEnabled(tester), isFalse);
    await _type(tester, '80');
    expect(find.text(_error), findsOneWidget, reason: 'stays at 80');
    await _type(tester, '800');
    expect(find.text(_error), findsNothing, reason: 'gone at 800');
    expect(mainEnabled(tester), isTrue);
  });

  testWidgets('K143: the field is a filled field with "g" after the number, '
      'also when empty; the page says "Topf", never "Behälter"', (
    tester,
  ) async {
    phone(tester);
    await openMealPage(tester, _pot());
    final field = tester.widget<TextField>(_pot646);
    expect(field.decoration?.filled, isTrue, reason: 'a filled field (K119)');
    expect(
      find.descendant(of: _pot646, matching: find.text('g')),
      findsOneWidget,
      reason: '"g" stands there also when the field is empty',
    );
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    expect(find.textContaining('Behälter'), findsNothing);
  });

  testWidgets('K111: after the weighing the hint reads "Dann die Waage auf 0 '
      'stellen und die genommenen Gramm eintragen."', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    await _type(tester, '1180');
    await dockSettle(tester);
    expect(
      find.text(
        'Dann die Waage auf 0 stellen und die genommenen Gramm eintragen.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Tara'), findsNothing);
  });

  testWidgets('K142: the reminder stays above the field, the error line '
      'stands under the field and the dock grows by that line', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    final reminder = find.byKey(EatPotWeighingSection.reminderKey);
    expect(reminder, findsOneWidget, reason: 'the reminder stands first');
    expect(
      find.textContaining(
        'Seit dem letzten Wiegen kann Wasser verdunstet sein.',
      ),
      findsOneWidget,
    );
    final height = _dockHeight(tester);
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    expect(reminder, findsOneWidget, reason: 'the reminder stays');
    final field = tester.getRect(_pot646);
    expect(
      tester.getRect(reminder).bottom,
      lessThanOrEqualTo(field.top + 1),
      reason: 'the reminder stands above the field',
    );
    expect(
      tester.getRect(find.text(_error)).top,
      greaterThanOrEqualTo(field.bottom - 1),
      reason: 'the error line stands under the field',
    );
    expect(
      _dockHeight(tester),
      greaterThan(height),
      reason: 'the dock grows by the error line',
    );
    final red = Theme.of(tester.element(_pot646)).colorScheme.error;
    expect(tester.widget<Text>(find.text(_error)).style?.color, red);
    final drawn = tester
        .widget<InputDecorator>(
          find.descendant(of: _pot646, matching: find.byType(InputDecorator)),
        )
        .decoration;
    expect(drawn.enabledBorder?.borderSide.color, red, reason: 'a red line');
  });

  testWidgets('K142: 384 x 832, keyboard open, the error shows: the kcal and '
      '"Fett", "Kohlenhydrate", "Eiweiß" stay in sight above the dock, the '
      'table does not cover them (K150, K151)', (tester) async {
    phone(tester, width: 384);
    tester.view.physicalSize = const Size(384, 832);
    await openMealPage(tester, _pot());
    await raiseKeyboard(tester);
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    await raiseKeyboard(tester);
    expect(find.text(_error), findsOneWidget);
    expectKcalAndMacrosInSight(tester, reason: 'with the error line');
    for (final macro in macroWords.keys) {
      final rect = tester.getRect(find.byKey(eatHeadMacroWordKey(macro)));
      for (final table in find.byType(EatLabelTable).evaluate()) {
        final tableRect = tester.getRect(find.byWidget(table.widget));
        expect(
          rect.overlaps(tableRect),
          isFalse,
          reason: 'the table $tableRect does not cover the word of $macro',
        );
      }
    }
  });

  testWidgets('K142: after the error I empty the field: the error is gone, '
      'the page is as before the weighing, the main button and "Planen" can '
      'be tapped as with an empty field', (tester) async {
    phone(tester);
    await openMealPage(tester, _pot());
    bool planEnabled() =>
        tester
            .widget<FilledButton>(find.byKey(EatPagePlanButton.planKey))
            .onPressed !=
        null;
    final mainBefore = mainEnabled(tester);
    final planBefore = planEnabled();
    final heightBefore = _dockHeight(tester);
    await _type(tester, '500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await dockSettle(tester);
    expect(find.text(_error), findsOneWidget);
    expect(mainEnabled(tester), isFalse);

    await _type(tester, '');
    await dockSettle(tester);

    expect(find.text(_error), findsNothing, reason: 'the error is gone');
    expect(
      mainEnabled(tester),
      mainBefore,
      reason: 'the main button as with an empty field',
    );
    _expectPlan(tester);
    expect(planEnabled(), planBefore, reason: '"Planen" as before');
    expect(_dockHeight(tester), heightBefore, reason: 'as before weighing');
  });

  group('K142/K111: the keyboard while I type the pot weight (changed '
      '2026-12-25, finding 8)', () {
    for (final raised in [false, true]) {
      final withInsets = raised ? ', keyboard insets raised' : '';
      void expectPotKeeps(WidgetTester tester, String when) {
        expect(keyboardOpen(tester), isTrue, reason: 'keyboard open $when');
        expect(
          fieldHasFocus(tester, _pot646),
          isTrue,
          reason: 'the pot field keeps the focus $when',
        );
        expect(numberHasFocus(tester), isFalse, reason: 'not the number $when');
      }

      testWidgets('K142: 7, 1, 6 (716), the weight becomes valid: the keyboard '
          'stays open with the pot field$withInsets', (tester) async {
        phone(tester);
        await openMealPage(tester, _pot());
        if (raised) await raiseKeyboard(tester);
        expectPotKeeps(tester, 'at the start');
        await pressKeysInto(tester, _pot646, [
          '7',
          '1',
          '6',
        ], after: (key) => expectPotKeeps(tester, 'after $key'));
        expect(fieldText(tester, _pot646), '716', reason: 'all keys arrived');
        await dockSettle(tester);
        expectPotKeeps(tester, 'after the weight is valid');
        expect(fieldText(tester, _pot646), '716');
      });

      testWidgets('K142: 5, 0, 0, the error line shows, I delete and type 7, '
          '1, wait, 6: the keyboard stays open with the pot field the whole '
          'time, also when the error line goes$withInsets', (tester) async {
        phone(tester);
        await openMealPage(tester, _pot());
        if (raised) await raiseKeyboard(tester);
        await pressKeysInto(tester, _pot646, ['5', '0', '0']);
        await tester.pump(const Duration(milliseconds: 3200));
        expect(find.text(_error), findsOneWidget, reason: 'the error shows');
        expectPotKeeps(tester, 'with the error line');
        await pressKeysInto(tester, _pot646, [
          'delete',
          'delete',
          'delete',
          '7',
          '1',
        ], after: (key) => expectPotKeeps(tester, 'after $key'));
        await tester.pump(const Duration(seconds: 2));
        expectPotKeeps(tester, 'in the pause');
        await pressKeysInto(tester, _pot646, [
          '6',
        ], after: (key) => expectPotKeeps(tester, 'after $key'));
        await dockSettle(tester);
        expect(find.text(_error), findsNothing, reason: 'the error went');
        expect(fieldText(tester, _pot646), '716', reason: 'all keys arrived');
        expectPotKeeps(tester, 'after the error went');
      });
    }

    for (final action in [TextInputAction.next, TextInputAction.done]) {
      testWidgets("K111: the keyboard's ${action.name} key in the pot field "
          'moves the keyboard to the number', (tester) async {
        phone(tester);
        await openMealPage(tester, _pot());
        await _type(tester, '800');
        await tester.testTextInput.receiveAction(action);
        await dockSettle(tester);
        expect(numberHasFocus(tester), isTrue, reason: 'the number has it');
        expect(keyboardOpen(tester), isTrue);
      });
    }
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('K143: the "g" stands at the same height in the empty and the '
        'filled field, centred in it, at text size $scale', (tester) async {
      phone(tester, scale: scale);
      await openMealPage(tester, _pot());
      Rect gRect() => tester.getRect(
        find.descendant(of: _pot646, matching: find.text('g')),
      );
      final empty = gRect();
      final emptyField = tester.getRect(_pot646);
      final emptyDigits = tester.getRect(
        find.descendant(of: _pot646, matching: find.byType(EditableText)),
      );
      await pressKeysInto(tester, _pot646, ['7', '1', '6']);
      await dockSettle(tester);
      final filled = gRect();
      final filledField = tester.getRect(_pot646);
      expect(
        (empty.center.dy - emptyDigits.center.dy).abs(),
        lessThan(3),
        reason: 'the empty field: the "g" on the line of the (empty) digits',
      );
      expect(
        filled.center.dy - filledField.top,
        closeTo(empty.center.dy - emptyField.top, 0.5),
        reason: 'the "g" does not move when the first digit is typed',
      );
      final digits = find.descendant(
        of: _pot646,
        matching: find.byType(EditableText),
      );
      expect(
        (filled.center.dy - tester.getRect(digits).center.dy).abs(),
        lessThan(3),
        reason: 'the "g" stands on the line of the digits',
      );
    });
  }

  // A tap into the filled pot field selects its whole number (K142, finding
  // 11: new digits landed in the middle, "71616"); the table of K142:
  // "716" then 8, 0, 0 gives 800; "716" then delete gives an empty field.
  for (final (keys, after) in <(List<String>, String)>[
    (['8', '0', '0'], '800'),
    (['delete'], ''),
  ]) {
    testWidgets('K142: "716" in the pot field, I leave it and tap into it: '
        'the whole number is selected; keys $keys give "$after"', (
      tester,
    ) async {
      phone(tester);
      await openMealPage(tester, _pot());
      await _type(tester, '716');
      await tapNumber(tester);
      await tester.tap(_pot646);
      await dockSettle(tester);

      final editable = tester.widget<EditableText>(
        find.descendant(of: _pot646, matching: find.byType(EditableText)),
      );
      expect(editable.focusNode.hasFocus, isTrue, reason: 'the field has it');
      expect(editable.controller.text, '716');
      expect(
        editable.controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 3),
        reason: 'the whole number is selected',
      );

      // A key replaces the selection, as a keyboard does.
      var text = '716';
      var selection = editable.controller.selection;
      for (final key in keys) {
        if (key == 'delete') {
          text = selection.isCollapsed
              ? text.substring(0, text.isEmpty ? 0 : text.length - 1)
              : selection.textBefore(text) + selection.textAfter(text);
          selection = TextSelection.collapsed(
            offset: selection.isCollapsed ? text.length : selection.start,
          );
        } else {
          text = selection.textBefore(text) + key + selection.textAfter(text);
          selection = TextSelection.collapsed(
            offset: selection.start + key.length,
          );
        }
        tester.testTextInput.updateEditingValue(
          TextEditingValue(text: text, selection: selection),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await dockSettle(tester);
      expect(fieldText(tester, _pot646), after);
    });
  }
}
