import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_item_picture.dart';

import '../../../helpers/fake_item_icon_server.dart';
import 'icons_harness.dart';
import 'unified_look_harness.dart' show enterSelectionByLongPress;

// Source: K13 in lib/features/inventory/CRITERIA.md, as changed 2026-12-22
// (#967): a food without a picture shows its drawn icon on the placeholder;
// while selecting, the circle or check mark sits on the upper right corner
// of the drawn icon and the drawing stays visible. "Haferflocken" has the
// stored icon `muesli`; "Skyr" has a picture.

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

Future<void> _open(WidgetTester tester) async {
  await pumpVorratWithIcons(
    tester,
    items: [
      food('skyr', 'Skyr', imageUrl: 'https://example.com/skyr.png'),
      withStoredIcon(food('hafer', 'Haferflocken'), 'muesli'),
    ],
    server: FakeItemIconServer(),
  );
  await enterSelectionByLongPress(tester, 'skyr');
}

/// The picture of Haferflocken (the drawing on its calm surface).
Rect _picture(WidgetTester tester) => tester.getRect(
  find.descendant(of: rowOf('hafer'), matching: find.byType(AppItemPicture)),
);

bool _inCorner(Rect mark, Rect picture) =>
    mark.width <= picture.width * 0.6 &&
    // The picture is low above its comparison bar.
    mark.height <= picture.height * 0.8 &&
    mark.center.dx > picture.center.dx &&
    mark.center.dy < picture.center.dy &&
    picture.inflate(10).contains(mark.center);

/// Whether an icon of [icons] in the row of Haferflocken has its centre in
/// the upper right corner of the picture.
bool _hasCornerIcon(WidgetTester tester, List<IconData> icons) {
  final picture = _picture(tester);
  return [
    for (final element
        in find
            .descendant(of: rowOf('hafer'), matching: find.byType(Icon))
            .evaluate())
      if (icons.contains((element.widget as Icon).icon))
        tester.getRect(find.byWidget(element.widget)),
  ].any((rect) => _inCorner(rect, picture));
}

/// Whether a small round mark (an empty circle, whatever widget draws it)
/// sits in the upper right corner of the picture.
bool _hasCornerCircle(WidgetTester tester) {
  final picture = _picture(tester);
  bool round(Decoration? d) =>
      (d is BoxDecoration && d.shape == BoxShape.circle) ||
      (d is ShapeDecoration && d.shape is CircleBorder);
  final marks = [
    for (final element
        in find
            .descendant(
              of: rowOf('hafer'),
              matching: find.byWidgetPredicate(
                (widget) =>
                    (widget is DecoratedBox && round(widget.decoration)) ||
                    widget is CircleAvatar ||
                    widget is ClipOval ||
                    (widget is Material && widget.shape is CircleBorder),
                description: 'a round shape',
              ),
            )
            .evaluate())
      tester.getRect(find.byWidget(element.widget)),
    ..._cornerRects(tester),
  ];
  return marks.any((rect) => _inCorner(rect, picture));
}

Iterable<Rect> _cornerRects(WidgetTester tester) => [
  for (final element
      in find
          .descendant(of: rowOf('hafer'), matching: find.byType(Icon))
          .evaluate())
    if (_emptyCircleIcons.contains((element.widget as Icon).icon))
      tester.getRect(find.byWidget(element.widget)),
];

void main() {
  testWidgets('K13: Haferflocken not selected: the drawn icon stays and a '
      'small empty circle sits on its upper right corner', (tester) async {
    await _open(tester);

    expectIconOnly(rowOf('hafer'), 'muesli');
    expect(_hasCornerIcon(tester, _checkIcons), isFalse);
    expect(
      _hasCornerCircle(tester),
      isTrue,
      reason: 'a small empty circle on the corner of the drawn icon',
    );
  });

  testWidgets('K13: Haferflocken selected: the drawing stays visible and a '
      'check mark sits on its upper right corner', (tester) async {
    await _open(tester);
    await tester.tap(rowOf('hafer'));
    await settle(tester);

    expectIconOnly(rowOf('hafer'), 'muesli');
    expect(
      _hasCornerIcon(tester, _checkIcons),
      isTrue,
      reason: 'a small check mark on the corner of the drawn icon',
    );
  });

  testWidgets('K13: Haferflocken tapped again: the check mark turns back '
      'into the empty circle, the drawing stays', (tester) async {
    await _open(tester);
    await tester.tap(rowOf('hafer'));
    await settle(tester);
    await tester.tap(rowOf('hafer'));
    await settle(tester);

    expectIconOnly(rowOf('hafer'), 'muesli');
    expect(_hasCornerIcon(tester, _checkIcons), isFalse);
    expect(_hasCornerCircle(tester), isTrue);
  });
}
