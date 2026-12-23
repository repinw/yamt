// Source: K134 to K136 of lib/features/shoppinglist/CRITERIA.md (issue #1068):
// the frame of the tile that OK takes, and large text in the head of the page
// and in the words of the tray. Not tested (phone only): the look of the tap
// highlight.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_image_placeholder.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_state_switch.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/look_text_checks.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

/// The corners of the picture box inside [tile].
BorderRadiusGeometry? _boxCorners(WidgetTester tester, Finder tile) {
  final box = find.descendant(
    of: find.descendant(of: tile, matching: find.byType(AppImageSurface)),
    matching: find.byType(DecoratedBox),
  );
  final decoration =
      tester.widget<DecoratedBox>(box.first).decoration as BoxDecoration;
  return decoration.borderRadius;
}

/// The corners of the tap highlight of the tile around [content].
BorderRadiusGeometry? _highlightCorners(WidgetTester tester, Finder content) =>
    tester
        .widget<InkWell>(
          find.ancestor(of: content, matching: find.byType(InkWell)).first,
        )
        .borderRadius;

/// The paragraph [words] in the head of the page or in the tray, whole.
Rect _whole(WidgetTester tester, String words, Finder within) {
  final paragraph = paragraphOf(words, within: within);
  expectShownInFull(tester, paragraph);
  expectNotClipped(tester, paragraph, '"$words"');
  final rect = tester.getRect(paragraph);
  expect(
    rect.width,
    closeTo(tester.getSize(paragraph).width, 0.5),
    reason: '"$words" is not squeezed',
  );
  return rect;
}

/// The right edge of the page's content: that of the button beside the input.
double _rightEdge(WidgetTester tester) =>
    tester.getRect(keyed('shopping_list_import_button')).right;

typedef _Head = ({Rect title, Rect count, Rect pill});

_Head _head(WidgetTester tester) {
  final bar = find.byType(AppBar);
  _whole(tester, 'Zuhause', bar);
  _whole(tester, 'Im Laden', bar);
  return (
    title: _whole(tester, 'Einkauf', bar),
    count: _whole(tester, '2 offen', bar),
    pill: tester.getRect(find.byType(ShoppingStateSwitch)),
  );
}

bool _isUnder(_Head head) => head.pill.top >= head.count.bottom - 0.5;

typedef _Words = ({List<Rect> words, Rect more});

_Words _words(WidgetTester tester, {String more = 'Alle 52'}) {
  final tray = keyed('shopping_list_tray');
  return (
    words: [
      for (final word in const ['Zuletzt verwendet', 'Favoriten', 'Geht aus'])
        _whole(tester, word, tray),
    ],
    more: _whole(tester, more, tray),
  );
}

/// No word is off the tray or behind another one.
void _expectAllInSight(WidgetTester tester, _Words found) {
  final all = [...found.words, found.more];
  final tray = tester.getRect(keyed('shopping_list_tray'));
  for (var i = 0; i < all.length; i++) {
    expect(all[i].left, greaterThanOrEqualTo(0));
    expect(all[i].right, lessThanOrEqualTo(_rightEdge(tester) + 0.5));
    expect(all[i].top, greaterThanOrEqualTo(tray.top));
    expect(all[i].bottom, lessThanOrEqualTo(tray.bottom + 0.5));
    for (var j = i + 1; j < all.length; j++) {
      expect(all[i].overlaps(all[j]), isFalse, reason: 'words $i and $j');
    }
  }
}

void _expectMoreBelow(WidgetTester tester, _Words found) {
  for (final word in found.words) {
    expect(found.more.top, greaterThanOrEqualTo(word.bottom));
  }
  expect(found.more.right, closeTo(_rightEdge(tester), 1));
}

int _lines(_Words found) =>
    {for (final word in found.words) word.center.dy.round()}.length;

void main() {
  setUpAll(loadAppFonts);

  group('K134: the frame follows the corners of the picture box', () {
    testWidgets('K134: the frame of the tile that OK takes has the corners of '
        'the box under it, and so has its tap highlight', (tester) async {
      await pumpTrayPage(tester);
      await typeInTray(tester, 'Milch 2');

      final frame = keyed('shopping_list_tray_marked');
      final corners = _boxCorners(tester, frame);

      expect(corners, isNotNull);
      expect(
        (tester.widget<DecoratedBox>(frame).decoration as BoxDecoration)
            .borderRadius,
        corners,
      );
      expect(_highlightCorners(tester, trayTile('Milch')), corners);
    });

    testWidgets('K134: the tap highlight of a tile on "Zuhause" has the '
        'corners of its box', (tester) async {
      await pumpTrayPage(tester, stored: [storedEntry('Zaubertrank')]);

      final tile = homeTile('Zaubertrank');

      expect(_highlightCorners(tester, tile), _boxCorners(tester, tile));
    });
  });

  group('K135: the switch never touches the title', () {
    List<Map<String, dynamic>> stored() => [
      storedEntry('Milch'),
      storedEntry('Eier'),
    ];

    for (final width in [360.0, 390.0]) {
      testWidgets('K135: at the normal size the switch stands beside the title '
          'on a phone $width dp wide', (tester) async {
        await pumpTrayPage(tester, stored: stored(), width: width);

        final head = _head(tester);

        expect(_isUnder(head), isFalse);
        expect(head.pill.top, lessThan(head.title.bottom));
        expect(head.pill.left, greaterThan(head.title.right));
        expect(head.pill.right, closeTo(_rightEdge(tester), 1));
      });
    }

    for (final scale in [1.3, 2.0]) {
      testWidgets('K135: at text size $scale the switch stands on its own line '
          'under the title, at the right', (tester) async {
        await pumpTrayPage(tester, stored: stored(), textScale: scale);

        final head = _head(tester);

        expect(_isUnder(head), isTrue);
        expect(head.pill.left, greaterThanOrEqualTo(0));
        expect(head.pill.right, closeTo(_rightEdge(tester), 1));
      });
    }

    for (final scale in [1.0, 1.15, 1.3]) {
      testWidgets('K135: at text size $scale no width of phone lets title and '
          'switch touch', (tester) async {
        await pumpTrayPage(tester, stored: stored(), textScale: scale);

        for (var width = 320.0; width <= 500; width += 4) {
          await setPhoneWidth(tester, width);
          final head = _head(tester);
          if (_isUnder(head)) continue;
          expect(
            head.pill.left - head.title.right,
            greaterThan(1),
            reason: 'a gap beside "Einkauf" at $width dp',
          );
          expect(
            head.pill.left - head.count.right,
            greaterThan(1),
            reason: 'a gap beside "2 offen" at $width dp',
          );
        }
      });
    }
  });

  group('K136: the words of the tray are not cut', () {
    // 52 ticked entries: more than fit folded, so there is "Alle 52".
    List<Map<String, dynamic>> stored() => [
      for (var i = 1; i <= 52; i++)
        storedTicked('Zutat $i', at: hoursBefore(100 - i)),
    ];

    testWidgets('K136: at the normal size the words and "Alle 52" stand in one '
        'line, "Alle 52" at the right end', (tester) async {
      await pumpTrayPage(tester, stored: stored());

      final found = _words(tester);

      _expectAllInSight(tester, found);
      expect(_lines(found), 1);
      expect(found.more.center.dy, closeTo(found.words.first.center.dy, 1));
      expect(found.more.right, closeTo(_rightEdge(tester), 1));
    });

    testWidgets('K136: at text size 1.3 "Alle 52" stands on the line below the '
        'words, at the right end', (tester) async {
      await pumpTrayPage(tester, stored: stored(), textScale: 1.3);

      final found = _words(tester);

      _expectAllInSight(tester, found);
      expect(_lines(found), 1);
      _expectMoreBelow(tester, found);

      await tapAndSettle(tester, keyed('shopping_list_tray_more'));

      final unfolded = _words(tester, more: 'Weniger');
      _expectAllInSight(tester, unfolded);
      _expectMoreBelow(tester, unfolded);
    });

    testWidgets('K136: at text size 2.0 the words wrap and none is cut', (
      tester,
    ) async {
      await pumpTrayPage(tester, stored: stored(), textScale: 2);

      final found = _words(tester);

      _expectAllInSight(tester, found);
      expect(_lines(found), greaterThan(1));
      _expectMoreBelow(tester, found);
      expect(
        keyed('shopping_list_tray_tile_Zutat 52').hitTestable(),
        findsOneWidget,
        reason: 'the normal tray still shows its first row of tiles (K125)',
      );
    });

    testWidgets('K136: at text size 2.0 with the keyboard open nothing '
        'overflows', (tester) async {
      await pumpTrayPage(tester, stored: stored(), textScale: 2);

      await openTrayKeyboard(tester);

      _expectAllInSight(tester, _words(tester));
    });
  });
}
