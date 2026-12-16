import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_packing.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_grid_block.dart';

DiaryTilePlacement _tile(String id, DiaryTileSize size) =>
    DiaryTilePlacement(id: id, size: size, mode: 'x');

DiaryPackedTile _at(String id, DiaryTileSize size, int column, int row) =>
    DiaryPackedTile(placement: _tile(id, size), column: column, row: row);

final _metrics = DiaryDashboardMetrics.of(296, TextScaler.noScaling);

void main() {
  group('DiaryDashboardMetrics', () {
    test('a row is a cell wide and a 4×1 row is 0.8 of that', () {
      expect(_metrics.rowHeight, closeTo(_metrics.cellWidth, 0.001));
      expect(_metrics.lowRowHeight, closeTo(0.8 * _metrics.cellWidth, 0.001));
    });

    test('heightOf: 4×1 is low, every other size keeps its square rows', () {
      expect(_metrics.heightOf(DiaryTileSize.s4x1), _metrics.lowRowHeight);
      expect(_metrics.heightOf(DiaryTileSize.s1x1), _metrics.rowHeight);
      expect(_metrics.heightOf(DiaryTileSize.s2x1), _metrics.rowHeight);
      expect(_metrics.heightOf(DiaryTileSize.s2x2), _metrics.height(2));
      expect(_metrics.heightOf(DiaryTileSize.s4x2), _metrics.height(2));
    });

    test('rowsOf: only the row that a 4×1 tile fills is low', () {
      final block = DiaryGridBlock(
        rows: 3,
        tiles: [
          _at('a', DiaryTileSize.s2x1, 0, 0),
          _at('b', DiaryTileSize.s2x1, 2, 0),
          _at('c', DiaryTileSize.s4x1, 0, 1),
          _at('d', DiaryTileSize.s2x1, 0, 2),
        ],
      );

      final rows = _metrics.rowsOf(block);

      const gap = AppDashboard.gap;
      expect(rows.tops[0], 0);
      expect(rows.tops[1], closeTo(_metrics.rowHeight + gap, 0.001));
      expect(
        rows.tops[2],
        closeTo(_metrics.rowHeight + _metrics.lowRowHeight + 2 * gap, 0.001),
      );
      expect(
        rows.height,
        closeTo(
          2 * _metrics.rowHeight + _metrics.lowRowHeight + 2 * gap,
          0.001,
        ),
      );
    });

    test('rowsOf: rows of a 2×2 and a 4×2 tile stay square', () {
      final block = DiaryGridBlock(
        rows: 2,
        tiles: [
          _at('a', DiaryTileSize.s2x2, 0, 0),
          _at('b', DiaryTileSize.s2x1, 2, 0),
        ],
      );

      expect(_metrics.rowsOf(block).height, closeTo(_metrics.height(2), 0.001));
    });

    test('rowsOf: a block of only 4×1 tiles is all low', () {
      final block = DiaryGridBlock(
        rows: 2,
        tiles: [
          _at('a', DiaryTileSize.s4x1, 0, 0),
          _at('b', DiaryTileSize.s4x1, 0, 1),
        ],
      );

      expect(
        _metrics.rowsOf(block).height,
        closeTo(2 * _metrics.lowRowHeight + AppDashboard.gap, 0.001),
      );
    });
  });

  group('DiaryDashboardGridBlock', () {
    final block = DiaryGridBlock(
      rows: 3,
      tiles: [
        _at('a', DiaryTileSize.s2x1, 0, 0),
        _at('b', DiaryTileSize.s2x1, 2, 0),
        _at('c', DiaryTileSize.s4x1, 0, 1),
        _at('d', DiaryTileSize.s2x1, 0, 2),
      ],
    );

    Future<void> pump(WidgetTester tester) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 296,
            child: DiaryDashboardGridBlock(
              block: block,
              metrics: _metrics,
              slotBuilder: (placement) =>
                  SizedBox.expand(key: ValueKey('slot-${placement.id}')),
            ),
          ),
        ),
      ),
    );

    testWidgets('a 4×1 tile among small tiles is low; the small tiles above '
        'and below it are square', (tester) async {
      await pump(tester);

      Rect rect(String id) => tester.getRect(find.byKey(ValueKey('slot-$id')));
      expect(rect('a').height, closeTo(_metrics.rowHeight, 0.01));
      expect(rect('b').height, closeTo(_metrics.rowHeight, 0.01));
      expect(rect('c').height, closeTo(_metrics.lowRowHeight, 0.01));
      expect(rect('c').width, closeTo(296, 0.01));
      expect(rect('d').height, closeTo(_metrics.rowHeight, 0.01));
      expect(rect('c').top, closeTo(rect('a').bottom + AppDashboard.gap, 0.01));
      expect(rect('d').top, closeTo(rect('c').bottom + AppDashboard.gap, 0.01));
    });

    testWidgets('nothing between the block and its tiles clips, so the '
        'frame of a tile in the first or the last column shows', (
      tester,
    ) async {
      await pump(tester);

      for (final id in ['a', 'b', 'c', 'd']) {
        find
            .byKey(ValueKey('slot-$id'))
            .evaluate()
            .single
            .visitAncestorElements((element) {
              if (element.widget is DiaryDashboardGridBlock) {
                return false;
              }
              final object = element.renderObject;
              if (object is RenderStack) {
                expect(object.clipBehavior, Clip.none, reason: 'stack of $id');
              }
              expect(
                object is RenderClipRect ||
                    object is RenderClipRRect ||
                    object is RenderClipPath ||
                    object is RenderClipOval,
                isFalse,
                reason: 'a clip above slot $id',
              );
              return true;
            });
      }
    });

    testWidgets('a frame drawn outside the slot of a first-column and of a '
        'last-column tile is painted', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 296,
              child: DiaryDashboardGridBlock(
                block: block,
                metrics: _metrics,
                slotBuilder: (placement) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: -4,
                      top: -4,
                      right: -4,
                      bottom: -4,
                      child: SizedBox(key: ValueKey('frame-${placement.id}')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final block0 = tester.getRect(find.byType(DiaryDashboardGridBlock));
      for (final id in ['a', 'b', 'c']) {
        final frame = tester.getRect(find.byKey(ValueKey('frame-$id')));
        expect(
          frame.left < block0.left || frame.right > block0.right,
          isTrue,
          reason: 'the frame of $id reaches past the block edge',
        );
      }
      // A clip above the block would cut it: the painted bounds hold it.
      final painted = tester.renderObject<RenderBox>(
        find.byKey(const ValueKey('frame-a')),
      );
      expect(painted.paintBounds, isNotNull);
      expect(tester.takeException(), isNull);
    });
  });
}
