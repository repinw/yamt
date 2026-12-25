import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_line_picture.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One line in "Alle Zutaten": its picture, its text with the amount in bold,
/// and the second line [note] where one applies. On "Vorbereiten" the picture
/// carries the state as a small badge (a check on the accent colour when it is
/// there, a cart while it is on the shopping list, a dash when it is left out;
/// none while it waits for an answer or for a weight), the state stands at the
/// right in a word or two, as a warning while too little is there or the
/// weight is missing, and the text is larger while the line is on the card
/// ([onCard]). On "Alles bereit" ([ready]) an arrow stands there instead, and
/// a left-out line is struck through.
class KochmodusIngredientRow extends StatelessWidget {
  /// Creates the row of [line].
  const new({
    required this.line,
    required this.onCard,
    required this.ready,
    required this.note,
    required this.onTap,
    super.key,
  });

  /// Key of the row of the line [lineId].
  static ValueKey<String> rowKey(String lineId) =>
      ValueKey<String>('kochmodus-assign-row-$lineId');

  /// Key of the arrow of the row of the line [lineId] on "Alles bereit".
  static ValueKey<String> arrowKey(String lineId) =>
      ValueKey<String>('kochmodus-assign-row-arrow-$lineId');

  /// The line.
  final KochmodusLineView line;

  /// Whether the line is on the card.
  final bool onCard;

  /// Whether the row stands on "Alles bereit".
  final bool ready;

  /// The second line, `null` for none.
  final String? note;

  /// Called when the cook taps the row.
  final VoidCallback onTap;

  // The line's text in [style] with its amount in bold, as far as it starts
  // with it.
  TextSpan _text(BuildContext context, TextStyle? style) {
    final l10n = AppLocalizations.of(context)!;
    final text = line.approxText ? l10n.eatPageApprox(line.text) : line.text;
    // A weighed line's text still says its amount, not the weight.
    final amount = kochmodusCardTitle(l10n, line, weighed: false).amount;
    String plain(String value) => value.replaceAll(noBreakSpace, ' ');
    if (amount == null || !plain(text).startsWith('${plain(amount)} ')) {
      return TextSpan(text: text, style: style);
    }
    return TextSpan(
      style: style,
      children: [
        TextSpan(
          text: text.substring(0, amount.length),
          style: context.graphitRegularNumberOn(style),
        ),
        TextSpan(text: text.substring(amount.length)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final warn = line.shortBy != null || line.weighWhileCooking;
    final struck = ready && line.settlement is LineIgnored && !line.notCounted;
    final badge = ready
        ? null
        : switch (line.settlement) {
            LineAssigned() when warn || line.needsOtherFood => null,
            LineAssigned() => (
              Icons.check_rounded,
              colors.accent,
              colors.onAccent,
            ),
            LineShopping() => (
              Icons.shopping_cart_rounded,
              colors.ink,
              colors.paper,
            ),
            LineIgnored() when line.notCounted => (
              Icons.check_rounded,
              colors.accent,
              colors.onAccent,
            ),
            LineIgnored() => (Icons.close_rounded, colors.muted, colors.paper),
            LineOpen() => null,
          };
    return AppInkWell(
      key: rowKey(line.id),
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.rule)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  KochmodusLinePicture(line: line),
                  if (badge case (final icon, final fill, final ink))
                    Positioned(
                      top: -AppSpacing.xxs,
                      right: -AppSpacing.xxs,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: fill,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.paper,
                            width: AppSizes.badgeBorderWidth,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xxs),
                          child: Icon(
                            icon,
                            size: AppGraphit.pictureBadgeIcon,
                            color: ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      _text(
                        context,
                        (onCard ? textTheme.titleMedium : textTheme.bodyLarge)
                            ?.copyWith(
                              color: struck ? colors.muted : colors.ink,
                              decoration: struck
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                    ),
                    if (note case final note?)
                      Text(
                        note,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (ready)
                Icon(
                  Icons.chevron_right_rounded,
                  key: arrowKey(line.id),
                  color: colors.muted,
                )
              else
                // "nicht gewogen · ≈ 5 g" leaves the title half the screen.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width / 2,
                  ),
                  child: Text(
                    kochmodusRowWord(l10n, line),
                    textAlign: TextAlign.end,
                    style: textTheme.bodySmall?.copyWith(
                      color: warn ? colors.low : colors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
