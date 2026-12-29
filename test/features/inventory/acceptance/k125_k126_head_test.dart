import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart' show textsUnder;
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';
import 'k58_k59_support.dart' show closeButton, whenPill, whenText;

// Sources: K115, K125 and K126 in lib/features/inventory/CRITERIA.md (#1062,
// "wir nehmen kopf 1."). One shared check runs on every head page; the pages
// differ only in what they show. The height of the picture is not tested.
void main() {
  // The real font decides what fits.
  setUpAll(loadAppFonts);

  for (final page in headPages()) {
    testWidgets('K125: ${page.label}: the head: top row, picture left of the '
        'name, the line, the macros', (tester) async {
      phone(tester);
      await page.open(tester);
      // The page is open: its name stands there, today and after the build.
      expect(find.text(page.name), findsWidgets, reason: 'the page is open');

      expectHead(tester, name: page.name, line: page.line);
      expectTopRowOrder(tester);
    });
  }

  testWidgets('K125: the name is 26 at text size 1.0', (tester) async {
    phone(tester);
    await openApfelPage(tester, server: serverApfelHead);
    expect(find.text('Apfel'), findsWidgets);
    expectHead(tester, name: 'Apfel', nameSize: 26);
  });

  testWidgets('K125: a long name may be smaller, not below 22, and shows '
      'every word', (tester) async {
    phone(tester);
    await openItemPage(tester, haferdrink());
    expect(find.textContaining('Haferdrink'), findsWidgets);
    expectHead(tester, name: 'Bio Haferdrink ungesüßt mit Calcium');
    final size = textAt(tester, eatHeadNameKey).style?.fontSize;
    expect(size, inInclusiveRange(22, 26));
    expect(
      textAt(tester, eatHeadNameKey).overflow,
      isNot(TextOverflow.ellipsis),
    );
  });

  testWidgets('K125 / K115: no photo, no icon: "B" on a tile in the picture, '
      'on the left', (tester) async {
    phone(tester);
    await openItemPage(tester, haferdrink());
    expect(find.textContaining('Haferdrink'), findsWidgets);
    final picture = find.byKey(eatHeadPictureKey);
    expect(picture, findsOneWidget);
    expect(
      find.descendant(of: picture, matching: find.text('B')),
      findsOneWidget,
    );
    expect(find.byKey(eatPictureKindKey('letter')), findsOneWidget);
  });

  testWidgets('K125 must not: no picture in the top right corner, no old '
      'corner key', (tester) async {
    phone(tester);
    await openItemPage(tester, speisequark());
    expect(find.text('Speisequark Magerstufe'), findsWidgets);
    final picture = headPictureRect(tester);
    expect(picture.right, lessThan(411 / 2));
    expect(find.byKey(const Key('eat_page_corner_picture')), findsNothing);
  });

  group('K126: the top row per page', () {
    testWidgets('K126: "In den Vorrat": the close button, no pill, '
        '"Planen" (single, no arrow) where the page offers eating today', (
      tester,
    ) async {
      phone(tester);
      await openStockAddPage(tester, speisequark());
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      expect(
        find.descendant(
          of: find.byKey(eatHeadTopRowKey),
          matching: find.byIcon(Icons.close_rounded),
        ),
        findsOneWidget,
        reason: 'the close button of the head (the rows have their own X)',
      );
      expect(find.byKey(const Key('eat_page_when_button')), findsNothing);
      expect(find.byKey(const Key('eat_page_plan_button')), findsOneWidget);
      expect(find.byKey(const Key('eat_page_plan_days_button')), findsNothing);
    });

    testWidgets('K126 / K174: Kombinieren: the close button, day and meal '
        'as text, "Ändern", no "Planen"', (tester) async {
      phone(tester);
      await openKombinieren(tester, mealFood('gouda', 'Gouda'), [
        mealFood('brot', 'Brot'),
      ]);
      expect(find.text('Gouda'), findsWidgets);
      expect(
        find.descendant(
          of: find.byKey(eatHeadTopRowKey),
          matching: find.byIcon(Icons.close_rounded),
        ),
        findsOneWidget,
        reason: 'the close button of the head (the rows have their own X)',
      );
      expect(textsUnder(tester, whenText), hasLength(2));
      expect(textsUnder(tester, whenPill), ['Ändern']);
      expect(find.byKey(const Key('eat_page_plan_button')), findsNothing);
    });

    testWidgets('K126: eat page of a food: the close button, day and meal '
        'as text, "Ändern", "Planen" with its arrow', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      expect(textsUnder(tester, whenText), hasLength(2));
      expect(textsUnder(tester, whenPill), ['Ändern']);
      expect(find.byKey(const Key('eat_page_plan_button')), findsOneWidget);
      expect(
        find.byKey(const Key('eat_page_plan_days_button')),
        findsOneWidget,
      );
    });

    testWidgets('K126: diary entry page: X, day and meal, "Verschieben", '
        '"Planen" single, no arrow', (tester) async {
      phone(tester);
      await openEntry(tester, haferflocken());
      expect(find.text('Haferflocken'), findsWidgets);
      expect(find.byKey(const Key('eat_page_plan_days_button')), findsNothing);
      final lefts = [
        for (final part in [
          closeButton,
          whenText,
          find.text('Verschieben'),
          find.text('Planen'),
        ])
          tester.getTopLeft(part).dx,
      ];
      expect(lefts, [...lefts]..sort());
    });

    testWidgets('K126 / K59: at text size 2.0 "Planen" moves under the text; '
        'the top row grows and picture and name move down with it, nothing '
        'lies over them', (tester) async {
      phone(tester, scale: 2, width: 360);
      await openItemPage(tester, speisequark());
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      final when = tester.getRect(whenText);
      final plan = tester.getRect(
        find.byKey(const Key('eat_page_plan_button')),
      );
      expect(plan.top, greaterThanOrEqualTo(when.bottom - 1), reason: 'under');
      final top = tester.getRect(find.byKey(eatHeadTopRowKey));
      expect(top.bottom, greaterThanOrEqualTo(plan.bottom - 1));
      expect(headPictureRect(tester).top, greaterThanOrEqualTo(top.bottom - 1));
      expect(plan.overlaps(headPictureRect(tester)), isFalse);
      expect(
        plan.overlaps(tester.getRect(find.byKey(eatHeadNameKey))),
        isFalse,
      );
    });
  });
}
