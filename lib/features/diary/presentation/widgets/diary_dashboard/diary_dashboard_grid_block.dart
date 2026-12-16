import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_packing.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';

/// Cell sizes of the dashboard grid at one width.
@immutable
class DiaryDashboardMetrics {
  /// Metrics for a grid [width] wide at [textScaler].
  factory of(double width, TextScaler textScaler) {
    const gaps = AppDashboard.gap * (diaryDashboardColumns - 1);
    final cell = (width - gaps) / diaryDashboardColumns;
    final scaler = textScaler.clamp(
      maxScaleFactor: AppDashboard.maxRowTextScale,
    );
    return DiaryDashboardMetrics._(
      cell,
      scaler.scale(cell),
      scaler.scale(cell * AppDashboard.rowAspect),
    );
  }

  const new _(this.cellWidth, this.rowHeight, this.lowRowHeight);

  /// Width of one cell.
  final double cellWidth;

  /// Height of a row that holds no full-width tile of one row; it grows with
  /// the text scale.
  final double rowHeight;

  /// Height of a row that a full-width tile of one row fills alone; it is
  /// lower than [rowHeight], so that tile is a flat strip, and grows with the
  /// text scale.
  final double lowRowHeight;

  /// Width of [columns] cells with the gaps between them.
  double width(int columns) =>
      columns * cellWidth + (columns - 1) * AppDashboard.gap;

  /// Height of [rows] rows of [rowHeight] with the gaps between them.
  double height(int rows) => rows * rowHeight + (rows - 1) * AppDashboard.gap;

  /// Height of a tile of [size], which is not wide.
  double heightOf(DiaryTileSize size) =>
      size == DiaryTileSize.s4x1 ? lowRowHeight : height(size.rows!);

  /// Where each row of [block] starts, and the height of the block. A row
  /// that a full-width tile of one row fills is low; every other row is as
  /// high as a cell is wide.
  ({List<double> tops, double height}) rowsOf(DiaryGridBlock block) {
    final tops = <double>[];
    var top = 0.0;
    for (var row = 0; row < block.rows; row++) {
      tops.add(top);
      final low = block.tiles.any(
        (t) => t.row == row && t.placement.size == DiaryTileSize.s4x1,
      );
      top += (low ? lowRowHeight : rowHeight) + AppDashboard.gap;
    }
    return (tops: tops, height: top - AppDashboard.gap);
  }

  /// Cells a drag of [span] from a tile's corner covers, as fractions. Rows
  /// count as [rowHeight] high: the low row of a full-width tile reads a
  /// little under one, which still snaps to one row.
  ({double columns, double rows}) cellsOf(Offset span) => (
    columns: (span.dx + AppDashboard.gap) / (cellWidth + AppDashboard.gap),
    rows: (span.dy + AppDashboard.gap) / (rowHeight + AppDashboard.gap),
  );
}

/// Tiles of fixed size in their cells; they slide when the layout changes.
class DiaryDashboardGridBlock extends StatelessWidget {
  /// Creates the block.
  const new({
    required this.block,
    required this.metrics,
    required this.slotBuilder,
    this.menuAfterRow,
    super.key,
  });

  /// The packed tiles.
  final DiaryGridBlock block;

  /// Cell sizes.
  final DiaryDashboardMetrics metrics;

  /// Builds the slot of one tile.
  final Widget Function(DiaryTilePlacement placement) slotBuilder;

  /// The last row of the tile whose menu is open, or null without a menu.
  /// The rows below it move down by the menu's room, so the menu covers no
  /// tile.
  final int? menuAfterRow;

  @override
  Widget build(BuildContext context) {
    final menuRow = menuAfterRow;
    final rows = metrics.rowsOf(block);
    return AnimatedContainer(
      duration: AppDashboard.reflow,
      curve: Curves.easeOutCubic,
      height: rows.height + (menuRow == null ? 0 : AppDashboard.menuRoom),
      // The frame of a selected tile reaches past its cell, so the stack does
      // not clip.
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final packed in block.tiles)
            AnimatedPositionedDirectional(
              key: ValueKey(packed.placement.id),
              duration: AppDashboard.reflow,
              curve: Curves.easeOutCubic,
              start: packed.column * (metrics.cellWidth + AppDashboard.gap),
              top:
                  rows.tops[packed.row] +
                  (menuRow != null && packed.row > menuRow
                      ? AppDashboard.menuRoom
                      : 0),
              width: metrics.width(packed.placement.size.columns),
              height: metrics.heightOf(packed.placement.size),
              child: slotBuilder(packed.placement),
            ),
        ],
      ),
    );
  }
}
