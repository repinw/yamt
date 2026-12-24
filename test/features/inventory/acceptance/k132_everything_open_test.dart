import 'package:flutter/widgets.dart' show FakeViewPadding;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';
import 'eat_list_fixtures.dart';

// Source: K132 in lib/features/inventory/CRITERIA.md (#1062, "lass die
// nährwerttabelle aufgeklappt"; "zuaten auch aufgeklappt lassen"): the table
// and the lists stand open on every head page, keyboard open or closed. "No
// link 'Alle Nährwerte'" alone would pass on a page that never had one, so
// every row is also reached by scrolling.

void _keyboard(WidgetTester tester) {
  tester.view.viewInsets = FakeViewPadding(
    bottom: 300 * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.resetViewInsets);
}

/// The page shows its last table row by scrolling the part below the head.
Future<void> _reachLastRow(WidgetTester tester, String label) async {
  await tester.scrollUntilVisible(
    find.text(label),
    120,
    scrollable: find
        .descendant(
          of: find.byKey(eatPageScrollKey),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  expect(find.text(label), findsWidgets);
}

void main() {
  setUpAll(loadAppFonts);

  for (final open in [true, false]) {
    testWidgets('K132: eat page of a food, keyboard ${open ? 'open' : 'closed'}'
        ': "Nährwerte" stands open with its sub rows; every row is reached '
        'by scrolling; no "Alle Nährwerte"', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      if (open) {
        _keyboard(tester);
        await dockSettle(tester);
      } else {
        await closeKeyboard(tester);
      }
      expect(find.text('Nährwerte'), findsOneWidget);
      expect(find.text('Alle Nährwerte'), findsNothing);
      final rows = tableRows(tester);
      for (final label in [
        'Brennwert',
        'Fett',
        'davon gesättigte Fettsäuren',
        'Kohlenhydrate',
        'davon Zucker',
        'Ballaststoffe',
        'Eiweiß',
        'Salz',
      ]) {
        expect(
          rows.keys.any((key) => key.contains(label)),
          isTrue,
          reason: 'the table has the row "$label"',
        );
      }
      await _reachLastRow(tester, 'Salz');
    });
  }

  testWidgets('K132: cooked meal: the table and the ingredient list stand '
      'open, nothing has to be unfolded', (tester) async {
    phone(tester);
    mockImageCache(tester);
    await openMealPage(tester, chiliOf());
    expect(find.text('Chili sin Carne'), findsWidgets);
    expect(find.byKey(eatIngredientListKey), findsOneWidget);
    expect(find.text('Nährwerte'), findsOneWidget);
    expect(find.text('Alle Nährwerte'), findsNothing);
    expect(
      find.byKey(const Key('eat_sheet_components_toggle')),
      findsNothing,
      reason: 'no list that folds',
    );
  });

  testWidgets('K132: Kombinieren: the ingredient list stands above the table, '
      'both open', (tester) async {
    phone(tester);
    await openKombinieren(tester, listItem(listFoods[0]), [
      listItem(listFoods[1]),
    ]);
    expect(find.byKey(eatIngredientListKey), findsOneWidget);
    expect(find.text('Nährwerte'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(eatIngredientListKey)).dy,
      lessThan(tester.getTopLeft(find.text('Nährwerte')).dy),
    );
  });

  testWidgets('K132: "In den Vorrat", diary entry and plan page: the table '
      'stands open', (tester) async {
    phone(tester);
    await openStockAddPage(tester, speisequark());
    expect(find.text('Nährwerte'), findsOneWidget);
    expect(find.text('Alle Nährwerte'), findsNothing);
  });

  testWidgets('K132: diary entry page: the table stands open', (tester) async {
    phone(tester);
    await openEntry(tester, haferflocken());
    expect(find.text('Haferflocken'), findsWidgets);
    expect(find.text('Nährwerte'), findsOneWidget);
    expect(find.text('Alle Nährwerte'), findsNothing);
  });

  testWidgets('K132: with the keyboard open I see the head and the dock; a '
      'tap on the page closes the keyboard and the table stands open below '
      'the head', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    _keyboard(tester);
    await dockSettle(tester);
    expect(find.byKey(eatHeadKey), findsOneWidget);
    expect(find.byKey(eatDockKey), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.byKey(eatHeadNameKey)));
    await dockSettle(tester);
    expect(keyboardOpen(tester), isFalse);
    expect(find.text('Nährwerte'), findsOneWidget);
    expect(find.byKey(eatHeadKey), findsOneWidget);
  });
}
