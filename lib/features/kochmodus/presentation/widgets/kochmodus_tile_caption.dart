import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/features/kochmodus/domain/line_note.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_tile_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_whole_words.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The texts under the picture of a tile: the amount bold, the food's name, the
/// bracket at its end small ([splitLineNote]), then weight and state. A word
/// wider than the column shrinks.
class KochmodusTileCaption extends StatelessWidget {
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
      final amountStyle = context
          .graphitRegularNumberOn(title)
          ?.copyWith(fontSize: AppGraphit.tileAmountSize);
      // The name is lighter than its title: the weight of a label.
      final nameStyle = title?.copyWith(
        fontWeight: textTheme.labelMedium?.fontWeight,
      );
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
                  child: KochmodusWholeWords(
                    first,
                    style: firstStyle,
                    width:
                        width -
                        AppSizes.actionChevron -
                        AppGraphit.tileArrowGap,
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
            KochmodusWholeWords(first, style: firstStyle, width: width),
          for (final (text, style) in lines.skip(1))
            KochmodusWholeWords(text, style: style, width: width),
        ],
      );
    },
  );
}
