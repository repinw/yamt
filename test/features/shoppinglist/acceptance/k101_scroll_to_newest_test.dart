// Source: K101 of lib/features/shoppinglist/CRITERIA.md (issue #1068), the
// table "Where the list scrolls" (proposal 2026-12-22 of the session after
// the review).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'data_harness.dart';
import 'tray_harness.dart';

DateTime _at(int n) => acceptanceNow.subtract(Duration(hours: 100 - n));

List<Map<String, dynamic>> _many([String prefix = 'Artikel']) => [
  for (var i = 1; i <= 30; i++)
    storedEntry('$prefix ${i.toString().padLeft(2, '0')}', addedAt: _at(i)),
];

ScrollPosition _position(WidgetTester tester) {
  final list = keyed('shopping_list_home_list');
  final inside = find.descendant(of: list, matching: find.byType(Scrollable));
  final finder = inside.evaluate().isNotEmpty
      ? inside.first
      : find.ancestor(of: list, matching: find.byType(Scrollable)).first;
  return tester.state<ScrollableState>(finder).position;
}

bool _showsAboveTray(WidgetTester tester, String name) {
  if (homeTile(name).evaluate().isEmpty) return false;
  final rect = tester.getRect(homeTile(name));
  return rect.top >= 0 && rect.bottom <= trayTop(tester) + 1;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K101: an add of mine in the tray scrolls to the newest entry', (
    tester,
  ) async {
    await pumpListPage(tester, stored: _many());
    expect(_position(tester).maxScrollExtent, greaterThan(0));
    expect(_position(tester).pixels, 0);

    await addInTray(tester, 'Zahnbürste');

    expect(_showsAboveTray(tester, 'Zahnbürste'), isTrue);
    expect(_position(tester).pixels, greaterThan(0));
  });

  testWidgets('K101: an entry added by someone else leaves the list where '
      'it is', (tester) async {
    final app = await pumpListPage(tester, stored: _many());
    _position(tester).jumpTo(100);
    await settle(tester);
    final before = _position(tester).pixels;
    expect(before, 100);

    final others = await app.stored();
    app.repository.emitWatchItems([
      ...others,
      ShoppingListItem.fromJson(
        storedEntry('Von Anna', addedAt: acceptanceNow),
      ),
    ]);
    await settle(tester);

    expect(_position(tester).pixels, before);
    expect(_showsAboveTray(tester, 'Von Anna'), isFalse);
  });

  testWidgets('K101: switching the household view does not scroll to the '
      'newest entry', (tester) async {
    await pumpShared(
      tester,
      household: _many('Haus'),
      private: [
        for (var i = 1; i <= 30; i++)
          storedEntry(
            'Privat ${i.toString().padLeft(2, '0')}',
            addedAt: _at(i),
          ),
      ],
    );
    // No ensureVisible: that helper scrolls the list by itself.
    Future<void> pick(String scope) async {
      await tester.tap(scopeSegment(scope));
      await settle(tester);
    }

    await pick('household');
    _position(tester).jumpTo(0);
    await settle(tester);
    var before = _position(tester).pixels;

    await pick('private');

    expect(
      _position(tester).pixels,
      before,
      reason: 'the position stays as it was before the switch',
    );
    expect(_showsAboveTray(tester, 'Privat 30'), isFalse);

    before = _position(tester).pixels;
    await pick('both');

    expect(_position(tester).pixels, before);
  });

  testWidgets('K101: with reduced motion the list jumps to the newest entry '
      'at once', (tester) async {
    turnOffAnimations(tester);
    await pumpListPage(tester, stored: _many());
    await typeInTray(tester, 'Zahnbürste');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    for (var i = 0; i < 12 && homeTile('Zahnbürste').evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 16));

    expect(homeTile('Zahnbürste'), findsOneWidget, reason: 'the add is done');
    expect(_showsAboveTray(tester, 'Zahnbürste'), isTrue);
    expect(_position(tester).pixels, _position(tester).maxScrollExtent);
  });
}
