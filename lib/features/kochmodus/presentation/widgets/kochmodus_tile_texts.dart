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

/// What a tile says: the amount and name of its line ("4 EL Öl"), the weight
/// under them, `null` where the amount says it already, the state, and `warn`
/// while the weight is only a guess.
typedef KochmodusTileTexts = ({
  String title,
  String? weight,
  String? state,
  bool warn,
});

/// The texts of the tile of [line].
KochmodusTileTexts kochmodusTileTexts(
  AppLocalizations l10n,
  KochmodusLineView line,
) {
  final (:weight, :state, :warn) = _weightAndState(l10n, line);
  return (title: _title(l10n, line), weight: weight, state: state, warn: warn);
}

// The weight and the state under the title.
({String? weight, String? state, bool warn}) _weightAndState(
  AppLocalizations l10n,
  KochmodusLineView line,
) {
  if (line.entryMissing) {
    return (weight: l10n.kochmodusEntryMissing, state: null, warn: false);
  }
  final recipe = line.parsed;
  final replaced = line.replaced && recipe != null
      ? l10n.kochmodusTileReplacedState(kochmodusNeedText(l10n, recipe))
      : null;
  final toWeigh = replaced ?? l10n.kochmodusTileWeighState;
  final unit = _weightUnit(line);
  return switch (line.weight) {
    CookWeightWeighed(:final grams) || CookWeightExact(:final grams) => (
      weight: _saysAmount(line, grams) ? null : _weight(l10n, grams, unit),
      state: replaced,
      warn: false,
    ),
    CookWeightEstimated(:final grams) => (
      weight: _estimate(l10n, grams, unit),
      state: toWeigh,
      warn: replaced == null,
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

// The amount of the line in this cooking before its food, or the food alone:
// without an amount, or where the only one is the recipe's rough weight, which
// stands below.
String _title(AppLocalizations l10n, KochmodusLineView line) {
  final (:amount, :name) = kochmodusCardTitle(l10n, line);
  final food = keepNumbersWithUnits(name);
  final roughOnly = line.approxText && _weighed(line) == null;
  return amount == null || roughOnly ? food : '$amount $food';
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

String _estimate(AppLocalizations l10n, int amount, InventoryAmountUnit unit) =>
    l10n.kochmodusTileEstimate(_weight(l10n, amount, unit));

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
