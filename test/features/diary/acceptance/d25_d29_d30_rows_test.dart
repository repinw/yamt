// D25 (row heights), D29, D30 of lib/features/diary/CRITERIA.md (#1061):
// only a row that a 4×1 tile fills is lower; the macros and meals tiles at
// 4×1 keep their content in that lower row on grids 288 dp wide or wider.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

import 'acceptance_harness.dart';
import 'tile_edit_harness.dart';

/// Sets the view so that the dashboard (the grid) is [width] dp wide.
Future<void> _gridWidth(WidgetTester tester, double width) async {
  final ratio = tester.view.devicePixelRatio;
  for (var i = 0; i < 4; i += 1) {
    final view = tester.view.physicalSize.width / ratio;
    final diff = width - dashboardRect(tester).width;
    if (diff.abs() < 0.01) {
      break;
    }
    tester.view.physicalSize = Size((view + diff) * ratio, 4000);
    await settle(tester);
  }
  expect(dashboardRect(tester).width, closeTo(width, 0.5));
}

/// Pumps the diary with only [tiles] on a grid [width] dp wide.
Future<void> _pumpOnly(
  WidgetTester tester,
  List<DiaryTilePlacement> tiles, {
  double? width,
}) async {
  final harness = dashboardDay();
  await saveLayout(
    harness,
    tiles: tiles,
    hidden: <String>[
      for (final id in <String>[
        DiaryTileIds.budget,
        DiaryTileIds.week,
        DiaryTileIds.steps,
        DiaryTileIds.kcal,
        DiaryTileIds.weight,
        DiaryTileIds.entries,
      ])
        if (!tiles.any((t) => t.id == id)) id,
    ],
  );
  await harness.pumpDiary(tester);
  if (width != null) {
    await _gridWidth(tester, width);
  }
}

/// The texts inside the slot of [id].
List<(String, Rect)> _texts(WidgetTester tester, String id) => [
  for (final element
      in find
          .descendant(of: tileSlot(id), matching: find.byType(Text))
          .evaluate())
    (
      _plain(element.widget as Text),
      tester.getRect(find.byWidget(element.widget).first),
    ),
];

String _plain(Text text) => text.data ?? text.textSpan?.toPlainText() ?? '';

/// Every text of [id] lies inside its slot, and no two texts overlap. (The
/// test font is wider than the app's, so a name may be shortened with "…"
/// here; that is not asserted.)
void _expectInsideNoOverlap(WidgetTester tester, String id) {
  final slot = slotRect(tester, id);
  final texts = find.descendant(of: tileSlot(id), matching: find.byType(Text));
  final shown = <(String, Rect)>[];
  for (final element in texts.evaluate()) {
    final text = _plain(element.widget as Text);
    final finder = find.byWidget(element.widget).first;
    final rect = tester.getRect(finder);
    expect(
      slot.inflate(0.5).contains(rect.topLeft) &&
          slot.inflate(0.5).contains(rect.bottomRight),
      isTrue,
      reason: '"$text" $rect sticks out of $slot',
    );
    shown.add((text, rect));
  }
  for (var i = 0; i < shown.length; i += 1) {
    for (var j = i + 1; j < shown.length; j += 1) {
      final overlap = shown[i].$2.intersect(shown[j].$2);
      expect(
        overlap.width > 0.5 && overlap.height > 0.5,
        isFalse,
        reason: '"${shown[i].$1}" overlaps "${shown[j].$1}"',
      );
    }
  }
}

void main() {
  group('D25 rows', () {
    // A 2×1 tile is one cell high and about two cells wide (the gap between
    // cells is a few dp): its height is the cell width.
    double cellOf(WidgetTester tester, String id) {
      final slot = slotRect(tester, id);
      expect(
        slot.height,
        inInclusiveRange(slot.width / 2 - 12, slot.width / 2 + 0.5),
        reason: '${tileNames[id]} 2×1 is square-celled',
      );
      return slot.height;
    }

    testWidgets('D25: a row with a 4×1 tile is 0.8 of a cell high, the rows '
        'of 1×1 and 2×1 tiles stay square', (tester) async {
      await _pumpOnly(tester, [
        place(DiaryTileIds.kcal, mode: DiaryTileModes.number),
        place(DiaryTileIds.weight),
        place(DiaryTileIds.week),
        place(DiaryTileIds.steps),
      ]);

      final cell = cellOf(tester, DiaryTileIds.kcal);
      expect(slotRect(tester, DiaryTileIds.weight).height, closeTo(cell, 0.5));
      for (final id in [DiaryTileIds.week, DiaryTileIds.steps]) {
        expect(
          slotRect(tester, id).height,
          closeTo(0.8 * cell, 2),
          reason: '${tileNames[id]} 4×1 is 0.8 of a cell',
        );
      }
    });

    testWidgets('D25: a 4×1 tile among small tiles lowers only its own '
        'row; the rows before and after it are square', (tester) async {
      await _pumpOnly(tester, [
        place(DiaryTileIds.kcal, mode: DiaryTileModes.number),
        place(DiaryTileIds.weight),
        place(DiaryTileIds.week),
        place(DiaryTileIds.tdee, size: DiaryTileSize.s2x1),
        place(DiaryTileIds.dayType, size: DiaryTileSize.s2x1),
      ]);

      final cell = cellOf(tester, DiaryTileIds.kcal);
      final week = slotRect(tester, DiaryTileIds.week);
      expect(week.height, closeTo(0.8 * cell, 2));
      expect(slotRect(tester, DiaryTileIds.tdee).height, closeTo(cell, 0.5));
      expect(slotRect(tester, DiaryTileIds.dayType).height, closeTo(cell, 0.5));
      expect(
        slotRect(tester, DiaryTileIds.tdee).top,
        greaterThanOrEqualTo(week.bottom - 1),
        reason: 'the small tiles come after the low row',
      );
    });

    testWidgets('D25: a 2×2 tile spans two square rows, also beside a '
        'half-width tile', (tester) async {
      await _pumpOnly(tester, [
        place(DiaryTileIds.kcal, size: DiaryTileSize.s2x2),
        place(DiaryTileIds.weight, column: 2),
      ]);

      final cell = slotRect(tester, DiaryTileIds.weight).height;
      final big = slotRect(tester, DiaryTileIds.kcal);
      expect(big.height, inInclusiveRange(2 * cell - 0.5, 2 * cell + 16));
    });

    testWidgets('D25: a 4×1 stack is a low row too', (tester) async {
      await _pumpOnly(tester, [
        place(DiaryTileIds.weight),
        place(DiaryTileIds.steps, stack: const [DiaryTileIds.week]),
      ]);

      final cell = cellOf(tester, DiaryTileIds.weight);
      expect(
        slotRect(tester, DiaryTileIds.steps).height,
        closeTo(0.8 * cell, 2),
      );
    });

    testWidgets('D25: a half-width tile is square, not lower than a cell '
        'is wide', (tester) async {
      await _pumpOnly(tester, [place(DiaryTileIds.weight)]);

      final weight = slotRect(tester, DiaryTileIds.weight);
      expect(weight.height, greaterThanOrEqualTo(weight.width / 2 - 12));
    });

    testWidgets(
      'D25: "Nährwerte" 2×1 "Zahlen" on a 288 dp grid shows E, K and F '
      'with their grams',
      (tester) async {
        await _pumpOnly(tester, [
          place(
            DiaryTileIds.macros,
            size: DiaryTileSize.s2x1,
            mode: DiaryTileModes.numbers,
          ),
        ], width: 288);

        final texts = _texts(tester, DiaryTileIds.macros);
        for (final letter in ['E', 'K', 'F']) {
          expect(
            texts.where((t) => t.$1 == letter),
            hasLength(1),
            reason: 'letter $letter',
          );
        }
        expect(
          texts.where((t) => RegExp(r'^\d+ g$').hasMatch(t.$1)),
          hasLength(3),
          reason: 'three gram numbers',
        );
        _expectInsideNoOverlap(tester, DiaryTileIds.macros);
      },
    );
  });

  group('D29', () {
    for (final width in [288.0, 311.0, 328.0, 536.0]) {
      testWidgets('D29: "Nährwerte" 4×1 "Balken" on a ${width.toInt()} dp grid '
          'shows three names with grams, none over another or cut off', (
        tester,
      ) async {
        await _pumpOnly(tester, [
          place(
            DiaryTileIds.macros,
            size: DiaryTileSize.s4x1,
            mode: DiaryTileModes.bars,
          ),
        ], width: width);

        final texts = _texts(tester, DiaryTileIds.macros);
        for (final name in ['Eiweiß', 'Kohlenh.', 'Fett']) {
          expect(
            texts.where((t) => t.$1 == name),
            hasLength(1),
            reason: 'name $name',
          );
        }
        expect(
          texts.where((t) => RegExp(r'^\d+ g$').hasMatch(t.$1)),
          hasLength(3),
          reason: 'three gram numbers',
        );
        _expectInsideNoOverlap(tester, DiaryTileIds.macros);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('D30', () {
    for (final width in [288.0, 311.0, 328.0, 536.0]) {
      testWidgets('D30: "Nährwerte" 4×1 "Zahlen" on a ${width.toInt()} dp grid '
          'shows each macro with its grams, none dropped or cut off', (
        tester,
      ) async {
        await _pumpOnly(tester, [
          place(
            DiaryTileIds.macros,
            size: DiaryTileSize.s4x1,
            mode: DiaryTileModes.numbers,
          ),
        ], width: width);

        final texts = _texts(tester, DiaryTileIds.macros);
        expect(
          texts.where((t) => RegExp(r'^\d+ g$').hasMatch(t.$1)),
          hasLength(3),
          reason: 'three gram numbers',
        );
        // The criterion names the letters E, K, F; master showed the
        // names at 4×1. Either form counts as the macro's mark.
        for (final mark in [
          ['E', 'Eiweiß'],
          ['K', 'Kohlenh.', 'Kohlenhydrate'],
          ['F', 'Fett'],
        ]) {
          expect(
            texts.where((t) => mark.contains(t.$1)),
            hasLength(1),
            reason: 'mark ${mark.first}',
          );
        }
        _expectInsideNoOverlap(tester, DiaryTileIds.macros);
        expect(tester.takeException(), isNull);
      });

      testWidgets('D30: "Mahlzeiten" 4×1 "Liste" on a ${width.toInt()} dp '
          'grid shows each meal name with its kcal number, none dropped or '
          'cut off', (tester) async {
        await _pumpOnly(tester, [
          place(
            DiaryTileIds.meals,
            size: DiaryTileSize.s4x1,
            mode: DiaryTileModes.list,
          ),
        ], width: width);

        final texts = _texts(tester, DiaryTileIds.meals);
        for (final name in [
          'Frühstück',
          'Mittagessen',
          'Abendessen',
          'Snack',
        ]) {
          expect(
            texts.where((t) => t.$1 == name),
            hasLength(1),
            reason: 'meal $name',
          );
        }
        // Today: 800 kcal at lunch, nothing at the other meals.
        expect(texts.where((t) => t.$1 == '800'), hasLength(1));
        expect(texts.where((t) => t.$1 == '0'), hasLength(3));
        _expectInsideNoOverlap(tester, DiaryTileIds.meals);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
