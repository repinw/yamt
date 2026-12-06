import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_graphit_constants.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/core/theme/graphit_text_styles.dart';
import 'package:yamt/core/widgets/app_ink_well.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/stock_amount_text.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/presentation/kochmodus_action_flow.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_timer_bar.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shelf/shopping_item_disc.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The tiles under a step of the guide, one per line the AI assigned to it:
/// the line's symbol, its food's name small, its weight ("≈ 80 g" while it is
/// estimated) and its state ("wiegen" while the weight is only a guess, "statt
/// 2 EL" when the cook said another amount than the recipe's), and under them
/// the tip that a tap or a said amount sets what the cook takes. A tap opens
/// "Wiegen" of the line, unless nothing can be weighed on it.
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
            final width =
                (constraints.maxWidth - AppSpacing.xs * (columns - 1)) /
                columns;
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final line in lines)
                  SizedBox(
                    width: width,
                    child: _Tile(target: target, line: line),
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

class _Tile extends StatelessWidget {
  const new({required this.target, required this.line});

  final KochmodusTarget target;
  final KochmodusLineView line;

  // The weight and the state of the line, as its row on the cooking list
  // says them; `warn` while the weight is only a guess.
  ({String weight, String? state, bool warn}) _texts(AppLocalizations l10n) {
    String grams(int amount, [InventoryAmountUnit? unit]) => stockAmountText(
      l10n,
      amount: amount,
      unit:
          unit ??
          (line.pictureItem?.amountUnit == InventoryAmountUnit.milliliter
              ? InventoryAmountUnit.milliliter
              : InventoryAmountUnit.gram),
    );
    final recipe = line.parsed;
    final replaced = line.replaced && recipe != null
        ? l10n.kochmodusTileReplacedState(kochmodusNeedText(l10n, recipe))
        : null;
    final toWeigh = replaced ?? l10n.kochmodusTileWeighState;
    if (line.entryMissing) {
      return (weight: l10n.kochmodusEntryMissing, state: null, warn: false);
    }
    return switch (line.weight) {
      CookWeightWeighed(grams: final amount) ||
      CookWeightExact(
        grams: final amount,
      ) => (weight: grams(amount), state: replaced, warn: false),
      CookWeightEstimated(grams: final amount) => (
        weight: l10n.kochmodusTileEstimate(grams(amount)),
        state: toWeigh,
        warn: replaced == null,
      ),
      // The recipe's own estimate, scaled to this cooking, where no weight
      // comes from a food, the editor, weighing or saying.
      CookWeightMissing()
          when line.recipeEstimate != null && !line.needsOtherFood =>
        (
          weight: l10n.kochmodusTileEstimate(
            grams(line.recipeEstimate!.amount, line.recipeEstimate!.unit),
          ),
          state: toWeigh,
          warn: replaced == null,
        ),
      CookWeightMissing() => (
        weight: l10n.kochmodusWeightMissing,
        state: line.needsOtherFood ? replaced : toWeigh,
        warn: replaced == null && !line.needsOtherFood,
      ),
      CookWeightNotCounted() => (
        weight: line.notCounted
            ? l10n.kochmodusRowNotCounted
            : l10n.kochmodusRowIgnored,
        state: null,
        warn: false,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = FoodLabelColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final texts = _texts(l10n);
    final weighable =
        !line.entryMissing &&
        !line.needsOtherFood &&
        line.weight is! CookWeightNotCounted;
    return AppInkWell(
      key: KochmodusStepTiles.tileKey(line.id),
      onTap: weighable
          ? () => unawaited(KochmodusActionFlow.weigh(context, target, line))
          : null,
      child: Column(
        spacing: AppSpacing.xxs,
        children: [
          ShoppingItemDisc(icon: line.symbol, size: AppGraphit.stepTileSymbol),
          Text(
            kochmodusCardTitle(l10n, line).name,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: colors.muted),
          ),
          Text(
            texts.weight,
            textAlign: TextAlign.center,
            style: context
                .graphitRegularNumberOn(textTheme.labelLarge)
                ?.copyWith(color: colors.ink),
          ),
          if (texts.state case final state?)
            Text(
              state,
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(
                color: texts.warn ? colors.low : colors.ink,
              ),
            ),
        ],
      ),
    );
  }
}
