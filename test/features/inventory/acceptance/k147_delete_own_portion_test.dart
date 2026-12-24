import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/widgets/app_confirm_dialog.dart';
import 'package:yamt/features/inventory/domain/food_fingerprint.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_pages.dart' show phone;

// Source: K147 in lib/features/inventory/CRITERIA.md (#1062, finding 10; user
// 2026-12-24 "ja, löschbar", with a question before it): "Haferflocken" with
// my own portion "Schüssel" of 250 g and the product's portion "Portion" of
// 40 g. In the open list "Schüssel (250 g)" has a small X at its right end,
// "Portion (40 g)" none. The X asks "„Schüssel (250 g)“ löschen?" with
// "Abbrechen" and "Löschen". Not tested here (diary entries and plans keep
// their text and grams, no connection, other phone): the repository case is
// in k147_delete_own_portion_repository_test.dart.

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
    stockFood(_food, id: 'hafer', left: 500, weight: '500 g', serving: 40),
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

  testWidgets('K147: the X asks "„Schüssel (250 g)“ löschen?" with '
      '"Abbrechen" and "Löschen"', (tester) async {
    await _open(tester, _memory());
    await _tapX(tester);
    expect(find.text('„Schüssel (250 g)“ löschen?'), findsOneWidget);
    expect(find.byKey(AppConfirmDialog.safeKey), findsOneWidget);
    expect(find.text('Abbrechen'), findsOneWidget);
    expect(find.text('Löschen'), findsOneWidget);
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

  testWidgets('K147: "Abbrechen": nothing changes, the list stays open, the '
      'keyboard stays closed', (tester) async {
    final memory = _memory();
    await _open(tester, memory);
    await _tapX(tester);
    await tester.tap(find.byKey(AppConfirmDialog.safeKey));
    await dockSettle(tester);
    expect(find.byKey(eatDockPortionListKey), findsOneWidget);
    expect(portionRows(tester), contains('Schüssel (250 g)'));
    expect(memory.ownOf(_food), hasLength(1));
    expect(keyboardOpen(tester), isFalse);
  });

  testWidgets('K147: the field reads "Schüssel (250 g)" with 2, I delete '
      'it: the field becomes "Gramm" with 500', (tester) async {
    final memory = _memory();
    phone(tester);
    await openItemPage(
      tester,
      stockFood(_food, id: 'hafer', left: 500, weight: '500 g', serving: 40),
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
}
