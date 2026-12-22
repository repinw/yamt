// D38 (Look) of lib/features/diary/CRITERIA.md (#1061): in edit mode the
// content of an edge-to-edge tile keeps a clear gap of at least 8 dp to the
// inner edge of its outline, left and right; the outline stays on screen;
// the same when selected and in a stack. A tile with a card keeps its outline
// on its box; the food list in "Balken" is such a tile since 2026-12-22.
import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

/// The gap, in dp, that D38 asks for (the user's proposal of 2026-12-19).
const _gap = 8.0;

/// The stroke of the outline, as drawn (D10, "thin outline"); only used to
/// find the inner edge of the painted border.
const _stroke = 1.5;

Future<void> _pump(
  WidgetTester tester, {
  required List<DiaryTilePlacement> tiles,
  required String hold,
  List<String> bare = const [],
}) async {
  final harness = dashboardDay();
  await harness.preferences.setString(
    savedLayoutKey,
    jsonEncode(
      DiaryDashboardLayout(
        tiles: tiles,
        hidden: const [],
        noBackground: bare,
      ).toJson(),
    ),
  );
  await harness.pumpDiary(tester);
  await holdTile(tester, hold);
  expect(inEditMode(), isTrue, reason: 'the setup: edit mode');
}

Finder _outlineIn(String id) => find.descendant(
  of: tileSlot(id),
  matching: find.byKey(TileEditKeys.outline),
);

/// Left and right edge of everything the tile shows: its box and its texts,
/// icons and images, outside the outline, frame, dots and dim layer.
List<(String, Rect)> _content(WidgetTester tester, String id) {
  final foreign = [
    TileEditKeys.outline,
    TileEditKeys.frame,
    TileEditKeys.stackDots,
    TileEditKeys.dim,
  ];
  bool isForeign(Element element) {
    var found = false;
    element.visitAncestorElements((ancestor) {
      if (foreign.contains(ancestor.widget.key)) {
        found = true;
        return false;
      }
      return true;
    });
    return found;
  }

  final content = <(String, Rect)>[('the tile box', slotRect(tester, id))];
  for (final element
      in find
          .descendant(of: tileSlot(id), matching: find.byType(RichText))
          .evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final text = paragraph.text.toPlainText();
    if (text.trim().isEmpty || isForeign(element)) {
      continue;
    }
    content.add(('"$text"', lettersRect(paragraph)));
  }
  final foodImages = find.descendant(
    of: tileSlot(id),
    matching: find.byWidgetPredicate((w) {
      final key = w.key;
      if (key is! ValueKey<String>) return false;
      final value = key.value;
      return value.startsWith('diary-meal-image-') &&
          !value.contains('-row-') &&
          !value.contains('-more-') &&
          !value.contains('-frame-');
    }),
  );
  for (var i = 0; i < foodImages.evaluate().length; i += 1) {
    content.add((
      'an image of the food list',
      tester.getRect(foodImages.at(i)),
    ));
  }
  for (final type in [Icon, Image]) {
    for (final element
        in find
            .descendant(of: tileSlot(id), matching: find.byType(type))
            .evaluate()) {
      if (!isForeign(element)) {
        content.add((
          'a ${type.toString().toLowerCase()}',
          tester.getRect(find.byWidget(element.widget)),
        ));
      }
    }
  }
  return content;
}

void _expectGapAndOnScreen(WidgetTester tester, String id) {
  final outline = tester.getRect(_outlineIn(id).first);
  final inner = outline.deflate(_stroke);
  final screen =
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  var minLeft = double.infinity;
  var minRight = double.infinity;
  for (final (_, rect) in _content(tester, id)) {
    minLeft = minLeft < rect.left - inner.left
        ? minLeft
        : rect.left - inner.left;
    minRight = minRight < inner.right - rect.right
        ? minRight
        : inner.right - rect.right;
  }
  expect(
    minLeft,
    greaterThanOrEqualTo(_gap),
    reason: '${tileNames[id]}: left gap $minLeft dp (outline $outline)',
  );
  expect(
    minRight,
    greaterThanOrEqualTo(_gap),
    reason: '${tileNames[id]}: right gap $minRight dp (outline $outline)',
  );
  expect(
    screen.contains(outline.topLeft) && screen.contains(outline.bottomRight),
    isTrue,
    reason: 'the outline $outline lies on screen $screen',
  );
  final frame = frameIn(id);
  if (frame.evaluate().isNotEmpty) {
    final rect = tester.getRect(frame.first);
    expect(
      screen.contains(rect.topLeft) && screen.contains(rect.bottomRight),
      isTrue,
      reason: 'the selection frame $rect lies on screen $screen',
    );
  }
}

void main() {
  // Since 2026-12-22 only the view "Liste" is an edge-to-edge tile; "Balken"
  // stands in a card and keeps its outline on its box (M53, below).
  for (final selected in [false, true]) {
    testWidgets('D38: Essensliste, view "Balken", in edit mode'
        '${selected ? ', selected' : ''}: the outline lies on the box of its '
        'card, like a tile with a card (M53)', (tester) async {
      await _pump(
        tester,
        tiles: [
          place(DiaryTileIds.week),
          place(DiaryTileIds.entries, mode: FoodListView.bars.id),
        ],
        hold: selected ? DiaryTileIds.entries : DiaryTileIds.week,
      );

      final outline = tester.getRect(_outlineIn(DiaryTileIds.entries).first);
      final card = tester.getRect(find.byKey(MealBarKeys.card));
      expect(outline.left, closeTo(card.left, 2), reason: 'left');
      expect(outline.right, closeTo(card.right, 2), reason: 'right');
      expect(outline.top, lessThanOrEqualTo(card.top + 0.5));
      expect(outline.bottom, greaterThanOrEqualTo(card.bottom - 0.5));
      final screen =
          Offset.zero &
          (tester.view.physicalSize / tester.view.devicePixelRatio);
      expect(screen.contains(outline.topLeft), isTrue);
      expect(screen.contains(outline.bottomRight), isTrue);
    });
  }

  for (final view in [FoodListView.list]) {
    testWidgets('D38: Essensliste, view "${view.label}", in edit mode, not '
        'selected: 8 dp between its content and the outline, left and '
        'right', (tester) async {
      await _pump(
        tester,
        tiles: [
          place(DiaryTileIds.week),
          place(DiaryTileIds.entries, mode: view.id),
        ],
        hold: DiaryTileIds.week,
      );
      expect(frameIn(DiaryTileIds.entries), findsNothing);

      _expectGapAndOnScreen(tester, DiaryTileIds.entries);
    });

    testWidgets('D38: Essensliste, view "${view.label}", selected: the same '
        'gap, outline and frame on screen', (tester) async {
      await _pump(
        tester,
        tiles: [
          place(DiaryTileIds.week),
          place(DiaryTileIds.entries, mode: view.id),
        ],
        hold: DiaryTileIds.entries,
      );
      expect(frameIn(DiaryTileIds.entries), findsOneWidget);

      _expectGapAndOnScreen(tester, DiaryTileIds.entries);
    });
  }

  testWidgets('D38: the week tile without background: the same gap', (
    tester,
  ) async {
    await _pump(
      tester,
      tiles: [place(DiaryTileIds.week), place(DiaryTileIds.entries)],
      bare: const [DiaryTileIds.week],
      hold: DiaryTileIds.entries,
    );

    _expectGapAndOnScreen(tester, DiaryTileIds.week);
  });

  testWidgets('D38: the week tile without background, selected: the same '
      'gap', (tester) async {
    await _pump(
      tester,
      tiles: [place(DiaryTileIds.week), place(DiaryTileIds.entries)],
      bare: const [DiaryTileIds.week],
      hold: DiaryTileIds.week,
    );
    expect(frameIn(DiaryTileIds.week), findsOneWidget);

    _expectGapAndOnScreen(tester, DiaryTileIds.week);
  });

  testWidgets('D38: a stack of two tiles without background: the same gap', (
    tester,
  ) async {
    await _pump(
      tester,
      tiles: [
        place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
        place(DiaryTileIds.entries),
      ],
      bare: const [DiaryTileIds.steps, DiaryTileIds.week],
      hold: DiaryTileIds.steps,
    );
    expect(dotCount(tester, DiaryTileIds.steps), 2, reason: 'a stack');

    _expectGapAndOnScreen(tester, DiaryTileIds.steps);
  });

  testWidgets('D38: a tile with its card keeps its outline on its box', (
    tester,
  ) async {
    await _pump(
      tester,
      tiles: [place(DiaryTileIds.week), place(DiaryTileIds.weight)],
      hold: DiaryTileIds.weight,
    );

    final slot = slotRect(tester, DiaryTileIds.week);
    final outline = tester.getRect(_outlineIn(DiaryTileIds.week).first);
    expect(outline.left, closeTo(slot.left, 0.5));
    expect(outline.right, closeTo(slot.right, 0.5));
  });
}
