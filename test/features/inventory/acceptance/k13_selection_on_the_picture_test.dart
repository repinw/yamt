import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_image_tile.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_list/inventory_entry_picture.dart';

import 'unified_look_harness.dart';

// K13: while selecting, the picture stays and the selection shows on it, in
// its upper right corner: an empty circle when not selected, a check mark
// when selected. Skyr has a picture, Haferflocken has none (placeholder "H").

final List<InventoryItem> _items = [
  food('skyr', 'Skyr', imageUrl: 'https://example.com/skyr.png'),
  food('hafer', 'Haferflocken'),
];

typedef _Entry = Future<void> Function(WidgetTester tester, String id);

final _entries = <String, _Entry>{
  'long press on a row': enterSelectionByLongPress,
  'combine link on the eat page': enterSelectionFromEatPage,
};

const _checkIcons = <IconData>[
  Icons.check,
  Icons.check_rounded,
  Icons.check_circle,
  Icons.check_circle_rounded,
  Icons.check_circle_outline_rounded,
  Icons.done,
  Icons.done_rounded,
  Icons.task_alt_rounded,
  Icons.check_box_rounded,
];

const _emptyCircleIcons = <IconData>[
  Icons.radio_button_unchecked,
  Icons.radio_button_unchecked_rounded,
  Icons.circle_outlined,
  Icons.panorama_fish_eye,
  Icons.panorama_fish_eye_rounded,
];

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(rowOf(id));
  await tester.tap(rowOf(id));
  await settle(tester);
}

/// The framed picture or placeholder of the row [id].
Rect _picture(WidgetTester tester, String id, {String? letter}) {
  final picture = find.descendant(
    of: rowOf(id),
    matching: find.byType(InventoryEntryPicture),
  );
  expect(
    picture,
    findsOneWidget,
    reason: 'the picture of "$id" stays in the row while selecting',
  );
  final rect = tester.getRect(picture);
  expect(
    rect.width,
    greaterThan(30),
    reason: 'the picture of "$id" keeps its size',
  );
  if (letter != null) {
    expect(
      find.descendant(of: picture, matching: find.text(letter)),
      findsOneWidget,
      reason: 'the placeholder of "$id" shows its initial "$letter"',
    );
  }
  return rect;
}

bool _inUpperRightCorner(Rect indicator, Rect picture) {
  final center = indicator.center;
  return indicator.width <= picture.width * 0.6 &&
      // The picture is low above its comparison bar.
      indicator.height <= picture.height * 0.8 &&
      center.dx > picture.center.dx &&
      center.dy < picture.center.dy &&
      picture.inflate(10).contains(center);
}

bool _isCircleDecoration(Decoration? decoration) {
  if (decoration is BoxDecoration) return decoration.shape == BoxShape.circle;
  if (decoration is ShapeDecoration) return decoration.shape is CircleBorder;
  return false;
}

/// Small icons of [icons] and small round shapes in the row of [id] whose
/// centre lies in the upper right corner of [picture].
List<Rect> _cornerIcons(
  WidgetTester tester,
  String id,
  Rect picture,
  List<IconData> icons,
) => [
  for (final element
      in find.descendant(of: rowOf(id), matching: find.byType(Icon)).evaluate())
    if (icons.contains((element.widget as Icon).icon))
      tester.getRect(find.byWidget(element.widget)),
].where((rect) => _inUpperRightCorner(rect, picture)).toList();

List<Rect> _cornerCircles(WidgetTester tester, String id, Rect picture) => [
  for (final element
      in find
          .descendant(
            of: rowOf(id),
            matching: find.byWidgetPredicate(
              (widget) =>
                  (widget is DecoratedBox &&
                      _isCircleDecoration(widget.decoration)) ||
                  widget is CircleAvatar ||
                  widget is ClipOval ||
                  (widget is Material && widget.shape is CircleBorder) ||
                  (widget is Checkbox && widget.shape is CircleBorder),
              description: 'a round shape',
            ),
          )
          .evaluate())
    tester.getRect(find.byWidget(element.widget)),
].where((rect) => _inUpperRightCorner(rect, picture)).toList();

void _expectEmptyCircle(WidgetTester tester, String id, Rect picture) {
  expect(
    _cornerIcons(tester, id, picture, _checkIcons),
    isEmpty,
    reason: '"$id" is not selected: no check mark in the corner',
  );
  final circle =
      _cornerIcons(tester, id, picture, _emptyCircleIcons).isNotEmpty ||
      _cornerCircles(tester, id, picture).isNotEmpty;
  expect(
    circle,
    isTrue,
    reason:
        '"$id" is not selected: a small empty circle in the upper right '
        'corner of its picture',
  );
}

void _expectCheckMark(WidgetTester tester, String id, Rect picture) {
  expect(
    _cornerIcons(tester, id, picture, _checkIcons),
    isNotEmpty,
    reason:
        '"$id" is selected: a small check mark in the upper right corner '
        'of its picture',
  );
}

/// What the row of [id] tells the screen reader: `true` selected or checked,
/// `false` not selected, `null` it tells nothing about a selection. Either
/// the selected or the checked state counts.
bool? _announcedSelection(WidgetTester tester, String id) {
  bool? read(SemanticsNode node) {
    final flags = node.getSemanticsData().flagsCollection;
    return switch ((flags.isSelected.name, flags.isChecked.name)) {
      ('isTrue', _) || (_, 'isTrue') => true,
      ('isFalse', _) || (_, 'isFalse') => false,
      _ => null,
    };
  }

  final node = tester.getSemantics(rowOf(id));
  final own = read(node);
  if (own != null) return own;
  bool? found;
  node.visitChildren((child) {
    found ??= read(child);
    return found == null;
  });
  return found;
}

void main() {
  for (final MapEntry(key: way, value: enter) in _entries.entries) {
    testWidgets(
      'K13: Skyr selected shows its picture and a check mark ($way)',
      (tester) async {
        await pumpVorratPage(tester, items: _items);
        await enter(tester, 'skyr');
        _expectCheckMark(tester, 'skyr', _picture(tester, 'skyr'));
      },
    );

    testWidgets(
      'K13: Haferflocken not selected shows "H" and an empty circle ($way)',
      (tester) async {
        await pumpVorratPage(tester, items: _items);
        await enter(tester, 'skyr');
        _expectEmptyCircle(
          tester,
          'hafer',
          _picture(tester, 'hafer', letter: 'H'),
        );
      },
    );

    testWidgets(
      'K13: Haferflocken selected shows "H" and a check mark ($way)',
      (tester) async {
        await pumpVorratPage(tester, items: _items);
        await enter(tester, 'skyr');
        await _tap(tester, 'hafer');
        _expectCheckMark(
          tester,
          'hafer',
          _picture(tester, 'hafer', letter: 'H'),
        );
        _expectCheckMark(tester, 'skyr', _picture(tester, 'skyr'));
      },
    );

    testWidgets(
      'K13: Skyr tapped again shows its picture and an empty circle ($way)',
      (tester) async {
        await pumpVorratPage(tester, items: _items);
        await enter(tester, 'skyr');
        await _tap(tester, 'hafer');
        await _tap(tester, 'skyr');
        _expectEmptyCircle(tester, 'skyr', _picture(tester, 'skyr'));
        _expectCheckMark(
          tester,
          'hafer',
          _picture(tester, 'hafer', letter: 'H'),
        );
      },
    );

    testWidgets(
      'K13: Haferflocken tapped again: the check mark turns into the circle '
      '($way)',
      (tester) async {
        await pumpVorratPage(tester, items: _items);
        await enter(tester, 'skyr');
        await _tap(tester, 'hafer');
        await _tap(tester, 'hafer');
        _expectEmptyCircle(
          tester,
          'hafer',
          _picture(tester, 'hafer', letter: 'H'),
        );
      },
    );

    testWidgets(
      'K13: screen reader: an unselected food row tells it is not selected '
      '($way)',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpVorratPage(tester, items: _items);
        await enter(tester, 'skyr');
        expect(_announcedSelection(tester, 'skyr'), isTrue);
        expect(
          _announcedSelection(tester, 'hafer'),
          isFalse,
          reason: 'the unselected row tells the screen reader its state',
        );
        handle.dispose();
      },
    );

    testWidgets(
      'K13: screen reader: tapping a row changes the state it tells ($way)',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpVorratPage(tester, items: _items);
        await enter(tester, 'skyr');
        await _tap(tester, 'hafer');
        expect(
          _announcedSelection(tester, 'hafer'),
          isTrue,
          reason: 'after the tap the row tells it is selected',
        );
        await _tap(tester, 'hafer');
        expect(
          _announcedSelection(tester, 'hafer'),
          isFalse,
          reason: 'after the second tap the row tells it is not selected',
        );
        handle.dispose();
      },
    );
  }
}
