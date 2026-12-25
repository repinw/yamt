import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show Offset, Rect, Scrollable, ScrollableState;
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../diary/acceptance/am_harness.dart'
    show haferflocken, openEntry, openPlan, plannedHaferflocken;
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart' show lowerKeyboard, raiseKeyboard;
import 'eat_head_pages.dart' show phone;

// Source: K147 in lib/features/inventory/CRITERIA.md (#1062, finding 10; user
// 2026-12-24 "ja, löschbar", with a question before it): "Haferflocken" with
// my own portion "Schüssel" of 250 g and the product's portion "Portion" of
// 40 g. In the open list "Schüssel (250 g)" has a small X at its right end,
// "Portion (40 g)" none. The X opens the app's confirmation dialog (decision
// Dialog): the title "„Schüssel (250 g)“ löschen?", a sentence, "Löschen" on
// the left and "Behalten" on the right, no "Abbrechen" (changed 2026-12-24).
// A failed delete brings the row back with a message. Not tested here (diary
// entries and plans keep their text and grams, no connection, other phone):
// the repository case is in k147_delete_own_portion_repository_test.dart.

const _food = 'Haferflocken';

EatMemory _memory({bool lastWasSchuessel = false}) => EatMemory(
  before: [
    if (lastWasSchuessel) ateBefore(_food, amount: 250, portion: 'Schüssel'),
  ],
)..seedOwn(_food, label: 'Schüssel', weight: 250);

Future<void> _open(WidgetTester tester, EatMemory memory) async {
  phone(tester);
  await openItemPage(
    tester,
    stockFood(_food, id: 'hafer', weight: '500 g', serving: 40),
    memory: memory,
  );
  await openPortionList(tester);
}

Future<void> _tapX(WidgetTester tester) async {
  await tester.tap(find.byKey(eatDockPortionDeleteKey('Schüssel')));
  await dockSettle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K147: only "Schüssel (250 g)" has an X; "Portion (40 g)", '
      '"Gramm", "Alles", "+ Neue Portion" have none', (tester) async {
    await _open(tester, _memory());
    final rows = portionRows(tester);
    expect(rows, containsAll(['Schüssel (250 g)', 'Portion (40 g)']));
    expect(find.byKey(eatDockPortionDeleteKey('Schüssel')), findsOneWidget);
    expect(find.byKey(eatDockPortionDeleteKey('Portion')), findsNothing);
    expect(find.byKey(eatDockPortionDeleteKey('Gramm')), findsNothing);
    expect(find.byKey(eatDockPortionDeleteKey('Alles')), findsNothing);
    expect(find.byKey(eatDockPortionDeleteKey('Zuletzt')), findsNothing);
  });

  testWidgets('K147: the X opens the dialog: the question, the sentence, '
      '"Löschen" left and "Behalten" right, no "Abbrechen"', (tester) async {
    await _open(tester, _memory());
    await _tapX(tester);
    expect(find.text('„Schüssel (250 g)“ löschen?'), findsOneWidget);
    expect(
      find.text(
        'Wir nehmen die Portion aus deiner Liste. Dein Tagebuch bleibt, wie '
        'es ist.',
      ),
      findsOneWidget,
    );
    expect(find.text('Abbrechen'), findsNothing);
    final deed = tester.getRect(find.byKey(AppConfirmDialog.deedKey));
    final safe = tester.getRect(find.byKey(AppConfirmDialog.safeKey));
    expect(deed.right, lessThanOrEqualTo(safe.left + 1), reason: 'left/right');
    expect(
      find.descendant(
        of: find.byKey(AppConfirmDialog.deedKey),
        matching: find.text('Löschen'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AppConfirmDialog.safeKey),
        matching: find.text('Behalten'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('K147: "Löschen": the row is gone, the list stays open, the '
      'memory forgets the portion', (tester) async {
    final memory = _memory();
    await _open(tester, memory);
    await _tapX(tester);
    await tester.tap(find.byKey(AppConfirmDialog.deedKey));
    await dockSettle(tester);
    expect(find.byKey(eatDockPortionListKey), findsOneWidget, reason: 'open');
    expect(portionRows(tester), isNot(contains('Schüssel (250 g)')));
    expect(memory.ownOf(_food), isEmpty);
    expect(memory.deletedPortions, [
      (computeFoodFingerprint(name: _food), 'Schüssel'),
    ]);
  });

  testWidgets('K147: "Behalten": nothing changes, the list stays open, the '
      'keyboard as it was before the X (K144)', (tester) async {
    final memory = _memory();
    await _open(tester, memory);
    final before = keyboardOpen(tester);
    await _tapX(tester);
    await tester.tap(find.byKey(AppConfirmDialog.safeKey));
    await dockSettle(tester);
    expect(find.byKey(eatDockPortionListKey), findsOneWidget);
    expect(portionRows(tester), contains('Schüssel (250 g)'));
    expect(memory.ownOf(_food), hasLength(1));
    expect(memory.deletedPortions, isEmpty);
    expect(keyboardOpen(tester), before, reason: 'as before the X');
  });

  testWidgets('K147: the delete fails: the row comes back and "Portion '
      'konnte nicht gelöscht werden" shows where I can read it', (
    tester,
  ) async {
    final memory = _memory()..deleteFails = true;
    await _open(tester, memory);
    await _tapX(tester);
    await tester.tap(find.byKey(AppConfirmDialog.deedKey));
    await dockSettle(tester);
    expect(portionRows(tester), contains('Schüssel (250 g)'));
    expect(
      find.text('Portion konnte nicht gelöscht werden').hitTestable(),
      findsOneWidget,
      reason: 'readable: not behind the list or the keyboard',
    );
  });

  testWidgets('K147: the field reads "Schüssel (250 g)" with 2, I delete '
      'it: the field becomes "Gramm" with 500', (tester) async {
    final memory = _memory();
    phone(tester);
    await openItemPage(
      tester,
      stockFood(_food, id: 'hafer', weight: '500 g', serving: 40),
      memory: memory,
    );
    await openPortionList(tester);
    await pickPortion(tester, 'Schüssel (250 g)');
    await dockEnterNumber(tester, '2');
    expect(portionFieldText(tester), 'Schüssel (250 g)');
    await openPortionList(tester);
    await _tapX(tester);
    await tester.tap(find.byKey(AppConfirmDialog.deedKey));
    await dockSettle(tester);
    expect(portionFieldText(tester), 'Gramm');
    expect(numberText(tester), '500');
  });

  testWidgets('K147: "Zuletzt" was 1 "Schüssel" (250 g): after the delete '
      '"Zuletzt (250 g)" stays', (tester) async {
    await _open(tester, _memory(lastWasSchuessel: true));
    await _tapX(tester);
    await tester.tap(find.byKey(AppConfirmDialog.deedKey));
    await dockSettle(tester);
    expect(portionRows(tester), contains('Zuletzt (250 g)'));
    expect(portionRows(tester), isNot(contains('Schüssel (250 g)')));
  });

  // The X on the pages of a diary entry and of a plan (D): the same rows,
  // the same question, the same delete.
  for (final (page, open)
      in <(String, Future<void> Function(WidgetTester, EatMemory))>[
        (
          'diary entry page',
          (tester, memory) => openEntry(tester, haferflocken(), memory: memory),
        ),
        (
          'plan page',
          (tester, memory) =>
              openPlan(tester, plannedHaferflocken(), memory: memory),
        ),
      ]) {
    EatMemory kolln() =>
        EatMemory()
          ..seedOwn(_food, brand: 'Kölln', label: 'Schüssel', weight: 250);

    testWidgets('K147: $page: my portion "Schüssel" has the X, "Gramm" and '
        '"+ Neue Portion" have none; "Löschen" takes the row out, the list '
        'stays open', (tester) async {
      phone(tester);
      final memory = kolln();
      await open(tester, memory);
      await openPortionList(tester);
      expect(portionRows(tester), contains('Schüssel (250 g)'));
      expect(find.byKey(eatDockPortionDeleteKey('Schüssel')), findsOneWidget);
      expect(find.byKey(eatDockPortionDeleteKey('Gramm')), findsNothing);
      await _tapX(tester);
      expect(find.text('„Schüssel (250 g)“ löschen?'), findsOneWidget);
      await tester.tap(find.byKey(AppConfirmDialog.deedKey));
      await dockSettle(tester);
      expect(find.byKey(eatDockPortionListKey), findsOneWidget);
      expect(portionRows(tester), isNot(contains('Schüssel (250 g)')));
      expect(memory.deletedPortions, hasLength(1));
    });

    testWidgets('K147: $page: "Behalten" changes nothing', (tester) async {
      phone(tester);
      final memory = kolln();
      await open(tester, memory);
      await openPortionList(tester);
      await _tapX(tester);
      await tester.tap(find.byKey(AppConfirmDialog.safeKey));
      await dockSettle(tester);
      expect(portionRows(tester), contains('Schüssel (250 g)'));
      expect(memory.deletedPortions, isEmpty);
    });
  }

  // Where the open list stands afterwards (changed 2026-12-25, second phone
  // test, finding 3: after "Behalten" the list stood at its very bottom and
  // the own portion was scrolled out of sight, shot l2-29).
  group('K147: the list keeps its place after the dialog', () {
    EatMemory longList() {
      final memory = _memory();
      for (var i = 1; i <= 8; i++) {
        memory
          ..seedOwn(_food, label: 'Mein $i', weight: 10.0 * i)
          ..seedOwn(_food, label: 'Gross $i', weight: 300.0 + 10 * i);
      }
      return memory;
    }

    Finder listScrollable() => find
        .descendant(
          of: find.byKey(eatDockPortionListKey),
          matching: find.byType(Scrollable),
        )
        .first;

    double pixels(WidgetTester tester) =>
        tester.state<ScrollableState>(listScrollable()).position.pixels;

    /// Opens the long list with the keyboard up and scrolls the list until
    /// "Schüssel (250 g)" shows, then a little back, so the list is neither
    /// at its top nor at its bottom.
    Future<EatMemory> openScrolled(WidgetTester tester) async {
      final memory = longList();
      // No pack size, so no package rows: no row takes the place of the
      // deleted one.
      phone(tester);
      await openItemPage(
        tester,
        stockFood(_food, id: 'hafer', serving: 40),
        memory: memory,
      );
      await openPortionList(tester);
      await raiseKeyboard(tester);
      await tester.scrollUntilVisible(
        find.text('Schüssel (250 g)'),
        40,
        scrollable: listScrollable(),
      );
      await dockSettle(tester);
      expect(pixels(tester), greaterThan(20), reason: 'the list was scrolled');
      return memory;
    }

    Rect rowRect(WidgetTester tester, String text) => tester.getRect(
      find.descendant(
        of: find.byKey(eatDockPortionListKey),
        matching: find.text(text),
      ),
    );

    void expectInSight(WidgetTester tester) {
      final list = tester.getRect(find.byKey(eatDockPortionListKey));
      final row = rowRect(tester, 'Schüssel (250 g)');
      expect(row.top, greaterThanOrEqualTo(list.top - 1), reason: 'in sight');
      expect(row.bottom, lessThanOrEqualTo(list.bottom + 1));
    }

    for (final (how, close) in <(String, Future<void> Function(WidgetTester))>[
      (
        '"Behalten"',
        (tester) => tester.tap(find.byKey(AppConfirmDialog.safeKey)),
      ),
      ('a tap beside the dialog', (tester) => tester.tapAt(const Offset(4, 4))),
      ('system back', (tester) async => tester.binding.handlePopRoute()),
    ]) {
      testWidgets('K147: $how: the list stands where it stood before the X, '
          'the row "Schüssel (250 g)" in sight', (tester) async {
        final memory = await openScrolled(tester);
        final before = pixels(tester);
        final rowTop = rowRect(tester, 'Schüssel (250 g)').top;
        await _tapX(tester);
        expect(find.text('„Schüssel (250 g)“ löschen?'), findsOneWidget);

        await close(tester);
        await dockSettle(tester);

        expect(find.text('„Schüssel (250 g)“ löschen?'), findsNothing);
        expect(find.byKey(eatDockPortionListKey), findsOneWidget);
        expect(pixels(tester), closeTo(before, 1), reason: 'did not jump');
        expect(rowRect(tester, 'Schüssel (250 g)').top, closeTo(rowTop, 1));
        expectInSight(tester);
        expect(memory.deletedPortions, isEmpty);
      });
    }

    // The phone takes the keyboard away while the dialog is open and brings
    // it back afterwards: the list must not jump (finding 3 again).
    for (final (how, close) in <(String, Finder)>[
      ('"Behalten"', find.byKey(AppConfirmDialog.safeKey)),
      ('"Löschen"', find.byKey(AppConfirmDialog.deedKey)),
    ]) {
      testWidgets('K147: $how: the keyboard drops for the dialog and comes '
          'back: the list keeps its place', (tester) async {
        await openScrolled(tester);
        final before = pixels(tester);
        final rows = portionRows(tester);
        final below = rows[rows.indexOf('Schüssel (250 g)') + 1];
        final rowTop = rowRect(tester, 'Schüssel (250 g)').top;
        await _tapX(tester);
        await lowerKeyboard(tester);
        expect(find.text('„Schüssel (250 g)“ löschen?'), findsOneWidget);

        await tester.tap(close);
        await dockSettle(tester);
        await raiseKeyboard(tester);

        expect(find.byKey(eatDockPortionListKey), findsOneWidget);
        expect(pixels(tester), closeTo(before, 1), reason: 'did not jump');
        expect(pixels(tester), greaterThan(20), reason: 'not at the top');
        expect(
          pixels(tester),
          lessThan(
            tester
                    .state<ScrollableState>(listScrollable())
                    .position
                    .maxScrollExtent -
                20,
          ),
          reason: 'not at the bottom',
        );
        if (how == '"Behalten"') {
          expect(rowRect(tester, 'Schüssel (250 g)').top, closeTo(rowTop, 1));
        } else {
          expect(
            rowRect(tester, below).top,
            closeTo(rowTop, 1),
            reason: '"$below" moved up by one row',
          );
        }
      });
    }

    testWidgets('K147: "Löschen": the list keeps its place; the row that '
        'stood below "Schüssel" moves up into its place', (tester) async {
      await openScrolled(tester);
      final before = pixels(tester);
      final rows = portionRows(tester);
      final below = rows[rows.indexOf('Schüssel (250 g)') + 1];
      final rowTop = rowRect(tester, 'Schüssel (250 g)').top;
      await _tapX(tester);
      await tester.tap(find.byKey(AppConfirmDialog.deedKey));
      await dockSettle(tester);

      expect(find.byKey(eatDockPortionListKey), findsOneWidget);
      expect(pixels(tester), closeTo(before, 1), reason: 'did not jump');
      expect(
        rowRect(tester, below).top,
        closeTo(rowTop, 1),
        reason: '"$below" moved up by one row',
      );
      expect(portionRows(tester), isNot(contains('Schüssel (250 g)')));
    });
  });
}
