import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The tiles under a step of the guide, one per line the AI assigned to it:
/// the line's picture ([KochmodusLinePicture]), its amount in this cooking with
/// its food's name ("4 EL Öl", the strongest text), its weight ("≈ 80 g" while
/// it is estimated, none where the amount says it already) and its state
/// ("wiegen" while the weight is only a guess, "statt 2 EL" when the cook said
/// another amount than the recipe's), and under them the tip that a tap or a
/// said amount sets what the cook takes. A tap opens "Wiegen" of the line,
/// also of a left-out one, unless nothing can be weighed on it.
class KochmodusStepTiles extends StatelessWidget {
  /// Creates the tiles of [lines] for the cooking of [target].
  const new({required this.target, required this.lines, super.key});

  /// Key of the tile of the line [lineId].
  static ValueKey<String> tileKey(String lineId) =>
      ValueKey<String>('cook-step-tile-$lineId');

  /// What the page cooks; actions go to its controller.
  final KochmodusTarget target;

  /// The lines of the step, in the order the AI gave them; never empty.
  final List<KochmodusLineView> lines;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            // Large text gets fewer, wider tiles.
            final columns =
                MediaQuery.textScalerOf(context).scale(1) > kochmodusLargeText
                ? AppGraphit.stepTileColumnsLargeText
                : AppGraphit.stepTileColumns;
            final column =
                (constraints.maxWidth - AppSpacing.xs * (columns - 1)) /
                columns;
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final line in lines)
                  _Tile(
                    target: target,
                    line: line,
                    column: column,
                    row: constraints.maxWidth,
                  ),
              ],
            );
          },
        ),
        Text(
          AppLocalizations.of(context)!.kochmodusStepTilesTip,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}

// The tile of [line]: [column] wide, or wider, up to the whole [row], where a
// word needs more ("weggelassen", a long food name), so that no word breaks.
class _Tile extends StatelessWidget {
  const new({
    required this.target,
    required this.line,
    required this.column,
    required this.row,
  });

  final KochmodusTarget target;
  final KochmodusLineView line;
  final double column;
  final double row;

  @override
  Widget build(BuildContext context) {
    final texts = kochmodusTileTexts(AppLocalizations.of(context)!, line);
    final styles = _tileStyles(
      context,
      toWeigh:
          texts.state == AppLocalizations.of(context)!.kochmodusTileWeighState,
    );
    final word = _widestPart(context, texts, styles);
    final width = math.min(row, math.max(column, word));
    // A left-out line opens the sheet too, to add it again. A line that does
    // not count by its text, such as salt, has nothing to weigh.
    final weighable =
        !line.entryMissing &&
        !line.needsOtherFood &&
        !(line.settlement is LineIgnored && line.notCounted);
    return SizedBox(
      width: width,
      child: AppInkWell(
        key: KochmodusStepTiles.tileKey(line.id),
        onTap: weighable
            ? () => unawaited(KochmodusActionFlow.weigh(context, target, line))
            : null,
        child: Column(
          spacing: AppSpacing.xxs,
          children: [
            KochmodusLinePicture(line: line, size: AppGraphit.stepTileSymbol),
            _TileColumn(
              texts: texts,
              styles: styles,
              maxWidth: math.max(width, word),
            ),
          ],
        ),
      ),
    );
  }
}

typedef _TileStyles = ({TextStyle? title, TextStyle? weight, TextStyle? state});

// Amount and name are the strongest text of a tile, by weight and ink.
_TileStyles _tileStyles(BuildContext context, {required bool toWeigh}) {
  final colors = FoodLabelColors.of(context);
  final textTheme = Theme.of(context).textTheme;
  return (
    title: context
        .graphitNameOn(textTheme.labelLarge)
        ?.copyWith(color: colors.ink),
    weight: textTheme.bodySmall?.copyWith(color: colors.muted),
    // "wiegen" is no warning: it reads like the other small text.
    state: textTheme.bodySmall?.copyWith(
      color: toWeigh ? colors.muted : colors.ink,
    ),
  );
}

// The width of the widest part of the texts that cannot break.
double _widestPart(
  BuildContext context,
  KochmodusTileTexts texts,
  _TileStyles styles,
) => [
  for (final (text, style) in [
    (texts.title, styles.title),
    (texts.weight, styles.weight),
    (texts.state, styles.state),
  ])
    for (final part in text?.split(' ') ?? const <String>[])
      measureTextWidth(context, part, style).ceilToDouble(),
].reduce(math.max);

// The texts of a tile under its picture.
class _TileColumn extends StatelessWidget {
  const new({
    required this.texts,
    required this.styles,
    required this.maxWidth,
  });

  final KochmodusTileTexts texts;
  final _TileStyles styles;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // Shrinks only where not even the whole row holds a word, at a very
    // large text size on a narrow phone.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xxs,
          children: [
            for (final (text, style) in [
              (texts.title, styles.title),
              (texts.weight, styles.weight),
              (texts.state, styles.state),
            ])
              if (text != null)
                Text(text, textAlign: TextAlign.center, style: style),
          ],
        ),
      ),
    );
  }
}
