import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_menu_placement.dart';

const double _height = diaryMenuMinHeight;

// A page from y 100 to y 700 whose header ends at y 140: the middle of the
// visible page is y 420. The board is 360 wide, from x 20.
const _board = Rect.fromLTWH(20, 100, 360, 2000);

DiaryMenuPlace _place(
  Rect tile, {
  double pageBottom = 700,
  double reachUp = 0,
  double reachDown = 0,
}) => placeDiaryMenu(
  tile: tile,
  board: _board,
  pageTop: 100,
  headerBottom: 140,
  pageBottom: pageBottom,
  height: _height,
  reachUp: reachUp,
  reachDown: reachDown,
);

void main() {
  test('D11: a tile in the upper half gets its menu below it', () {
    final place = _place(const Rect.fromLTWH(20, 150, 360, 100));

    expect(place.below, isTrue);
    expect(place.shift, 0);
  });

  test('D11: a tile in the lower half gets its menu above it', () {
    final place = _place(const Rect.fromLTWH(20, 520, 360, 100));

    expect(place.below, isFalse);
    expect(place.shift, 0);
  });

  test('D11: a centre exactly on the middle counts as the upper half', () {
    // The middle of (140, 700) is 420.
    final place = _place(const Rect.fromLTWH(20, 370, 360, 100));

    expect(place.below, isTrue);
  });

  test('D11: a centre just under the middle is the lower half', () {
    final place = _place(const Rect.fromLTWH(20, 371, 360, 100));

    expect(place.below, isFalse);
  });

  test('D11: the menu is no wider than the board', () {
    final place = _place(const Rect.fromLTWH(20, 150, 360, 100));

    expect(place.width, 340);
    final narrow = placeDiaryMenu(
      tile: const Rect.fromLTWH(20, 150, 200, 100),
      board: const Rect.fromLTWH(20, 100, 300, 2000),
      pageTop: 100,
      headerBottom: 140,
      pageBottom: 700,
      height: _height,
    );
    expect(narrow.width, 300);
  });

  test('D11: a half-width tile at the left edge keeps its menu in the '
      'board; the arrow still points at the tile', () {
    const tile = Rect.fromLTWH(20, 150, 170, 100);

    final place = _place(tile);

    expect(tile.left + place.dx, greaterThanOrEqualTo(_board.left));
    expect(tile.left + place.dx + place.width, lessThanOrEqualTo(_board.right));
    expect(tile.left + place.dx + place.arrow, closeTo(tile.center.dx, 0.01));
  });

  test('D11: a half-width tile at the right edge keeps its menu in the '
      'board; the arrow still points at the tile', () {
    const tile = Rect.fromLTWH(210, 150, 170, 100);

    final place = _place(tile);

    expect(tile.left + place.dx, greaterThanOrEqualTo(_board.left));
    expect(tile.left + place.dx + place.width, lessThanOrEqualTo(_board.right));
    expect(tile.left + place.dx + place.arrow, closeTo(tile.center.dx, 0.01));
  });

  test('D11: the arrow stays clear of the rounded corners of the menu', () {
    final place = _place(const Rect.fromLTWH(20, 150, 30, 100));

    expect(
      place.arrow,
      greaterThanOrEqualTo(AppDashboard.menuRadius + AppDashboard.menuArrow),
    );
  });

  test('D11: the menu takes the side where it fits when the middle side '
      'has no room', () {
    // Upper half, but the room below the tile ends before the menu does.
    const tile = Rect.fromLTWH(20, 330, 360, 80);

    final place = _place(tile, pageBottom: 480);

    expect(place.below, isFalse);
    expect(place.shift, 0);
  });

  test('D11: a menu that fits on neither side is moved onto the page', () {
    // The page is 600 high, the tile 560: no side has room for the menu.
    const tile = Rect.fromLTWH(20, 120, 360, 560);

    final place = _place(tile);

    final natural = place.below
        ? tile.bottom + diaryMenuDistance
        : tile.top - diaryMenuDistance - _height;
    final top = natural + place.shift;
    expect(top, greaterThanOrEqualTo(100));
    expect(top + _height, lessThanOrEqualTo(700));
  });

  test('D11: a menu above a tile whose top lies above the page is moved '
      'down onto the page', () {
    const tile = Rect.fromLTWH(20, 60, 360, 600);

    final place = _place(tile);

    final natural = place.below
        ? tile.bottom + diaryMenuDistance
        : tile.top - diaryMenuDistance - _height;
    expect(natural + place.shift, greaterThanOrEqualTo(100));
  });

  group('scroll', () {
    // The page is 600 high and the tile 560: no side has room for the menu.
    const tile = Rect.fromLTWH(20, 120, 360, 560);
    const belowTop = 680 + diaryMenuDistance;
    const aboveTop = 120 - diaryMenuDistance - _height;

    test('D11: the page scrolls down just far enough for the side toward '
        'the middle when it can', () {
      final place = _place(tile, reachDown: 500, reachUp: 500);

      expect(
        place.below,
        isTrue,
        reason: 'the tile centre is in the upper half',
      );
      expect(place.scroll, closeTo(belowTop + _height - 700, 0.01));
      expect(place.shift, closeTo(-place.scroll, 0.01));
    });

    test('D11: when the middle side is out of reach the menu takes the '
        'other side and the page scrolls up', () {
      final place = _place(tile, reachUp: 500);

      expect(place.below, isFalse);
      expect(place.scroll, closeTo(aboveTop - 100, 0.01));
      expect(place.scroll, lessThan(0));
    });

    test('D11: when neither side is reachable the page stays and the menu '
        'is moved onto it', () {
      final place = _place(tile, reachDown: 10, reachUp: 10);

      expect(place.scroll, 0);
      final natural = place.below ? belowTop : aboveTop;
      final top = natural + place.shift;
      expect(top, greaterThanOrEqualTo(100));
      expect(top + _height, lessThanOrEqualTo(700));
    });
  });
}
