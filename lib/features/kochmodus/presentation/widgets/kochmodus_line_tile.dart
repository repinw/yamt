import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/kochmodus/domain/line_note.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

// What a tile of a line on a step and on "Mise en place" have in common: the
// grid of equal columns, the round picture in its ring and the texts under it.

/// [children] in equal columns, row by row: three, two at a large text, and
/// with [atStep] four on a wide enough phone at the normal text size.
class KochmodusTileGrid extends StatelessWidget {
  /// Creates the grid of [children].
  const new({required this.children, this.atStep = false, super.key});

  /// The tiles, in reading order.
  final List<Widget> children;

  /// Whether the tiles stand under a step of the guide.
  final bool atStep;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final columns = scale > kochmodusLargeText
        ? AppGraphit.stepTileColumnsLargeText
        : atStep &&
              scale <= 1 &&
              MediaQuery.sizeOf(context).width >= AppGraphit.fourColumnsMinWidth
        ? AppGraphit.stepTileColumnsAtStep
        : AppGraphit.stepTileColumns;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xxs,
      children: [
        for (final row in children.slices(columns))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              for (var i = 0; i < columns; i++)
                Expanded(
                  child: i < row.length ? row[i] : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}

/// The picture of [line], round, in a ring. With [ticked] a circle at its
/// upper right says whether the line lies ready.
class KochmodusTilePicture extends StatelessWidget {
  /// Creates the picture of [line].
  const new({required this.line, this.ticked, super.key});

  /// The line.
  final KochmodusLineView line;

  /// Whether the line is ticked off; `null` for a tile without a circle.
  final bool? ticked;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    final ticked = this.ticked;
    final on = ticked ?? false;
    final ring = DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: on ? colors.accent : colors.rule,
          width: on ? AppGraphit.tileRingTickedWidth : AppGraphit.tileRingWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppGraphit.tileRingGap),
        // The circle is the frame; the picture brings no corners of its own.
        child: ClipOval(
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: KochmodusLinePicture(
              line: line,
              size: AppGraphit.tilePicture,
              fillsFrame: true,
            ),
          ),
        ),
      ),
    );
    if (ticked == null) return ring;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ring,
        Positioned(
          right: -AppGraphit.tileTickCircleOutset,
          top: -AppGraphit.tileTickCircleLift,
          child: Container(
            width: AppGraphit.tileTickCircle,
            height: AppGraphit.tileTickCircle,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? colors.accent : colors.paper,
              border: on
                  ? null
                  : Border.all(
                      color: colors.muted,
                      width: AppGraphit.tileTickCircleWidth,
                    ),
            ),
            child: on
                ? Icon(
                    Icons.check_rounded,
                    size: AppGraphit.tileTick,
                    color: colors.onAccent,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// The texts under the picture of a tile: the amount bold, the food's name, the
/// bracket at its end small ([splitLineNote]), then weight and state. A word
/// wider than the column shrinks.
class KochmodusTileText extends StatelessWidget {
  /// Creates the texts.
  const new({
    required this.texts,
    required this.leftOut,
    this.opens = false,
    super.key,
  });

  /// What the tile says.
  final KochmodusTileTexts texts;

  /// Whether the line is left out, which strikes amount and name through.
  final bool leftOut;

  /// Whether an arrow after the first text says that a tap opens a menu.
  final bool opens;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final l10n = AppLocalizations.of(context)!;
      final colors = FoodLabelColors.of(context);
      final textTheme = Theme.of(context).textTheme;
      final (:name, :note) = splitLineNote(texts.name);
      final title = textTheme.titleSmall?.copyWith(
        height: AppGraphit.tileLineHeight,
        color: leftOut ? colors.muted : colors.ink,
        decoration: leftOut ? TextDecoration.lineThrough : null,
      );
      final amountStyle = title?.copyWith(
        fontSize: AppGraphit.tileAmountSize,
        fontWeight: FontWeight.w700,
      );
      final nameStyle = title?.copyWith(fontWeight: FontWeight.w500);
      final small = textTheme.bodySmall?.copyWith(
        height: AppGraphit.tileLineHeight,
        color: colors.muted,
      );
      final width = constraints.maxWidth;
      // "nicht gewogen" is one expression: it shrinks before it breaks. Where
      // "nicht gewogen · ≈ 5 g" is wider than the column, the weight goes
      // below without the dot, so no line begins or ends with one.
      var weight = texts.weight == l10n.kochmodusRowNotCounted
          ? keepTogether(l10n.kochmodusRowNotCounted)
          : texts.weight;
      if (weight != null && measureTextWidth(context, weight, small) > width) {
        weight = weight.replaceFirst(' · ', '\n');
      }
      final lines = [
        if (texts.amount case final amount?) (amount, amountStyle),
        (name, nameStyle),
        for (final text in [note, weight, texts.state])
          if (text != null) (text, small),
      ];
      final (first, firstStyle) = lines.first;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (opens)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppGraphit.tileArrowGap,
              children: [
                Flexible(
                  child: _fitted(
                    context,
                    first,
                    firstStyle,
                    width - AppSizes.actionChevron - AppGraphit.tileArrowGap,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: AppSizes.actionChevron,
                  color: colors.muted,
                ),
              ],
            )
          else
            _fitted(context, first, firstStyle, width),
          for (final (text, style) in lines.skip(1))
            _fitted(context, text, style, width),
        ],
      );
    },
  );

  // [text] centred in [width], shrunk where one of its words is wider, so that
  // no word breaks.
  Widget _fitted(
    BuildContext context,
    String text,
    TextStyle? style,
    double width,
  ) {
    final word = [
      for (final part in text.split(RegExp('[ \n]')))
        measureTextWidth(context, part, style),
    ].reduce(math.max).ceilToDouble();
    final line = Text(
      text,
      textAlign: TextAlign.center,
      // A wrapped text is as wide as its longest line, so the arrow stands
      // right after it.
      textWidthBasis: TextWidthBasis.longestLine,
      style: style,
    );
    return word <= width
        ? line
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(width: word, child: line),
          );
  }
}
