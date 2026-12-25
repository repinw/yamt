import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../product_search_hub/acceptance/search_hub_scenario.dart'
    show searchTest;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart' show phone;

// Source: K124 in lib/features/inventory/CRITERIA.md (#1062; user 2026-12-24,
// "wenn man item öffnet soll man mit reinklicken auf die seite die tatstaur
// schließen können"), and K104 (the dock goes to the bottom when the keyboard
// closes). The diary pages (diary AM7) are tested in
// `test/features/diary/acceptance/am07_tap_closes_keyboard_test.dart`.

const _itemTable = Key('inventory_item_nutrition_table');
const _mealTable = Key('prepared_meal_nutrition_table');
const _inedibleToggle = Key('eat_item_action_inedible');
const _inedibleField = Key('inventory_item_inedible_amount_dialog_field');

/// Lets a keyboard of 250 logical pixels rise, as the phone does.
void _raiseKeyboard(WidgetTester tester) {
  tester.view.viewInsets = FakeViewPadding(
    bottom: 250 * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.resetViewInsets);
}

/// The page that is open has the keyboard up and the number [typed] in the
/// dock.
Future<void> _typed(WidgetTester tester, String typed) async {
  expectOpensReady(tester);
  await typeNumber(tester, typed);
  _raiseKeyboard(tester);
  await dockSettle(tester);
  expect(keyboardOpen(tester), isTrue, reason: 'the keyboard is open');
  expect(numberText(tester), typed);
}

/// A tap on the page at [point] that only closes the keyboard.
Future<void> _expectTapClosesKeyboard(
  WidgetTester tester,
  Offset Function() point, {
  required String typed,
}) async {
  final before = stripText(tester, eatHeadStrip);
  await tester.tapAt(point());
  await dockSettle(tester);

  expect(keyboardOpen(tester), isFalse, reason: 'the keyboard is closed');
  expect(numberText(tester), typed, reason: 'the number stays');
  expect(stripText(tester, eatHeadStrip), before, reason: 'the kcal stay');
  expect(mainText(tester), isNot(contains('kcal')), reason: 'K139');
  expectDock(tester);
}

Offset _insideTopLeft(WidgetTester tester, Key key) {
  final finder = find.byKey(key);
  expect(finder, findsOneWidget, reason: '$key stands on the page');
  return tester.getTopLeft(finder) + const Offset(6, 6);
}

/// The page of "Bio Magerquark Natur" from the Vorrat, eaten 250 g last time:
/// it starts in grams, so that 180 is an amount the Vorrat holds.
Future<VorratAcceptance> _open(WidgetTester tester) => openItemPage(
  tester,
  magerquark(),
  before: [ateBefore('Bio Magerquark Natur', amount: 250)],
);

void main() {
  setUpAll(loadAppFonts);

  group('K124: the page of a Vorrat food, 180 typed, keyboard open', () {
    testWidgets('K124: a tap on the nutrition table closes the keyboard: the '
        'number stays 180, the kcal stay, nothing is saved, the page stays '
        'open', (tester) async {
      final world = await _open(tester);
      await _typed(tester, '180');
      await tester.ensureVisible(find.byKey(_itemTable));
      await dockSettle(tester);

      await _expectTapClosesKeyboard(
        tester,
        () => _insideTopLeft(tester, _itemTable),
        typed: '180',
      );

      expect(world.diary.entries, isEmpty, reason: 'nothing is saved');
    });

    testWidgets('K104/K124: after the tap the dock moves to the bottom of the '
        'page', (tester) async {
      await _open(tester);
      await _typed(tester, '180');
      await tester.ensureVisible(find.byKey(_itemTable));
      await dockSettle(tester);
      await tester.tapAt(_insideTopLeft(tester, _itemTable));
      await dockSettle(tester);
      expect(keyboardOpen(tester), isFalse);
      // The phone takes the keyboard away when it closes.
      tester.view.resetViewInsets();
      await dockSettle(tester);

      expect(
        tester.getBottomLeft(find.byKey(eatDockKey)).dy,
        closeTo(
          tester.view.physicalSize.height / tester.view.devicePixelRatio,
          1,
        ),
        reason: 'the dock is at the bottom of the page',
      );
    });

    testWidgets('K124: a tap on the name at the top closes the keyboard', (
      tester,
    ) async {
      await _open(tester);
      await _typed(tester, '180');

      await _expectTapClosesKeyboard(
        tester,
        () => tester.getCenter(find.text('Bio Magerquark Natur').first),
        typed: '180',
      );
    });

    testWidgets('K124: a tap on free space of the page (beside the cards) '
        'closes the keyboard', (tester) async {
      await _open(tester);
      await _typed(tester, '180');

      await _expectTapClosesKeyboard(
        tester,
        () => Offset(2, tester.getRect(find.byKey(eatPageScrollKey)).center.dy),
        typed: '180',
      );
    });

    testWidgets('K124: a tap on free space of the dock closes the keyboard', (
      tester,
    ) async {
      await _open(tester);
      await _typed(tester, '180');

      await _expectTapClosesKeyboard(tester, () {
        final dock = tester.getRect(find.byKey(eatDockKey));
        return Offset(dock.right - 2, dock.top + 2);
      }, typed: '180');
    });

    testWidgets('K124: a tap on the portion field opens the list, as K105 '
        'says', (tester) async {
      await _open(tester);
      await _typed(tester, '180');

      await tester.tap(find.byKey(eatDockPortionFieldKey));
      await dockSettle(tester);

      expect(find.byKey(eatDockPortionListKey), findsOneWidget);
    });

    testWidgets('K124: a tap on the main button saves, as K104 says', (
      tester,
    ) async {
      final world = await _open(tester);
      expectOpensReady(tester);
      await typeNumber(tester, '180');

      await tapMain(tester);

      expect(world.diary.entries.single.consumedAmount, 180);
    });

    testWidgets('K124: a tap on "Nicht essbaren Anteil abziehen" and on its '
        'field gives that field the keyboard, the number keeps 180', (
      tester,
    ) async {
      await _open(tester);
      await _typed(tester, '180');

      await tester.ensureVisible(find.byKey(_inedibleToggle));
      await tester.tap(find.byKey(_inedibleToggle));
      await dockSettle(tester);
      final field = find.byKey(_inedibleField);
      await tester.ensureVisible(field);
      await tester.tap(field);
      await dockSettle(tester);

      expect(keyboardOpen(tester), isTrue);
      final editable = find.descendant(
        of: field,
        matching: find.byType(EditableText),
      );
      expect(
        tester
            .widget<EditableText>(
              editable.evaluate().isNotEmpty ? editable.first : field,
            )
            .focusNode
            .hasFocus,
        isTrue,
        reason: 'the field has the focus',
      );
      expect(numberText(tester), '180');
    });

    testWidgets('K124: "Neue Portion" open with "Schüssel" and 250: a tap on '
        'the page outside its fields closes the keyboard, the dock stays on '
        '"Neue Portion" with both', (tester) async {
      await _open(tester);
      expectDock(tester);
      await openPortionList(tester);
      await pickPortion(tester, '+ Neue Portion');
      await tester.enterText(find.byKey(eatDockNewPortionAmountKey), '250');
      await tester.enterText(find.byKey(eatDockNewPortionNameKey), 'Schüssel');
      await dockSettle(tester);
      _raiseKeyboard(tester);
      await dockSettle(tester);
      expect(keyboardOpen(tester), isTrue);
      await tester.ensureVisible(find.byKey(_itemTable));
      await dockSettle(tester);

      await tester.tapAt(_insideTopLeft(tester, _itemTable));
      await dockSettle(tester);

      expect(keyboardOpen(tester), isFalse, reason: 'the keyboard is closed');
      final dock = find.byKey(eatDockKey);
      expect(
        find.descendant(of: dock, matching: find.text('Neue Portion')),
        findsOneWidget,
        reason: 'the dock stays on "Neue Portion"',
      );
      String text(Key key) {
        final inside = find.descendant(
          of: find.byKey(key),
          matching: find.byType(EditableText),
        );
        return tester
            .widget<EditableText>(
              inside.evaluate().isNotEmpty ? inside.first : find.byKey(key),
            )
            .controller
            .text;
      }

      expect(text(eatDockNewPortionNameKey), 'Schüssel');
      expect(text(eatDockNewPortionAmountKey), '250');
    });
  });

  searchTest('K124: the page of a food of the search, 180 typed: a tap on the '
      'nutrition table closes the keyboard, number and kcal stay', (
    tester,
  ) async {
    await openApfelPage(tester);
    await _typed(tester, '180');
    await tester.ensureVisible(find.byKey(_itemTable));
    await dockSettle(tester);

    await _expectTapClosesKeyboard(
      tester,
      () => _insideTopLeft(tester, _itemTable),
      typed: '180',
    );
  });

  testWidgets('K124: the page of a cooked meal, 2 typed: a tap on its '
      'nutrition table closes the keyboard, the number stays', (tester) async {
    await openMealPage(tester, chili());
    await _typed(tester, '2');
    await tester.ensureVisible(find.byKey(_mealTable));
    await dockSettle(tester);

    await _expectTapClosesKeyboard(
      tester,
      () => _insideTopLeft(tester, _mealTable),
      typed: '2',
    );
  });

  // Changed 2026-12-25 from "Not covered": scrolling the page does not close
  // the keyboard (K128 scrolls the page with the keyboard open, K151).
  for (final (label, open) in [
    (
      'the eat page of a food',
      (WidgetTester t) => openItemPage(t, magerquark()),
    ),
    ('the cooked meal', (WidgetTester t) => openMealPage(t, chili())),
  ]) {
    testWidgets('K124: $label, keyboard open, 2 typed: I scroll the page up '
        'and down: the keyboard stays open, the number keeps its focus and '
        'its value', (tester) async {
      phone(tester);
      await open(tester);
      expectOpensReady(tester);
      await typeNumber(tester, '2');
      await raiseKeyboard(tester);
      expect(keyboardOpen(tester), isTrue);

      await scrollPart(tester, 200);
      expect(pageScrolled(tester), greaterThan(20), reason: 'the page moved');
      expect(keyboardOpen(tester), isTrue, reason: 'still open after down');
      await scrollPart(tester, -150);

      expect(keyboardOpen(tester), isTrue, reason: 'still open after up');
      expect(numberHasFocus(tester), isTrue, reason: 'the number has it');
      expect(numberText(tester), '2');
      expect(tester.takeException(), isNull);
    });
  }
}
