import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_product_search_constants.dart';
import 'package:yamt/core/constants/app_sizes.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/core/utils/text_measure.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "[name], [amount]", or the name alone. The amount never breaks (K24).
String _barLine(AppLocalizations l10n, String name, String amount) =>
    amount.isEmpty
    ? name
    : l10n.productSearchBarItem(name, keepTogether(amount));

/// The left part of the bar: the count, the food collected last, and below it
/// a second line. A tap opens the list.
class ProductSearchCollectionSummary extends StatelessWidget {
  /// Creates the summary of [count] foods.
  const new({
    required this.count,
    required this.name,
    required this.amount,
    required this.below,
    required this.isCompact,
    required this.onPressed,
    super.key,
  });

  /// The least width in which no word of [name] and not the [amount] break
  /// inside, and [wholeBelow] below them stands on one line.
  static double widthOf(
    BuildContext context, {
    required String name,
    required String amount,
    required String wholeBelow,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final line = _barLine(AppLocalizations.of(context)!, name, amount);
    // What stands around the lines: padding, count, arrow and their gaps.
    const around =
        AppSpacing.xxs * 2 +
        AppProductSearch.countSize +
        AppSpacing.xs * 2 +
        AppSizes.iconMedium;
    // The line wraps at its spaces; the amount holds none that break.
    return around +
        [
          for (final word in line.split(' '))
            measureTextWidth(context, word, textTheme.titleSmall),
          measureTextWidth(context, wholeBelow, textTheme.bodySmall),
        ].reduce(math.max);
  }

  /// Number of collected foods.
  final int count;

  /// The food collected last.
  final String name;

  /// Its amount, on the line of the name; empty for none.
  final String amount;

  /// The second line; empty for none.
  final String below;

  /// Whether only the count and the arrow show (S72).
  final bool isCompact;

  /// Opens the list.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colors = FoodLabelColors.of(context);
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: colors.ink,
        minimumSize: const Size.square(AppSizes.minTapTarget),
        padding: const EdgeInsets.all(AppSpacing.xxs),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      onPressed: onPressed,
      child: Semantics(
        label: l10n.productSearchLabelOpenList(count),
        excludeSemantics: true,
        child: Row(
          spacing: AppSpacing.xs,
          children: [
            _Count(count: count),
            if (!isCompact)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A long name wraps and shows in full.
                    Text(
                      _barLine(l10n, name, amount),
                      style: textTheme.titleSmall,
                    ),
                    if (below.isNotEmpty)
                      Text(
                        below,
                        style: context
                            .graphitRegularNumberOn(textTheme.bodySmall)
                            ?.copyWith(color: colors.muted),
                      ),
                  ],
                ),
              ),
            const Icon(Icons.expand_less_rounded),
          ],
        ),
      ),
    );
  }
}

/// The number of collected foods in a circle.
class _Count extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = FoodLabelColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.ink, shape: BoxShape.circle),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppProductSearch.countSize,
          minHeight: AppProductSearch.countSize,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              '$count',
              style: context
                  .graphitNumberOn(Theme.of(context).textTheme.labelLarge)
                  ?.copyWith(color: colors.paper),
            ),
          ),
        ),
      ),
    );
  }
}
