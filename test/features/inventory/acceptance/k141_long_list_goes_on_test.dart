import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'eat_head_handles.dart';
import 'eat_head_pages.dart' show phone;

// Source: K141 in lib/features/inventory/CRITERIA.md (#1062, finding 13): a
// portion list with more rows than fit above the dock shows that it goes on:
// the last visible row is cut through about its middle, or the list fades
// out; never a strip of a few dp, never an end exactly at a row edge while
// more rows follow. A list that fits shows all rows whole, without fade.
// Phone only: whether one sees at once that the list goes on.

EatMemory _memoryWith(int own) {
  final memory = EatMemory();
  for (var i = 1; i <= own; i++) {
    memory.seedOwn(
      'Bio Magerquark Natur',
      label: 'Portion $i',
      weight: 10.0 * i,
    );
  }
  return memory;
}

/// How much of each row's text stands inside the open list, 0 to 1.
List<double> _visibleShares(WidgetTester tester) {
  final list = tester.getRect(find.byKey(eatDockPortionListKey));
  final texts = find.descendant(
    of: find.byKey(eatDockPortionListKey),
    matching: find.byType(Text),
  );
  return [
    for (var i = 0; i < texts.evaluate().length; i++)
      () {
        final box = tester.getRect(texts.at(i));
        final inside =
            box.bottom.clamp(list.top, list.bottom) -
            box.top.clamp(list.top, list.bottom);
        return inside / box.height;
      }(),
  ];
}

void main() {
  setUpAll(loadAppFonts);

  for (final (own, height) in [(14, 800.0), (9, 560.0)]) {
    testWidgets('K141: $own own portions on a screen 411 x $height: the '
        'list goes on: the last visible row is cut through or the list '
        'fades, no row with only a strip', (tester) async {
      phone(tester);
      tester.view.physicalSize = Size(411, height);
      await openItemPage(tester, magerquark(), memory: _memoryWith(own));
      await openPortionList(tester);
      final shares = _visibleShares(tester);
      final cut = shares.where((s) => s > 0 && s < 1).toList();
      final fades = find.byKey(eatDockPortionListFadeKey).evaluate().isNotEmpty;
      expect(
        cut.isNotEmpty || fades,
        isTrue,
        reason: 'the list shows that it goes on, shares: $shares',
      );
      for (final share in cut) {
        expect(
          share,
          inInclusiveRange(0.25, 0.75),
          reason: 'a row is cut through about its middle, not a strip',
        );
      }
    });
  }

  testWidgets('K141: a list that fits shows every row whole, without a '
      'fade', (tester) async {
    phone(tester);
    await openItemPage(tester, magerquark());
    await openPortionList(tester);
    expect(
      _visibleShares(tester).every((share) => share >= 0.99),
      isTrue,
      reason: 'all rows whole',
    );
    expect(find.byKey(eatDockPortionListFadeKey), findsNothing);
  });

  // Where the open list ends (changed 2026-12-25, second phone test, finding
  // 2, shots l2-32, l2-207): it never covers the top row (X, pill, "Planen")
  // or the status bar; a list with more rows than fit between the top row and
  // the dock ends below the top row and scrolls, its last visible row cut.
  for (final (scale, scrolled) in [(1.0, false), (1.0, true), (2.0, false)]) {
    testWidgets('K141: 14 own portions, text size $scale, keyboard open, '
        '${scrolled ? 'page scrolled down' : 'page at the top'}, status bar '
        '28 dp: the open list ends below the top row and the status bar and '
        'goes on', (tester) async {
      phone(tester, scale: scale);
      tester.view
        ..padding = FakeViewPadding(top: 28 * tester.view.devicePixelRatio)
        ..viewPadding = FakeViewPadding(top: 28 * tester.view.devicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await openItemPage(tester, magerquark(), memory: _memoryWith(14));
      await raiseKeyboard(tester);
      if (scrolled) {
        await scrollPart(tester, 200);
        expect(pageScrolled(tester), greaterThan(20), reason: 'scrolled');
      }
      await openPortionList(tester);

      final list = tester.getRect(find.byKey(eatDockPortionListKey));
      final topRow = tester.getRect(find.byKey(eatHeadTopRowKey));
      expect(
        list.top,
        greaterThanOrEqualTo(topRow.bottom - 1),
        reason: 'no row of the list over the top row ($list over $topRow)',
      );
      expect(list.top, greaterThanOrEqualTo(28), reason: 'status bar');
      final shares = _visibleShares(tester);
      final cut = shares.where((s) => s > 0 && s < 1).toList();
      expect(
        cut.isNotEmpty ||
            find.byKey(eatDockPortionListFadeKey).evaluate().isNotEmpty,
        isTrue,
        reason: 'the list goes on, shares: $shares',
      );
      for (final share in cut) {
        expect(share, inInclusiveRange(0.25, 0.75), reason: 'cut mid-row');
      }
      expect(tester.takeException(), isNull);
    });
  }
}
