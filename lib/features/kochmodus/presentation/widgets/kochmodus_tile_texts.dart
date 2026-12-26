import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/stock_amount_text.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_card_texts.dart';
import 'package:yamt/features/recipes/application/ingredient_exact_quantity.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What a tile says: the amount of its line ("4 EL"), `null` where it names
/// none, the food's name ("Öl"), the weight under them, `null` where the
/// amount says it already, and the state. `title` is amount and name as one
/// line ("4 EL Öl"), as a row of "Zutaten" says them.
typedef KochmodusTileTexts = ({
  String title,
  String? amount,
  String name,
  String? weight,
  String? state,
});

/// The texts of the tile of [line].
KochmodusTileTexts kochmodusTileTexts(
  AppLocalizations l10n,
  KochmodusLineView line,
) {
  final (:weight, :state) = _weightAndState(l10n, line);
  final (:amount, :name) = _amountAndName(l10n, line);
  return (
    title: amount == null ? name : l10n.cookAmountOf(amount, name),
    amount: amount,
    name: name,
    weight: weight,
    state: state,
  );
}

/// The second line of "Wiegen" of [line]: the estimate the cooking counts
/// with, in the unit of its tile, else a question about what the cook took.
String kochmodusWeighQuestion(AppLocalizations l10n, KochmodusLineView line) {
  String estimate() =>
      l10n.kochmodusWeighEstimateHint(_weightAndState(l10n, line).weight!);
  // Its estimate is never offered as the weight.
  if (line.notCounted) return l10n.kochmodusWeighAskAmount;
  return switch (line.weight) {
    CookWeightEstimated() => estimate(),
    CookWeightMissing()
        when line.recipeEstimate != null && !line.needsOtherFood =>
      estimate(),
    CookWeightExact() ||
    CookWeightWeighed() => l10n.kochmodusWeighAskMoreOrLess,
    CookWeightMissing() ||
    CookWeightNotCounted() => l10n.kochmodusWeighAskAmount,
  };
}

// The weight and the state under the title.
({String? weight, String? state}) _weightAndState(
  AppLocalizations l10n,
  KochmodusLineView line,
) {
  if (line.entryMissing) {
    return (weight: l10n.kochmodusEntryMissing, state: null);
  }
  if (line.notCounted) {
    return (weight: kochmodusNotWeighedText(l10n, line), state: null);
  }
  final replaced = _replacedState(l10n, line);
  final toWeigh = replaced ?? l10n.kochmodusTileWeighState;
  final unit = _weightUnit(line);
  return switch (line.weight) {
    CookWeightWeighed(:final grams) || CookWeightExact(:final grams) => (
      weight: _saysAmount(line, grams) ? null : _weight(l10n, grams, unit),
      state: replaced,
    ),
    CookWeightEstimated(:final grams) => (
      weight: _estimate(l10n, grams, unit),
      state: toWeigh,
    ),
    // The recipe's own estimate, scaled to this cooking, where no weight
    // comes from a food, the editor, weighing or saying.
    CookWeightMissing()
        when line.recipeEstimate != null && !line.needsOtherFood =>
      (
        weight: _estimate(
          l10n,
          line.recipeEstimate!.amount,
          line.recipeEstimate!.unit,
        ),
        state: toWeigh,
      ),
    CookWeightMissing() => (
      weight: l10n.kochmodusWeightMissing,
      state: line.needsOtherFood ? replaced : toWeigh,
    ),
    CookWeightNotCounted() => (weight: l10n.kochmodusRowIgnored, state: null),
  };
}

// "statt …": the food of the line's own text where this cooking takes another
// one, behind the recipe's amount where the cook set their own, and that amount
// alone for the line's own food. A swapped line of free cooking says none.
String? _replacedState(AppLocalizations l10n, KochmodusLineView line) {
  final recipe = line.replaced ? line.parsed : null;
  final old = switch ((line.swapped, line.swappedFrom, recipe)) {
    (false, _, final recipe?) => kochmodusNeedText(l10n, recipe),
    (false, _, null) || (true, null, _) => null,
    (true, final food?, null) => food,
    (true, final food?, final recipe?) => l10n.cookAmountOf(
      kochmodusNeedParts(l10n, recipe).amount,
      food,
    ),
  };
  return old == null ? null : l10n.kochmodusTileReplacedState(old);
}

// The amount of the line in this cooking and its food; no amount where it has
// none, or where the only one is the recipe's rough weight, which stands below.
({String? amount, String name}) _amountAndName(
  AppLocalizations l10n,
  KochmodusLineView line,
) {
  final (:amount, :name) = kochmodusCardTitle(l10n, line);
  final roughOnly = line.approxText && _weighed(line) == null;
  return (amount: roughOnly ? null : amount, name: keepNumbersWithUnits(name));
}

// What the cook weighed, where the amount is that weight.
int? _weighed(KochmodusLineView line) =>
    line.weighsInstead ? line.line.weighed : null;

InventoryAmountUnit _weightUnit(KochmodusLineView line) =>
    line.pictureItem?.amountUnit == InventoryAmountUnit.milliliter
    ? InventoryAmountUnit.milliliter
    : InventoryAmountUnit.gram;

String _weight(AppLocalizations l10n, int amount, InventoryAmountUnit unit) =>
    keepNumbersWithUnits(stockAmountText(l10n, amount: amount, unit: unit));

// "≈ 160 g" never breaks.
String _estimate(AppLocalizations l10n, int amount, InventoryAmountUnit unit) =>
    keepTogether(l10n.kochmodusTileEstimate(_weight(l10n, amount, unit)));

// Whether a weight of [grams] is what the amount of [line] says already: the
// same number in g or ml, which count 1:1.
bool _saysAmount(KochmodusLineView line, int grams) {
  final weighed = _weighed(line);
  if (weighed != null) return weighed == grams;
  // A rough weight is never the amount on the tile.
  final need = line.roughNeed ? null : line.shown;
  if (need == null || ingredientQuantityText(need) != '$grams') return false;
  return switch (need.unit) {
    TemplateIngredientUnit.gram || TemplateIngredientUnit.milliliter => true,
    TemplateIngredientUnit.piece => false,
  };
}
