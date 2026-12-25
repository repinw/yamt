import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_label_table.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart';

// Sources: K128 in lib/features/inventory/CRITERIA.md (#1062, changed
// 2026-12-25, user, second phone test, finding 7: "aber er bleibt nicht
// fixiert. nur planen und heute - abendessen bleibt fixiert"). Only the top
// row stays; the picture with its strip, the name, the line, the macros, the
// table and the cards scroll together. K129 is retired: no part of the head
// gives way; a long name still shows every word (K58, K116).
// Whether the page really moved is asserted first, so a page that never
// scrolled does not pass.

const _longName =
    'Test Eiweissbrot Proteinkorn mit Leinsamen und Sonnenblumenkernen';

/// The leaves of the page that must move together: the picture, the name,
/// the line, the macros and the table.
Map<String, Rect> _leaves(WidgetTester tester) => {
  'picture': tester.getRect(find.byKey(eatHeadPictureKey)),
  'name': tester.getRect(find.byKey(eatHeadNameKey)),
  'macros': tester.getRect(find.byKey(eatHeadMacrosKey)),
  'table': tester.getRect(find.byType(EatLabelTable)),
};

void main() {
  setUpAll(loadAppFonts);

  group('K128: only the top row stays, the head scrolls with the page', () {
    for (final page in [
      (
        'eat page of a food',
        (WidgetTester t) => openItemPage(t, speisequark()),
      ),
      ('cooked meal', (WidgetTester t) => openMealPage(t, chili())),
    ]) {
      for (final keyboard in [true, false]) {
        testWidgets('K128: ${page.$1}, keyboard ${keyboard ? 'open' : 'closed'}'
            ': I scroll the page: picture, name, macros and table move '
            'together, the top row does not', (tester) async {
          phone(tester);
          await page.$2(tester);
          if (keyboard) {
            await raiseKeyboard(tester);
          } else {
            await closeAndLowerKeyboard(tester);
          }
          final topRow = tester.getRect(find.byKey(eatHeadTopRowKey));
          final before = _leaves(tester);
          expect(find.byType(EatLabelTable), findsOneWidget);

          await scrollPart(tester, 150);

          expect(pageScrolled(tester), greaterThan(20), reason: 'it moved');
          final after = _leaves(tester);
          final moved = before['table']!.top - after['table']!.top;
          expect(moved, greaterThan(20), reason: 'the table moved up');
          for (final leaf in before.keys) {
            expect(
              before[leaf]!.top - after[leaf]!.top,
              closeTo(moved, 1),
              reason: '$leaf moves with the table, as one page',
            );
          }
          expect(
            tester.getRect(find.byKey(eatHeadTopRowKey)),
            topRow,
            reason: 'the top row stays',
          );
          final part = tester.getRect(find.byKey(eatPageScrollKey));
          expect(
            part.top,
            greaterThanOrEqualTo(topRow.bottom - 1),
            reason: 'what scrolls up goes under the top row, not over it',
          );
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('K128: nothing scrolls into the status bar: the top row and '
        'the scrolling page start below it', (tester) async {
      phone(tester);
      tester.view
        ..padding = FakeViewPadding(top: 28 * tester.view.devicePixelRatio)
        ..viewPadding = FakeViewPadding(top: 28 * tester.view.devicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await openItemPage(tester, speisequark());
      await raiseKeyboard(tester);
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      expect(
        tester.getRect(find.byKey(eatHeadTopRowKey)).top,
        greaterThanOrEqualTo(28),
      );
      await scrollPart(tester, 200);
      expect(pageScrolled(tester), greaterThan(20), reason: 'it moved');
      expect(
        tester.getRect(find.byKey(eatPageScrollKey)).top,
        greaterThanOrEqualTo(28),
      );
    });

    testWidgets('K128: above the dock the scrolling page fades over about '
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
        'nothing below it jumps', (tester) async {
      phone(tester);
      await openItemPage(tester, speisequark(left: 1000));
      await dockEnterAmount(tester, '1');
      expect(find.text('Speisequark Magerstufe'), findsWidgets);
      await raiseKeyboard(tester);
      final head = tester.getRect(find.byKey(eatHeadMacrosKey)).bottom;
      final table = tester.getTopLeft(find.byType(EatLabelTable)).dy;
      await tapNumber(tester);
      for (final key in ['9', '9', '9', ',', '9']) {
        await pressKeys(tester, [key]);
        expect(tester.getRect(find.byKey(eatHeadMacrosKey)).bottom, head);
        expect(tester.getTopLeft(find.byType(EatLabelTable)).dy, table);
      }
    });

    testWidgets('K128: a very long name, 360 wide, text size 2.0: every word '
        'shows, no "…", the page scrolls as one with the macros', (
      tester,
    ) async {
      phone(tester, scale: 2, width: 360);
      await openItemPage(tester, speisequark().copyWith(name: _longName));
      await raiseKeyboard(tester);
      final name = textAt(tester, eatHeadNameKey);
      expect(plainOf(name), _longName);
      expect(name.overflow, isNot(TextOverflow.ellipsis));
      final macros = tester.getRect(find.byKey(eatHeadMacrosKey));
      final nameTop = tester.getTopLeft(find.byKey(eatHeadNameKey)).dy;
      final topRow = tester.getRect(find.byKey(eatHeadTopRowKey));

      await scrollPart(tester, 150);

      expect(pageScrolled(tester), greaterThan(20), reason: 'it moved');
      expect(tester.getRect(find.byKey(eatHeadTopRowKey)), topRow);
      expect(
        tester.getTopLeft(find.byKey(eatHeadNameKey)).dy,
        lessThan(nameTop - 20),
        reason: 'the name scrolls, too',
      );
      expect(
        macros.top - tester.getRect(find.byKey(eatHeadMacrosKey)).top,
        closeTo(nameTop - tester.getTopLeft(find.byKey(eatHeadNameKey)).dy, 1),
        reason: 'the macros move with the name',
      );
      expect(plainOf(textAt(tester, eatHeadNameKey)), _longName);
    });
  });
}
