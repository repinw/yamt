import 'package:flutter/widgets.dart' show FakeViewPadding;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';

// Sources: K128 and K129 in lib/features/inventory/CRITERIA.md (#1062). The
// head stays while the part below scrolls. Whether the table really moved is
// asserted first, so a page that never scrolled does not pass.

const _longName =
    'Test Eiweissbrot Proteinkorn mit Leinsamen und Sonnenblumenkernen';

void _keyboard(WidgetTester tester, double height) {
  tester.view.viewInsets = FakeViewPadding(
    bottom: height * tester.view.devicePixelRatio,
  );
  addTearDown(tester.view.resetViewInsets);
}

void main() {
  setUpAll(loadAppFonts);

  group('K128: the head stays', () {
    for (final page in [
      (
        'eat page of a food',
        (WidgetTester t) => openItemPage(t, speisequark()),
      ),
      ('cooked meal', (WidgetTester t) => openMealPage(t, chili())),
    ]) {
      testWidgets('K128: ${page.$1}, keyboard open: I scroll the part below '
          'the head: the head does not move, the table does', (tester) async {
        phone(tester);
        await page.$2(tester);
        _keyboard(tester, 300);
        await dockSettle(tester);
        final head = tester.getRect(find.byKey(eatHeadKey));
        final macros = tester.getRect(find.byKey(eatHeadMacrosKey));
        final table = find.byType(EatLabelTable);
        expect(table, findsOneWidget, reason: 'the table stands open');
        final before = tester.getTopLeft(table).dy;

        await scrollPart(tester, 150);

        expect(
          tester.getTopLeft(table).dy,
          lessThan(before - 20),
          reason: 'moved',
        );
        expect(tester.getRect(find.byKey(eatHeadKey)), head);
        expect(tester.getRect(find.byKey(eatHeadMacrosKey)), macros);
        final part = tester.getRect(find.byKey(eatPageScrollKey));
        expect(
          part.top,
          greaterThanOrEqualTo(head.bottom - 1),
          reason: 'the scrolling part starts under the head',
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('K128: the keyboard closed: the same holds', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      await closeKeyboard(tester);
      final head = tester.getRect(find.byKey(eatHeadKey));
      final table = find.byType(EatLabelTable);
      final before = tester.getTopLeft(table).dy;
      await scrollPart(tester, 100);
      expect(tester.getTopLeft(table).dy, lessThan(before - 10));
      expect(tester.getRect(find.byKey(eatHeadKey)), head);
    });

    testWidgets('K128: nothing scrolls into the status bar: the scrolling part '
        'and the head start below it', (tester) async {
      phone(tester);
      tester.view
        ..padding = FakeViewPadding(top: 28 * tester.view.devicePixelRatio)
        ..viewPadding = FakeViewPadding(top: 28 * tester.view.devicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await openItemPage(tester, speisequark());
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      expect(
        tester.getRect(find.byKey(eatHeadTopRowKey)).top,
        greaterThanOrEqualTo(28),
      );
      await scrollPart(tester, 200);
      expect(
        tester.getRect(find.byKey(eatPageScrollKey)).top,
        greaterThanOrEqualTo(28),
      );
    });

    testWidgets('K128: above the dock the scrolling part fades over about '
        '24 dp', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark());
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      final fade = tester.getRect(find.byKey(eatPageScrollFadeKey));
      expect(fade.height, closeTo(24, 2));
      expect(
        fade.bottom,
        closeTo(tester.getRect(find.byKey(eatDockKey)).top, 1),
      );
    });

    testWidgets('K128: while I type up to 999,9 the head keeps its height, so '
        'the table does not jump', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark(left: 1000));
      await dockEnterAmount(tester, '1');
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      final head = tester.getRect(find.byKey(eatHeadKey)).height;
      final table = tester.getTopLeft(find.byType(EatLabelTable)).dy;
      await tapNumber(tester);
      for (final key in ['9', '9', '9', ',', '9']) {
        await pressKeys(tester, [key]);
        expect(tester.getRect(find.byKey(eatHeadKey)).height, head);
        expect(tester.getTopLeft(find.byType(EatLabelTable)).dy, table);
      }
    });
  });

  group('K129: a head too tall lets picture and name scroll away', () {
    InventoryItem longItem() => speisequark().copyWith(name: _longName);

    testWidgets('K129: 360 x 800, 1.0, "Speisequark Magerstufe": the head '
        'stays whole', (tester) async {
      phone(tester, width: 360);
      await openItemPage(tester, speisequark());
      await closeKeyboard(tester);
      final picture = headPictureRect(tester);
      expect(find.byKey(eatHeadBrennwertKey), findsNothing);
      expect(find.byKey(eatHeadKcalKey), findsOneWidget, reason: 'the strip');
      await scrollPart(tester, 200);
      expect(headPictureRect(tester), picture);
    });

    testWidgets('K129: 360 x 800, 1.0, "Bio Haferdrink ungesüßt mit '
        'Calcium": the head stays whole', (tester) async {
      phone(tester, width: 360);
      await openItemPage(tester, haferdrink());
      await closeKeyboard(tester);
      final picture = headPictureRect(tester);
      await scrollPart(tester, 200);
      expect(headPictureRect(tester), picture);
    });

    testWidgets('K129: 411 x 800, 1.6, "Speisequark Magerstufe": the head '
        'stays whole', (tester) async {
      phone(tester, scale: 1.6);
      await openItemPage(tester, speisequark());
      await closeKeyboard(tester);
      final picture = headPictureRect(tester);
      await scrollPart(tester, 200);
      expect(headPictureRect(tester), picture);
    });

    testWidgets('K129: 360 x 800, 2.0, a very long name: top row and macros '
        'stay, picture and name scroll, every word of the name shows', (
      tester,
    ) async {
      phone(tester, scale: 2, width: 360);
      await openItemPage(tester, longItem());
      await closeKeyboard(tester);
      final name = textAt(tester, eatHeadNameKey);
      expect(plainOf(name), _longName);
      expect(name.overflow, isNot(TextOverflow.ellipsis));
      final top = tester.getRect(find.byKey(eatHeadTopRowKey));
      final macros = tester.getRect(find.byKey(eatHeadMacrosKey));
      final picture = headPictureRect(tester);
      final brennwert = tester.getRect(find.byKey(eatHeadBrennwertKey));
      expect(
        textOf(tester, eatHeadBrennwertKey),
        startsWith('Brennwert'),
        reason: 'the kcal stand in the row "Brennwert" above the macros',
      );
      expect(brennwert.bottom, lessThanOrEqualTo(macros.top + 1));
      final nameTop = tester.getTopLeft(find.byKey(eatHeadNameKey)).dy;
      expect(
        brennwert.top,
        lessThanOrEqualTo(top.bottom + 24),
        reason: 'at most 24 dp under the top row',
      );

      await scrollPart(tester, 150);

      expect(tester.getRect(find.byKey(eatHeadTopRowKey)), top);
      expect(tester.getRect(find.byKey(eatHeadMacrosKey)), macros);
      expect(
        tester.getRect(find.byKey(eatHeadBrennwertKey)),
        brennwert,
        reason: 'the kcal do not scroll away',
      );
      expect(headPictureRect(tester).top, lessThan(picture.top - 20));
      expect(
        tester.getTopLeft(find.byKey(eatHeadNameKey)).dy,
        lessThan(nameTop - 20),
      );
    });
  });
}
