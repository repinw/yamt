import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';

// Source: K108 in lib/features/inventory/CRITERIA.md (#1062): "+ Neue
// Portion" opens the new portion in the dock. The amount stands left, the
// name right.

final EatenBefore _last = ateBefore('Bio Magerquark Natur', amount: 250);

Finder _editable(Key key) {
  final field = find.byKey(key);
  final inside = find.descendant(
    of: field,
    matching: find.byType(EditableText),
  );
  return inside.evaluate().isNotEmpty ? inside.first : field;
}

String _text(WidgetTester tester, Key key) {
  expect(find.byKey(key), findsOneWidget, reason: '$key stands in the dock');
  return tester.widget<EditableText>(_editable(key)).controller.text;
}

Future<void> _openNewPortion(WidgetTester tester) async {
  await openPortionList(tester);
  await pickPortion(tester, '+ Neue Portion');
}

Future<void> _fill(WidgetTester tester, {String? name, String? amount}) async {
  if (amount != null) {
    await tester.enterText(find.byKey(eatDockNewPortionAmountKey), amount);
  }
  if (name != null) {
    await tester.enterText(find.byKey(eatDockNewPortionNameKey), name);
  }
  await dockSettle(tester);
}

bool _saveEnabled(WidgetTester tester) {
  final save = find.byKey(eatDockNewPortionSaveKey);
  expect(save, findsOneWidget, reason: 'the button "Speichern"');
  final widget = tester.widget(save);
  if (widget is ButtonStyleButton) return widget.onPressed != null;
  final button = find.descendant(
    of: save,
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  return tester.widget<ButtonStyleButton>(button.first).onPressed != null;
}

/// Leaves the page with the system back, as often as it takes (the list and
/// the keyboard close first), and opens the page of the same food again.
Future<void> _leaveAndReopen(WidgetTester tester) async {
  for (var i = 0; i < 6 && find.byKey(eatDockKey).evaluate().isNotEmpty; i++) {
    await tester.binding.handlePopRoute();
    await dockSettle(tester);
  }
  expect(find.byKey(eatDockKey), findsNothing, reason: 'the page is closed');
  await tester.tap(find.byKey(const Key('inventory_acceptance_open_item')));
  await dockSettle(tester);
}

/// Saves the portion [name] of [amount] g from the open page.
Future<void> _save(WidgetTester tester, String name, String amount) async {
  await _openNewPortion(tester);
  await _fill(tester, name: name, amount: amount);
  await tester.tap(find.byKey(eatDockNewPortionSaveKey));
  await dockSettle(tester);
}

/// Leaves the page and the app: the next `openItemPage` starts a fresh one.
Future<void> _closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  testWidgets('K108: the dock shows "Neue Portion" with "Abbrechen", Menge '
      '250 g left, the empty field Name right, "Speichern"', (tester) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectOpensReady(tester, number: '250');
    await _openNewPortion(tester);

    final dock = find.byKey(eatDockKey);
    expect(
      find.descendant(of: dock, matching: find.text('Neue Portion')),
      findsOneWidget,
    );
    final cancel = find.descendant(of: dock, matching: find.text('Abbrechen'));
    expect(cancel, findsOneWidget);
    expect(
      tester.getTopLeft(cancel).dx,
      greaterThan(tester.getTopLeft(find.text('Neue Portion')).dx),
      reason: '"Abbrechen" stands on the right',
    );
    expect(_text(tester, eatDockNewPortionAmountKey), '250');
    expect(find.descendant(of: dock, matching: find.text('g')), findsWidgets);
    expect(_text(tester, eatDockNewPortionNameKey), '');
    expect(find.text('z. B. Scheibe'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(eatDockNewPortionAmountKey)).dx,
      lessThan(tester.getTopLeft(find.byKey(eatDockNewPortionNameKey)).dx),
      reason: 'the amount left, the name right',
    );
    expect(find.text('Speichern'), findsWidgets);
    expect(
      tester
          .widget<EditableText>(_editable(eatDockNewPortionNameKey))
          .focusNode
          .hasFocus,
      isTrue,
      reason: 'the name has the focus',
    );
    expect(keyboardOpen(tester), isTrue);
  });

  testWidgets('K108: "Portion (150 g)", 1 before: "Menge" starts empty', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    expectOpensReady(tester, number: '1');
    await _openNewPortion(tester);
    expect(_text(tester, eatDockNewPortionAmountKey), '');
  });

  final saveRows = <(String, String, bool)>[
    ('', '250', false),
    ('Schüssel', '', false),
    ('Schüssel', '0', false),
    ('Schüssel', '250', true),
  ];
  for (final (name, amount, enabled) in saveRows) {
    testWidgets('K108: Name "$name", Menge "$amount": "Speichern" '
        '${enabled ? 'can' : 'cannot'} be tapped', (tester) async {
      await openItemPage(tester, magerquark(), before: [_last]);
      expectDock(tester);
      await _openNewPortion(tester);
      await _fill(tester, name: name, amount: amount);
      expect(_saveEnabled(tester), enabled);
    });
  }

  testWidgets('K108: "Menge" is served by the keyboard for numbers', (
    tester,
  ) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectDock(tester);
    await _openNewPortion(tester);
    await tester.tap(find.byKey(eatDockNewPortionAmountKey));
    await dockSettle(tester);
    final kind = tester
        .widget<EditableText>(_editable(eatDockNewPortionAmountKey))
        .keyboardType;
    expect(kind.index, TextInputType.number.index);
  });

  testWidgets('K108: Schüssel 250: the dock shows the number and the list '
      'again, "Schüssel (250 g)", "1" selected, "Schüssel 250 g" in the list, '
      'and still there when the page opens again', (tester) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectDock(tester);
    await _openNewPortion(tester);
    await _fill(tester, name: 'Schüssel', amount: '250');
    await tester.tap(find.byKey(eatDockNewPortionSaveKey));
    await dockSettle(tester);

    expect(portionFieldText(tester), 'Schüssel (250 g)');
    expect(numberText(tester), '1');
    expect(numberSelected(tester), isTrue);
    expect(await listOf(tester), contains('Schüssel (250 g)'));

    await _leaveAndReopen(tester);
    expect(await listOf(tester), contains('Schüssel (250 g)'));
  });

  testWidgets('K108: "Abbrechen": the dock is as before, "Gramm", 250, '
      'nothing saved', (tester) async {
    await openItemPage(tester, magerquark(), before: [_last]);
    expectDock(tester);
    await _openNewPortion(tester);
    await _fill(tester, name: 'Schüssel', amount: '250');
    await tester.tap(find.text('Abbrechen'));
    await dockSettle(tester);

    expect(portionFieldText(tester), 'Gramm');
    expect(numberText(tester), '250');
    expect(
      (await listOf(tester)).where((r) => r.startsWith('Schüssel')),
      isEmpty,
    );
  });

  testWidgets('K108: a food in ml shows "ml" after "Menge"', (tester) async {
    await openItemPage(tester, milch());
    expectDock(tester);
    await _openNewPortion(tester);
    expect(
      find.descendant(of: find.byKey(eatDockKey), matching: find.text('ml')),
      findsWidgets,
    );
  });

  testWidgets('K108: Eier without a weight: Stück 60 g in "+ Neue Portion": '
      '"Stück (60 g)", "1" selected, the kcal of 60 g, "Gramm" in the list', (
    tester,
  ) async {
    await openItemPage(tester, eier());
    expectOpensReady(tester, number: '1');
    expect(portionFieldText(tester), 'Stück');
    await pressKeys(tester, ['2']);
    expect(mainText(tester), isNot(contains('kcal')));

    await _openNewPortion(tester);
    await _fill(tester, name: 'Stück', amount: '60');
    await tester.tap(find.byKey(eatDockNewPortionSaveKey));
    await dockSettle(tester);

    expect(portionFieldText(tester), 'Stück (60 g)');
    expect(numberText(tester), '1');
    expect(numberSelected(tester), isTrue);
    expect(
      stripText(tester, eatHeadStrip),
      '84 kcal',
      reason: '60 g at 140 kcal',
    );
    expect(await listOf(tester), contains('Gramm'));

    await _leaveAndReopen(tester);
    expect(await listOf(tester), contains('Stück (60 g)'));
  });

  testWidgets('K108: saved without eating: the portion is there when the page '
      'opens again, with the page left by back', (tester) async {
    final memory = EatMemory();
    await openItemPage(tester, magerquark(), memory: memory);
    expectDock(tester);
    await _save(tester, 'Schüssel', '250');
    final world = memory.ownOf('Bio Magerquark Natur');
    expect(world.map((p) => (p.label, p.amount)), [('Schüssel', 250.0)]);

    await _leaveAndReopen(tester);
    expect(await listOf(tester), contains('Schüssel (250 g)'));
  });

  testWidgets('K108: a second pack of the same food lists the portion too', (
    tester,
  ) async {
    final memory = EatMemory();
    await openItemPage(tester, magerquark(), memory: memory);
    expectDock(tester);
    await _save(tester, 'Schüssel', '250');

    await _closeApp(tester);
    await openItemPage(
      tester,
      stockFood(
        'Bio Magerquark Natur',
        id: 'quark-2',
        left: 400,
        initial: 500,
        weight: '500 g',
        serving: 150,
      ),
      memory: memory,
    );
    expectDock(tester);
    expect(await listOf(tester), contains('Schüssel (250 g)'));
  });

  testWidgets('K108: another food does not list it', (tester) async {
    final memory = EatMemory();
    await openItemPage(tester, magerquark(), memory: memory);
    expectDock(tester);
    await _save(tester, 'Schüssel', '250');

    await _closeApp(tester);
    await openItemPage(tester, skyr(left: 400), memory: memory);
    expectDock(tester);
    expect(
      (await listOf(tester)).where((r) => r.startsWith('Schüssel')),
      isEmpty,
    );
  });

  testWidgets('K108: two names give two rows, among the portions by amount', (
    tester,
  ) async {
    await openItemPage(tester, magerquark());
    expectDock(tester);
    await _save(tester, 'Schüssel', '250');
    await _save(tester, 'Löffel', '15');
    // K105: a package row with the same amount as a portion is left out, so
    // "½ Packung 250 g" does not stand beside "Schüssel 250 g".
    expect(await listOf(tester), [
      'Gramm',
      'Löffel (15 g)',
      '¼ Packung (125 g)',
      'Portion (150 g)',
      'Schüssel (250 g)',
      'Alles (320 g)',
      '+ Neue Portion',
    ]);
  });

  testWidgets('K108: the portion is still there after I ate another amount', (
    tester,
  ) async {
    final world = await openItemPage(tester, magerquark());
    expectDock(tester);
    await _save(tester, 'Schüssel', '250');
    await openPortionList(tester);
    await pickPortion(tester, 'Gramm');
    await pressKeys(tester, [...List.filled(6, 'delete'), '1', '0', '0']);
    expect(numberText(tester), '100');
    await tapMain(tester);
    expect(world.diary.entries, hasLength(1));

    await _leaveAndReopen(tester);
    final rows = await listOf(tester);
    expect(rows, contains('Schüssel (250 g)'));
    expect(rows, contains('Zuletzt (100 g)'));
  });

  testWidgets('K108: the same name again replaces the older one: one row '
      '"Schüssel 300 g"', (tester) async {
    await openItemPage(tester, magerquark());
    expectDock(tester);
    await _save(tester, 'Schüssel', '250');
    await _save(tester, 'Schüssel', '300');
    final rows = await listOf(tester);
    expect(rows.where((r) => r.startsWith('Schüssel')), ['Schüssel (300 g)']);
  });

  testWidgets('K108: only I see it: saving a portion gives nothing to the '
      'shared suggestions of the others', (tester) async {
    final memory = EatMemory();
    await openItemPage(tester, magerquark(), memory: memory);
    expectDock(tester);
    await _save(tester, 'Schüssel', '250');
    expect(
      memory.recorded.where((call) => call.share),
      isEmpty,
      reason: 'saving a portion shares nothing',
    );
  });

  testWidgets('K108: saving fails: the dock stays on "Neue Portion" with my '
      'name and Menge, and an error line shows in the dock', (tester) async {
    final memory = EatMemory()..failSavingPortions = true;
    await openItemPage(tester, magerquark(), memory: memory);
    expectDock(tester);
    await _openNewPortion(tester);
    await _fill(tester, name: 'Schüssel', amount: '250');
    await tester.tap(find.byKey(eatDockNewPortionSaveKey));
    await dockSettle(tester);

    final dock = find.byKey(eatDockKey);
    expect(
      find.descendant(of: dock, matching: find.text('Neue Portion')),
      findsOneWidget,
      reason: 'the dock stays on "Neue Portion"',
    );
    expect(_text(tester, eatDockNewPortionNameKey), 'Schüssel');
    expect(_text(tester, eatDockNewPortionAmountKey), '250');
    expect(
      find.descendant(
        of: dock,
        matching: find.byKey(eatDockNewPortionErrorKey),
      ),
      findsOneWidget,
      reason: 'an error line in the dock',
    );
    expect(memory.ownOf('Bio Magerquark Natur'), isEmpty);
  });

  group('K108 (2026-12-24): a tap on "Menge" selects its whole number', () {
    /// Presses [keys] into the field [key], one by one, as a keyboard does: a
    /// character replaces the selection, "delete" removes the selection or the
    /// character before the cursor.
    Future<void> pressKeysIn(
      WidgetTester tester,
      Key key,
      List<String> keys,
    ) async {
      for (final pressed in keys) {
        final value = tester
            .widget<EditableText>(_editable(key))
            .controller
            .value;
        final selection = value.selection.isValid
            ? value.selection
            : TextSelection.collapsed(offset: value.text.length);
        final String text;
        final int offset;
        if (pressed == 'delete') {
          if (!selection.isCollapsed) {
            text =
                selection.textBefore(value.text) +
                selection.textAfter(value.text);
            offset = selection.start;
          } else if (selection.start > 0) {
            text =
                value.text.substring(0, selection.start - 1) +
                value.text.substring(selection.start);
            offset = selection.start - 1;
          } else {
            text = value.text;
            offset = 0;
          }
        } else {
          text =
              selection.textBefore(value.text) +
              pressed +
              selection.textAfter(value.text);
          offset = selection.start + pressed.length;
        }
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: offset),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await dockSettle(tester);
    }

    final rows = <(String, String, List<String>, String)>[
      ('250', '250', ['3', '0', '0'], '300'),
      ('250', '250', ['delete'], ''),
      ('empty', '', ['1', '5'], '15'),
    ];
    for (final (label, before, keys, after) in rows) {
      testWidgets('K108: "Menge" $label, I tap it and press '
          '${keys.join(', ')}: "$after"', (tester) async {
        if (before.isEmpty) {
          await openItemPage(tester, magerquark());
        } else {
          await openItemPage(tester, magerquark(), before: [_last]);
        }
        expectDock(tester);
        await _openNewPortion(tester);
        expect(_text(tester, eatDockNewPortionAmountKey), before);

        await tester.tap(find.byKey(eatDockNewPortionAmountKey));
        await dockSettle(tester);
        final editable = tester.widget<EditableText>(
          _editable(eatDockNewPortionAmountKey),
        );
        expect(editable.focusNode.hasFocus, isTrue, reason: '"Menge" focused');
        expect(keyboardOpen(tester), isTrue);
        if (before.isNotEmpty) {
          expect(
            editable.controller.selection,
            TextSelection(baseOffset: 0, extentOffset: before.length),
            reason: 'the whole number in "Menge" is selected',
          );
        }

        await pressKeysIn(tester, eatDockNewPortionAmountKey, keys);

        expect(_text(tester, eatDockNewPortionAmountKey), after);
      });
    }

    testWidgets('K108: typing 3, 0, 0 into a tapped "Menge" 250 never gives '
        '"250300" or "300250"', (tester) async {
      await openItemPage(tester, magerquark(), before: [_last]);
      await _openNewPortion(tester);
      await tester.tap(find.byKey(eatDockNewPortionAmountKey));
      await dockSettle(tester);
      await pressKeysIn(tester, eatDockNewPortionAmountKey, ['3', '0', '0']);

      final text = _text(tester, eatDockNewPortionAmountKey);
      expect(text, isNot('250300'));
      expect(text, isNot('300250'));
    });
  });
}
