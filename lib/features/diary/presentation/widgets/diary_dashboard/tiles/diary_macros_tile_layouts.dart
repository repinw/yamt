import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/models/diary_macro_tile_view.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_macro_text.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_macros_tile_bars.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_tile_caption.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_tile_number.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_tile_number_body.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_tile_ring.dart';

/// The inside of the macros tile at [size] in display mode [mode].
class DiaryMacrosTileLayout extends StatelessWidget {
  /// Creates the layout of [macros].
  const new({
    required this.macros,
    required this.size,
    required this.mode,
    super.key,
  });

  /// The three macros.
  final List<DiaryMacroTileView> macros;

  /// Size of the tile.
  final DiaryTileSize size;

  /// Id of the display mode.
  final String mode;

  @override
  Widget build(BuildContext context) => switch (mode) {
    DiaryTileModes.rings => _RingsLayout(macros: macros, size: size),
    DiaryTileModes.numbers => _NumbersLayout(macros: macros, size: size),
    _ => DiaryMacrosBarsLayout(macros: macros, size: size),
  };
}

/// The macros as three small rings with their letters inside; the values
/// sit beside them on a full row and under them on two rows.
class _RingsLayout extends StatelessWidget {
  const new({required this.macros, required this.size});

  /// The three macros.
  final List<DiaryMacroTileView> macros;

  /// Size of the tile.
  final DiaryTileSize size;

  @override
  Widget build(BuildContext context) {
    final valueWidth = diaryMacroValueWidth(context, macros);
    Widget ring(DiaryMacroTileView macro) => DiaryTileRing(
      eaten: macro.eaten,
      planned: macro.planned,
      target: macro.target,
      scale: macro.scale,
      eatenColor: macro.eatenColor,
      stroke: AppDashboard.ringStrokeSmall,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: DiaryMacroName(
          macro.letter,
          label: macro.label,
          color: macro.labelColor,
        ),
      ),
    );

    Widget item(DiaryMacroTileView macro) => switch (size) {
      DiaryTileSize.s2x1 => Center(child: ring(macro)),
      DiaryTileSize.s4x1 => LayoutBuilder(
        builder: (context, constraints) => Row(
          spacing: AppSpacing.xs,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * AppDashboard.macroNameShare,
              ),
              child: ring(macro),
            ),
            Expanded(
              child: DiaryMacroValue(
                macro,
                sharedWidth: valueWidth,
                alignment: AlignmentDirectional.centerStart,
              ),
            ),
          ],
        ),
      ),
      _ => Column(
        spacing: AppSpacing.xxs,
        children: [
          Expanded(child: Center(child: ring(macro))),
          DiaryMacroValue(
            macro,
            sharedWidth: valueWidth,
            alignment: AlignmentDirectional.center,
          ),
        ],
      ),
    };

    return Row(
      spacing: AppSpacing.xs,
      children: [for (final macro in macros) Expanded(child: item(macro))],
    );
  }
}

/// The macros as three numbers with their names under them; two full-width
/// rows add eaten of target.
class _NumbersLayout extends StatelessWidget {
  const new({required this.macros, required this.size});

  /// The three macros.
  final List<DiaryMacroTileView> macros;

  /// Size of the tile.
  final DiaryTileSize size;

  @override
  Widget build(BuildContext context) {
    // A third of two cells is too narrow for eaten of target.
    final withTotal = size == DiaryTileSize.s4x2;
    return LayoutBuilder(
      builder: (context, constraints) {
        final names = diaryMacroNames(
          context,
          macros,
          maxWidth: (constraints.maxWidth - 2 * AppSpacing.xs) / 3,
          style: DiaryTileCaption.styleOf(context),
          allowFull: size.columns == DiaryTileSize.s4x1.columns,
        );
        final valueWidth = DiaryTileNumber.sharedWidthOf(context, [
          for (final macro in macros) macro.value,
        ]);
        return Row(
          spacing: AppSpacing.xs,
          children: [
            for (final (index, macro) in macros.indexed)
              Expanded(
                child: DiaryTileNumberBody(
                  number: DiaryTileNumber(
                    macro.value,
                    sharedWidth: valueWidth,
                    color: macro.valueColor,
                    alignment: AlignmentDirectional.bottomStart,
                  ),
                  // A full-width tile may sit in a low row: the number shrinks
                  // to keep the name below it.
                  numberMinHeight: size.columns == DiaryTileSize.s4x1.columns
                      ? AppDashboard.lowNumberMinHeight
                      : AppDashboard.numberMinHeight,
                  captions: [
                    DiaryTileCaption(
                      names[index],
                      color: macro.labelColor,
                      semanticsLabel: macro.label,
                    ),
                    if (withTotal && macro.total != null)
                      DiaryTileCaption(macro.total!, wholeOnly: true),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
