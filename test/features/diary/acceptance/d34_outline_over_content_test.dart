// D34 of lib/features/diary/CRITERIA.md (#1061): in edit mode the thin outline
// of a tile (and the frame of the selected one) never covers or cuts its
// content.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

/// The width, in dp, that an outline's stroke may take inside its box.
const _stroke = 1.5;

/// The drawn texts and symbols inside the slot of [id], outside the
/// outline, the frame, the dots and the dim layer.
List<(String, Rect)> _content(WidgetTester tester, String id) {
  final slot = tileSlot(id).first;
  bool inside(Element element, ValueKey<String> key) {
    var found = false;
    element.visitAncestorElements((ancestor) {
      if (ancestor.widget.key == key) {
        found = true;
        return false;
      }
      return ancestor.widget != slot.evaluate().first.widget;
    });
    return found;
  }

  final foreign = [
    TileEditKeys.outline,
    TileEditKeys.frame,
    TileEditKeys.stackDots,
    TileEditKeys.dim,
  ];
  final content = <(String, Rect)>[];
  for (final element
      in find
          .descendant(of: tileSlot(id), matching: find.byType(RichText))
          .evaluate()) {
    if (foreign.any((key) => inside(element, key))) {
      continue;
    }
    final text = (element.renderObject! as RenderParagraph).text.toPlainText();
    if (text.trim().isEmpty) {
      continue;
    }
    content.add((text, lettersRect(element.renderObject! as RenderParagraph)));
  }
  for (final element
      in find
          .descendant(of: tileSlot(id), matching: find.byType(Icon))
          .evaluate()) {
    if (foreign.any((key) => inside(element, key))) {
      continue;
    }
    content.add(('an icon', tester.getRect(find.byWidget(element.widget))));
  }
  return content;
}

Rect _outlineOf(WidgetTester tester, String id) => tester.getRect(
  find
      .descendant(of: tileSlot(id), matching: find.byKey(TileEditKeys.outline))
      .first,
);

void _expectOutlineClear(
  WidgetTester tester,
  String id, {
  double stroke = _stroke,
  bool Function(String what)? only,
}) {
  final outline = _outlineOf(tester, id);
  final clear = outline.deflate(stroke);
  final content = [
    for (final item in _content(tester, id))
      if (only == null || only(item.$1)) item,
  ];
  expect(content, isNotEmpty, reason: '${tileNames[id]} shows something');
  for (final (what, rect) in content) {
    expect(
      rect.left >= clear.left - 0.01 &&
          rect.right <= clear.right + 0.01 &&
          rect.top >= clear.top - 0.01 &&
          rect.bottom <= clear.bottom + 0.01,
      isTrue,
      reason:
          '"$what" $rect of ${tileNames[id]} reaches the outline $outline '
          '(stroke $stroke dp)',
    );
  }
}

Future<void> _pumpEditMode(WidgetTester tester) async {
  await dashboardDay().pumpDiary(tester);
  await holdTile(tester, DiaryTileIds.week);
  expect(inEditMode(), isTrue);
}

void main() {
  testWidgets('D34: Essensliste with an entry, in edit mode: its kcal texts '
      'lie fully inside the outline', (tester) async {
    await _pumpEditMode(tester);

    expect(find.textContaining('800'), findsWidgets, reason: 'an entry');
    _expectOutlineClear(
      tester,
      DiaryTileIds.entries,
      only: (what) => what.contains('kcal'),
    );
  });

  testWidgets('D34: Essensliste in edit mode: no text of an entry touches '
      'the outline', (tester) async {
    await _pumpEditMode(tester);

    _expectOutlineClear(tester, DiaryTileIds.entries);
  });

  testWidgets('D34: every tile of the default dashboard keeps its text, '
      'numbers and symbols inside its outline', (tester) async {
    await _pumpEditMode(tester);

    for (final id in tileNames.keys) {
      if (tileSlot(id).evaluate().isEmpty || id == DiaryTileIds.entries) {
        continue;
      }
      _expectOutlineClear(tester, id);
    }
  });

  testWidgets('D34: the selected tile with its frame: its content lies '
      'inside its outline', (tester) async {
    await _pumpEditMode(tester);

    expect(frameIn(DiaryTileIds.week), findsOneWidget);
    _expectOutlineClear(tester, DiaryTileIds.week);
  });

  testWidgets('D34: a tile without background keeps its content inside its '
      'outline', (tester) async {
    await _pumpEditMode(tester);
    await tapMenuAction(tester, TileMenuAction.settings);
    await tester.tap(find.byKey(TileEditKeys.backgroundSwitch));
    await settle(tester);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);
    expect(
      find.descendant(
        of: tileSlot(DiaryTileIds.week),
        matching: find.byKey(TileEditKeys.background),
      ),
      findsNothing,
      reason: 'the setup: the background is off',
    );

    // The content of such a tile runs to the tile's edges (D31), so no
    // room for a stroke is demanded here; it must not stick out.
    _expectOutlineClear(tester, DiaryTileIds.week, stroke: 0);
  });
}
