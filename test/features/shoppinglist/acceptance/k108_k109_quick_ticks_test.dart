// Source: K108 and K109 of lib/features/shoppinglist/CRITERIA.md (issue
// #1068): ticking rows "Im Laden" in quick succession, then "Zurückholen".
// The rows leave and return without a gap that stays open and without a row
// that jumps.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

DateTime _at(int n) => acceptanceNow.subtract(Duration(hours: 100 - n));

void main() {
  setUpAll(loadAppFonts);

  for (final textScale in [1.0, 2.0]) {
    testWidgets('K108: the name in the foot stands on one line, a long one '
        'ends in "…", and the foot is as high as with "Eier" (text size '
        '$textScale)', (tester) async {
      const long =
          'LASAGNE BOLOGNESE nach italienischer Art mit Schweinefleisch';
      final semantics = tester.ensureSemantics();
      await pumpTrayPage(
        tester,
        stored: [
          storedEntry('Eier', addedAt: _at(1)),
          storedEntry(long, addedAt: _at(2)),
          storedEntry('Brot', addedAt: _at(3)),
        ],
        width: 360,
        height: 780,
        textScale: textScale,
      );
      await showShop(tester);
      final foot = keyed('shopping_list_shop_foot');
      final takeBack = keyed('shopping_list_shop_take_back');

      await tickOff(tester, 'Eier');
      final height = tester.getSize(foot).height;
      await tickOff(tester, long);

      expect(tester.getSize(foot).height, height);
      final lines = paintedLines(tester, nameParagraph(takeBack, long));
      expect(lines, hasLength(1), reason: '$lines');
      expect(
        lines.single,
        matches(RegExp(r'^LA.*[\p{L}\p{M}\p{N}\)\]\}]…$', unicode: true)),
      );
      expect(tester.getSemantics(takeBack).label, contains(long));
      semantics.dispose();
    });
  }

  testWidgets('K109: two rows ticked within 220 ms, the second taken back: '
      'no gap stays open and no row jumps', (tester) async {
    await pumpListPage(
      tester,
      stored: [
        for (final (i, name) in ['Aal', 'Brot', 'Chili', 'Dill'].indexed)
          storedEntry(name, addedAt: _at(i + 1)),
      ],
    );
    await showShop(tester);
    final first = tester.getTopLeft(shopRow('Aal')).dy;
    final pitch = tester.getTopLeft(shopRow('Brot')).dy - first;

    await tester.tap(shopRow('Aal'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(shopRow('Brot'));
    await settle(tester);
    expect(shopNames(tester), ['Chili', 'Dill']);

    await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

    expect(shopNames(tester), ['Brot', 'Chili', 'Dill']);
    expect(tester.getTopLeft(shopRow('Brot')).dy, closeTo(first, 0.5));
    expect(tester.getTopLeft(shopRow('Chili')).dy, closeTo(first + pitch, 0.5));
    expect(
      tester.getTopLeft(shopRow('Dill')).dy,
      closeTo(first + 2 * pitch, 0.5),
    );
  });

  testWidgets('K108: two rows ticked within 220 ms: both go, the rows below '
      'close up at once without a gap', (tester) async {
    await pumpListPage(
      tester,
      stored: [
        for (final (i, name) in ['Aal', 'Brot', 'Chili', 'Dill'].indexed)
          storedEntry(name, addedAt: _at(i + 1)),
      ],
    );
    await showShop(tester);
    final first = tester.getTopLeft(shopRow('Aal')).dy;
    final pitch = tester.getTopLeft(shopRow('Brot')).dy - first;

    await tester.tap(shopRow('Aal'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(shopRow('Brot'));
    await settle(tester);

    expect(shopNames(tester), ['Chili', 'Dill']);
    expect(tester.getTopLeft(shopRow('Chili')).dy, closeTo(first, 0.5));
    expect(tester.getTopLeft(shopRow('Dill')).dy, closeTo(first + pitch, 0.5));
  });

  testWidgets('K109: an entry taken back has no time of ticking, also in '
      'what is stored', (tester) async {
    final app = await pumpListPage(
      tester,
      stored: [storedEntry('Aal', addedAt: _at(1))],
    );
    await showShop(tester);
    await tickOff(tester, 'Aal');
    expect((await app.storedNamed('Aal'))!.doneAt, isNotNull);

    await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

    final stored = (await app.storedNamed('Aal'))!;
    expect(stored.isOpen, isTrue);
    expect(stored.doneAt, isNull);
    expect(stored.toJson()['done_at'], isNull);
  });

  testWidgets('K108: a long list, a row leaves after its 700 ms and I fling '
      'the list so far that its closing gap leaves the cache within 220 ms: '
      'after scrolling back no blank row shows and nothing closes twice', (
    tester,
  ) async {
    final names = [
      for (var i = 0; i < 40; i++) 'N${i.toString().padLeft(2, '0')}',
    ];
    final app = await pumpListPage(
      tester,
      stored: [
        for (final (i, name) in names.indexed)
          storedEntry(name, addedAt: _at(i + 1)),
      ],
    );
    await showShop(tester);
    final first = tester.getTopLeft(shopRow('N00')).dy;
    final pitch = tester.getTopLeft(shopRow('N01')).dy - first;

    await tester.tap(shopRow('N02'));
    await tester.pump(const Duration(milliseconds: 700));
    // The row has left and its gap closes; fling the list far down.
    final scrollable = find.byType(Scrollable).first;
    await tester.fling(scrollable, const Offset(0, -3000), 8000);
    await tester.pump(const Duration(milliseconds: 220));
    await settle(tester);
    await tester.fling(scrollable, const Offset(0, 6000), 8000);
    await settle(tester);

    final expected = [
      for (final name in names)
        if (name != 'N02') name,
    ];
    expect(shopNames(tester).take(6), expected.take(6));
    expect(shopRow('N02'), findsNothing);
    var previous = tester.getTopLeft(shopRow('N00')).dy;
    expect(previous, closeTo(first, 0.5));
    for (final name in ['N01', 'N03', 'N04', 'N05']) {
      final top = tester.getTopLeft(shopRow(name)).dy;
      expect(top - previous, closeTo(pitch, 0.5), reason: 'no gap at $name');
      previous = top;
    }
    expect((await app.stored()).where((i) => i.isDone), hasLength(1));
  });

  group('K109: after "Zurückholen" the list scrolls to the returned row', () {
    final names = [
      for (var i = 0; i < 20; i++) 'N${i.toString().padLeft(2, '0')}',
    ];

    Future<void> pumpLongShop(WidgetTester tester) async {
      await pumpListPage(
        tester,
        stored: [
          for (final (i, name) in names.indexed)
            storedEntry(name, addedAt: _at(i + 1)),
        ],
        width: 360,
        height: 780,
      );
      await showShop(tester);
    }

    ScrollPosition position(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: keyed('shopping_list_shop_list'),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    Future<void> scrollToTop(WidgetTester tester) async {
      position(tester).jumpTo(0);
      await settle(tester);
    }

    Future<void> scrollToEnd(WidgetTester tester) async {
      position(tester).jumpTo(position(tester).maxScrollExtent);
      await settle(tester);
    }

    // The row stands inside the list area: not above its top and not under
    // the foot.
    void expectVisibleInList(WidgetTester tester, String name) {
      expect(
        shopRow(name),
        findsOneWidget,
        reason: 'the returned row "$name" is laid out',
      );
      final row = tester.getRect(shopRow(name));
      final list = tester.getRect(keyed('shopping_list_shop_list'));
      final foot = tester.getRect(keyed('shopping_list_shop_foot'));
      final bottom = foot.top < list.bottom ? foot.top : list.bottom;
      expect(row.top, greaterThanOrEqualTo(list.top - 0.5), reason: 'top');
      expect(row.bottom, lessThanOrEqualTo(bottom + 0.5), reason: 'bottom');
    }

    testWidgets('K109: the last row ticked and taken back from the top of '
        'the list: the list scrolls so that the row is visible', (
      tester,
    ) async {
      await pumpLongShop(tester);
      await scrollToEnd(tester);
      expect(position(tester).maxScrollExtent, greaterThan(0));
      await tickOff(tester, 'N19');
      await scrollToTop(tester);

      await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

      expectVisibleInList(tester, 'N19');
    });

    testWidgets('K109: the first row ticked and taken back from the end of '
        'the list: the list scrolls so that the row is visible', (
      tester,
    ) async {
      await pumpLongShop(tester);
      await tickOff(tester, 'N00');
      await scrollToEnd(tester);

      await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

      expectVisibleInList(tester, 'N00');
    });

    testWidgets('K109: a returned row that is already visible: the list '
        'does not scroll', (tester) async {
      await pumpLongShop(tester);
      await tickOff(tester, 'N02');
      await scrollToTop(tester);
      final before = position(tester).pixels;

      await tapAndSettle(tester, keyed('shopping_list_shop_take_back'));

      expectVisibleInList(tester, 'N02');
      expect(position(tester).pixels, before, reason: 'the offset stays');
    });

    testWidgets('K109: with reduced motion the returned row is visible at '
        'once', (tester) async {
      turnOffAnimations(tester);
      await pumpLongShop(tester);
      await scrollToEnd(tester);
      await tickOff(tester, 'N19');
      await scrollToTop(tester);

      await tester.tap(keyed('shopping_list_shop_take_back'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      await tester.pump(const Duration(milliseconds: 16));

      expectVisibleInList(tester, 'N19');
    });
  });

  testWidgets('K108: at text size 2.0 on 360 dp "Zurückholen" and "Ergänzen" '
      'are not broken inside the word', (tester) async {
    await pumpTrayPage(
      tester,
      stored: [
        storedEntry('Eier', addedAt: _at(1)),
        storedEntry('Brot', addedAt: _at(2)),
      ],
      width: 360,
      height: 780,
      textScale: 2,
    );
    await showShop(tester);
    await tickOff(tester, 'Eier');
    final foot = keyed('shopping_list_shop_foot');

    for (final word in ['Zurückholen', 'Ergänzen']) {
      final paragraph = paragraphOf(word, within: foot);
      expect(paintedLines(tester, paragraph), [word]);
      expectNotClipped(tester, paragraph, '"$word" shows whole');
    }
  });

  testWidgets('K108: with the bold text of the phone the name in the foot is '
      'not clipped', (tester) async {
    const long = 'LASAGNE BOLOGNESE nach italienischer Art mit Schweinefleisch';
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(boldText: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpTrayPage(
      tester,
      stored: [storedEntry(long, addedAt: _at(1))],
      width: 360,
      height: 780,
    );
    await showShop(tester);
    await tickOff(tester, long);

    expectNotClipped(
      tester,
      nameParagraph(keyed('shopping_list_shop_take_back'), long),
      'the name is measured with the bold weight',
    );
  });
}
