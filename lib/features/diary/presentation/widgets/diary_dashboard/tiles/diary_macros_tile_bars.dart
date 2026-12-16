import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_dashboard_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/models/diary_macro_tile_view.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_line.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_macro_text.dart';

/// The macros as three thin lines: side by side with their letters in one
/// row, stacked with their names in two.
class DiaryMacrosBarsLayout extends StatelessWidget {
  /// Creates the bars of [macros].
  const new({required this.macros, required this.size, super.key});

  /// The three macros.
  final List<DiaryMacroTileView> macros;

  /// Size of the tile.
  final DiaryTileSize size;

  @override
  Widget build(BuildContext context) {
    final sideBySide = size.rows == 1;
    // Shrinks while the tile grows into its second row, and with very
    // large text.
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = sideBySide
            ? (constraints.maxWidth - 2 * AppSpacing.xs) / 3
            : constraints.maxWidth;
        final names = diaryMacroNames(
          context,
          macros,
          maxWidth: width * AppDashboard.macroNameShare,
          style: diaryMacroNameStyle(context),
          // Side by side, only a full row has room for the full names.
          allowFull: !sideBySide || size.columns == DiaryTileSize.s4x1.columns,
        );
        // At large text the names share one width, so the grams share one
        // room.
        final nameWidth = diaryMacroNameWidth(context, names);
        final valueWidth = diaryMacroValueWidth(context, macros);
        final bars = [
          for (final (index, macro) in macros.indexed)
            _Bar(
              macro: macro,
              name: names[index],
              nameMinWidth: nameWidth,
              nameMaxWidth: width * AppDashboard.macroNameShare,
              valueWidth: valueWidth,
            ),
        ];

        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: BoxConstraints.tightFor(width: constraints.maxWidth)
                .copyWith(minHeight: constraints.maxHeight),
            child: sideBySide
                ? Row(
                    spacing: AppSpacing.xs,
                    children: [for (final bar in bars) Expanded(child: bar)],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: bars,
                  ),
          ),
        );
      },
    );
  }
}

/// One macro's name and grams above its line.
class _Bar extends StatelessWidget {
  const new({
    required this.macro,
    required this.name,
    required this.nameMinWidth,
    required this.nameMaxWidth,
    required this.valueWidth,
  });

  final DiaryMacroTileView macro;
  final String name;

  /// Width of the widest name, or 0.
  final double nameMinWidth;

  /// The name keeps its width; the grams shrink into the rest.
  final double nameMaxWidth;

  /// The shared size of the grams.
  final double? valueWidth;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xxs,
    children: [
      Row(
        spacing: AppSpacing.xs,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: math.min(nameMinWidth, nameMaxWidth),
              maxWidth: nameMaxWidth,
            ),
            child: DiaryMacroName(
              name,
              label: macro.label,
              color: macro.labelColor,
            ),
          ),
          Expanded(child: DiaryMacroValue(macro, sharedWidth: valueWidth)),
        ],
      ),
      DiaryBudgetLine(
        eaten: macro.eaten,
        planned: macro.planned,
        target: macro.target,
        scaleKcal: macro.scale,
        compact: true,
        eatenColor: macro.eatenColor,
      ),
    ],
  );
}
