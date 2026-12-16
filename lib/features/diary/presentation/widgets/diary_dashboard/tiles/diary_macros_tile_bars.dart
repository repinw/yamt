import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_budget_card_constants.dart';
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
        // The low row of a full-width tile has no room for the whole line:
        // the bar gives up the air around it and the texts take the height
        // that is left.
        final textHeight =
            size == DiaryTileSize.s4x1 &&
                constraints.maxHeight <
                    MediaQuery.textScalerOf(context)
                            .scale(AppDashboard.macroBarTextHeight) +
                        AppSpacing.xxs +
                        AppBudgetCard.macroLine
            ? math.max<double>(
                0,
                constraints.maxHeight -
                    AppSpacing.xxs -
                    AppDashboard.macroBarLowLine,
              )
            : null;
        final bars = [
          for (final (index, macro) in macros.indexed)
            _Bar(
              macro: macro,
              name: names[index],
              nameMinWidth: nameWidth,
              nameMaxWidth: width * AppDashboard.macroNameShare,
              valueWidth: valueWidth,
              textHeight: textHeight,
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
    required this.textHeight,
  });

  final DiaryMacroTileView macro;
  final String name;

  /// Width of the widest name, or 0.
  final double nameMinWidth;

  /// The name keeps its width; the grams shrink into the rest.
  final double nameMaxWidth;

  /// The shared size of the grams.
  final double? valueWidth;

  /// Height of the row of name and grams in a low row, where the line below
  /// it is cut down to its bar; null where both have their full height.
  final double? textHeight;

  @override
  Widget build(BuildContext context) {
    final text = Row(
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
    );
    final line = DiaryBudgetLine(
      eaten: macro.eaten,
      planned: macro.planned,
      target: macro.target,
      scaleKcal: macro.scale,
      compact: true,
      eatenColor: macro.eatenColor,
    );
    final height = textHeight;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxs,
      children: [
        if (height == null) ...[
          text,
          line,
        ] else ...[
          SizedBox(height: height, child: text),
          SizedBox(
            height: AppDashboard.macroBarLowLine,
            child: ClipRect(
              child: OverflowBox(
                maxHeight: AppBudgetCard.macroLine,
                child: line,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
