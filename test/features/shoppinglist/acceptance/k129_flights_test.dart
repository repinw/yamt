// Source: K129 of lib/features/shoppinglist/CRITERIA.md (issue #1068):
// pictures fly where the entry goes, and nothing flies with reduced motion.
// Not tested (phone only): how the flights look and how long they take.
//
// The picture of an entry is the image of its Vorrat item (K89). A flight is
// seen as a picture standing, on some frame, at a place that is neither where
// it began nor where it ends.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_font_test_utils.dart';
import 'acceptance_harness.dart';
import 'tray_harness.dart';

const _url = 'https://images.example.test/skyr.jpg';

/// The places where [trace] shows the picture that are not [places].
List<Offset> _between(List<List<Offset>> trace, List<Offset> places) => [
  for (final frame in trace)
    for (final center in frame)
      if (!isAtOneOf(center, places)) center,
];

void main() {
  setUpAll(loadAppFonts);

  /// One entry "Skyr" with a picture and, to keep the places apart, another
  /// entry "Milch" without one.
  List<Map<String, dynamic>> onList() => [
    storedEntry('Milch', addedAt: hoursBefore(5)),
    storedEntry(
      'Skyr',
      addedAt: hoursBefore(4),
      stockItemId: 'skyr',
      imageUrl: _url,
    ),
  ];

  List<Map<String, dynamic>> ticked() => [
    storedEntry('Milch', addedAt: hoursBefore(5)),
    storedTicked(
      'Skyr',
      at: hoursBefore(2),
      stockItemId: 'skyr',
      imageUrl: _url,
    ),
  ];

  /// How many pictures more than before and after the last [flight] showed on
  /// its busiest frame: a flight is a copy of the picture on its way, so it
  /// adds some. A tile that only slides with its list adds none.
  var aloft = 0;

  /// What the flight of one move shows, as the places of the picture on every
  /// frame, and where it stood before and after.
  Future<({List<Offset> before, List<Offset> after, List<Offset> flew})> flight(
    WidgetTester tester,
    Future<void> Function() act,
  ) async {
    final before = imageCenters(tester, _url);
    final trace = await recordImage(tester, _url, act);
    await settle(tester);
    final after = imageCenters(tester, _url);
    final most = trace.fold(0, (most, frame) => math.max(most, frame.length));
    aloft = most - math.max(before.length, after.length);
    return (
      before: before,
      after: after,
      flew: _between(trace, [...before, ...after]),
    );
  }

  for (final reduced in [false, true]) {
    final mode = reduced ? 'with reduced motion' : 'with motion';

    void expectFlight(
      ({List<Offset> before, List<Offset> after, List<Offset> flew}) result,
    ) {
      expect(result.before, isNotEmpty, reason: 'the picture stood somewhere');
      expect(result.after, isNotEmpty, reason: 'the picture arrived');
      if (reduced) {
        expect(
          result.flew,
          isEmpty,
          reason: 'nothing of the picture is painted between the two places',
        );
      } else {
        expect(
          result.flew,
          isNotEmpty,
          reason: 'the picture flies from one place to the other',
        );
      }
    }

    testWidgets('K129: a tap on a tray tile: the picture flies to its new '
        'tile $mode', (tester) async {
      if (reduced) turnOffAnimations(tester);
      await pumpTrayPage(
        tester,
        stored: [
          storedEntry('Milch', addedAt: hoursBefore(5)),
          storedTicked(
            'Skyr',
            at: hoursBefore(2),
            stockItemId: 'skyr',
            imageUrl: _url,
          ),
        ],
      );

      final result = await flight(tester, () => tester.tap(trayTile('Skyr')));

      expectFlight(result);
      expect(imageIn(homeTile('Skyr'), _url), findsWidgets);
    });

    testWidgets('K129: ticking a row "Im Laden": the picture flies to the '
        'foot $mode', (tester) async {
      if (reduced) turnOffAnimations(tester);
      await pumpTrayPage(tester, stored: onList());
      await showShop(tester);

      final result = await flight(tester, () => tester.tap(shopRow('Skyr')));

      expectFlight(result);
      expect(imageIn(keyed('shopping_list_shop_foot'), _url), findsWidgets);
    });

    testWidgets('K129: "Zurückholen": the picture flies from the foot to its '
        'row $mode', (tester) async {
      if (reduced) turnOffAnimations(tester);
      await pumpTrayPage(tester, stored: onList());
      await showShop(tester);
      await tickOff(tester, 'Skyr');

      final result = await flight(
        tester,
        () => tester.tap(keyed('shopping_list_shop_take_back')),
      );

      expectFlight(result);
      expect(imageIn(shopRow('Skyr'), _url), findsWidgets);
    });

    testWidgets('K129: switching between "Zuhause" and "Im Laden": the '
        'picture flies from its tile to its row and back $mode', (
      tester,
    ) async {
      if (reduced) turnOffAnimations(tester);
      await pumpTrayPage(tester, stored: onList());

      final toShop = await flight(
        tester,
        () => tester.tap(keyed('shopping_list_state_shop')),
      );
      expectFlight(toShop);
      expect(imageIn(shopRow('Skyr'), _url), findsWidgets);

      final toHome = await flight(
        tester,
        () => tester.tap(keyed('shopping_list_state_home')),
      );
      expectFlight(toHome);
      expect(imageIn(homeTile('Skyr'), _url), findsWidgets);
    });
  }

  // Changed 2026-12-23 (phone test #1068): a favorite under "Favoriten" that
  // is not on the list. The phone had 13 entries, scrolled to its end, and the
  // new tile landed in the visible last row, so the list did not need to
  // scroll. A person taps a favorite after looking at the page for a while:
  // no frame is drawn while the page stands still, so the flight must not
  // depend on how long ago the last frame was drawn.
  for (final (idle, moment) in [
    (Duration.zero, 'at once after the page moved'),
    (const Duration(seconds: 3), 'after the page stood still for 3 s'),
  ]) {
    testWidgets('K129: a tap on a favorite that is not on the list, $moment: a '
        'copy of its picture flies to the new tile and the favorite keeps '
        'its place', (tester) async {
      await pumpTrayPage(
        tester,
        width: 360,
        height: 780,
        stored: [
          for (var i = 0; i < 12; i++)
            storedEntry(
              'F${i.toString().padLeft(2, '0')}',
              addedAt: hoursBefore(40 - i),
            ),
          storedFavoriteOff('Skyr', stockItemId: 'skyr', imageUrl: _url),
        ],
      );
      await pickTrayWord(tester, TrayWord.favorites);
      expect(trayTile('Skyr'), findsOneWidget);
      await tester.binding.delayed(idle);

      final result = await flight(tester, () => tester.tap(trayTile('Skyr')));

      expect(imageIn(homeTile('Skyr'), _url), findsWidgets);
      expect(imageIn(trayTile('Skyr'), _url), findsWidgets);
      final stood = _distinct(result.before);
      final stands = _distinct(result.after);
      expect(stood, hasLength(1), reason: 'only the favorite shows it');
      expect(stands, hasLength(2), reason: 'the tray tile and the new tile');
      expect(
        isAtOneOf(stood.single, stands),
        isTrue,
        reason: 'the favorite keeps its place with its picture',
      );
      expect(
        aloft,
        greaterThan(0),
        reason:
            'a copy of the picture flies from the tray tile to the new '
            'tile: on no frame is there more than the tray tile and the new '
            'tile (the new tile only slides in with its list)',
      );
    });
  }

  testWidgets('K129: a tap on a favorite with a check, quantity 1 and no '
      'note takes it off the list: nothing flies', (tester) async {
    await pumpTrayPage(
      tester,
      width: 360,
      height: 780,
      stored: [
        storedEntry('Milch', addedAt: hoursBefore(5)),
        storedEntry(
          'Skyr',
          addedAt: hoursBefore(4),
          isFavorite: true,
          stockItemId: 'skyr',
          imageUrl: _url,
        ),
      ],
    );
    await pickTrayWord(tester, TrayWord.favorites);
    expect(trayCheck('Skyr'), findsOneWidget, reason: 'it is on the list');

    final result = await flight(tester, () => tester.tap(trayTile('Skyr')));

    expect(homeTile('Skyr'), findsNothing, reason: 'it went off the list');
    expect(aloft, lessThanOrEqualTo(0), reason: 'no copy of the picture flies');
    expect(result.flew, isEmpty, reason: 'no picture moves between places');
  });

  testWidgets('K129: with reduced motion the entry is at once in its new '
      'place', (tester) async {
    turnOffAnimations(tester);
    await pumpTrayPage(tester, stored: ticked());
    await tester.tap(trayTile('Skyr'));

    // The first frame on which the tile of the list exists carries the
    // picture where it stays.
    Offset? arrived;
    for (var i = 0; i < 40 && arrived == null; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (imageIn(homeTile('Skyr'), _url).evaluate().isNotEmpty) {
        arrived = tester.getCenter(imageIn(homeTile('Skyr'), _url).first);
      }
    }
    expect(arrived, isNotNull, reason: 'the entry is on the list');
    await settle(tester);
    expect(
      tester.getCenter(imageIn(homeTile('Skyr'), _url).first),
      isSameOffsetAs(arrived!),
    );
  });
}

/// [places] without the ones that lie within 3 dp of an earlier one (a
/// picture may be made of several widgets in one place).
List<Offset> _distinct(List<Offset> places) => [
  for (final (i, place) in places.indexed)
    if (!isAtOneOf(place, places.take(i))) place,
];

/// Matches an offset within 3 dp of [expected].
Matcher isSameOffsetAs(Offset expected) => predicate<Offset>(
  (value) => (value - expected).distance <= 3,
  'is within 3 dp of $expected',
);
