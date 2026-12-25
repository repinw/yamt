import 'package:intl/intl.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/inventory/application/template_ingredient_unit_mapper.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/domain/cook_pot_split.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The second line of the row of [line] on "Vorbereiten": "statt Spitzkohl"
/// for a swapped one, "Im Rezept 500 g" for a changed amount; `null` for
/// none.
String? kochmodusRowNote(AppLocalizations l10n, KochmodusLineView line) {
  if (line.settlement is LineIgnored) return null;
  if (_swapped(l10n, line) case final note?) return note;
  final recipe = line.parsed;
  return line.replaced && recipe != null
      ? l10n.recipeRowInRecipe(kochmodusNeedText(l10n, recipe))
      : null;
}

/// The second line of the row of [line] of [view] on "Alles bereit": why it
/// does not count, else what was swapped or changed, else what the Vorrat
/// has of its food.
String? kochmodusReadyNote(
  AppLocalizations l10n,
  KochmodusView view,
  KochmodusLineView line,
) {
  if (line.notCounted) return kochmodusNotWeighedRowText(l10n, line);
  if (line.settlement is LineIgnored) return l10n.kochmodusRowIgnored;
  if (_swapped(l10n, line) case final note?) return note;
  final (recipe, need) = (line.parsed, line.need);
  if (line.replaced && recipe != null && need != null) {
    return l10n.kochmodusRecipeAmountChanged(
      kochmodusNeedText(l10n, recipe),
      kochmodusNeedText(l10n, need),
    );
  }
  return line.settlement is LineAssigned ? _stock(l10n, view, line) : null;
}

/// What a cooking says for the values it lacks, or its meal in the pot
/// [potId], `null` while no "nicht gewogen" line of it is without one: beside
/// an energy [kcal] of the other lines, "Salz: Nährwerte fehlen" for each such
/// line, else, without any, that we could not estimate the values yet (P43).
String? kochmodusUnknownNote(
  AppLocalizations l10n,
  KochmodusView view, {
  required num? kcal,
  String? potId,
}) {
  final foods = [
    for (final line in view.ignored)
      if (line.notCounted &&
          (potId == null || cookPotIdOf(line.line, view.run.pots) == potId))
        cookLineFoodName(line.namedText),
  ];
  if (foods.isEmpty) return null;
  return (kcal ?? 0) > 0
      ? foods.map(l10n.kochmodusBlockNutritionMissing).join('\n')
      : l10n.recipeNutritionFailed;
}

/// Whether the values of the meal in the pot [potId] are estimated ("≈", K72,
/// K77), decided from its own lines: a weight that is only guessed or missing,
/// or a "nicht gewogen" line.
bool kochmodusMealIsApproximate(KochmodusView view, String? potId) => [
  ...view.estimated,
  ...view.lines.where((line) => line.notCounted),
].any((line) => cookPotIdOf(line.line, view.run.pots) == potId);

// "statt Spitzkohl", with the recipe's amount when that changed too.
String? _swapped(AppLocalizations l10n, KochmodusLineView line) {
  final food = line.swappedFrom;
  if (food == null || !line.swapped) return null;
  final recipe = line.parsed;
  return l10n.recipeRowSwapped(
    line.replaced && recipe != null
        ? '${kochmodusNeedText(l10n, recipe)} $food'
        : food,
  );
}

// What the Vorrat has free of the line's food, with what this line holds, in
// the unit of the line: "von 1.000 g". A line in pieces or spoons from a food
// kept by weight says what it weighs: "etwa 100 g von 1.000 g".
String? _stock(
  AppLocalizations l10n,
  KochmodusView view,
  KochmodusLineView line,
) {
  final first = line.pictureItem;
  if (first == null) {
    return line.entryMissing ? l10n.kochmodusEntryMissing : null;
  }
  var free = 0;
  for (final take in line.takes) {
    if (take.item case final item?
        when cookSameMeasure(item.amountUnit, first.amountUnit) &&
            cookAmountScale(item) == cookAmountScale(first)) {
      free += view.stockLeftOf(line, item);
    }
  }
  final kept = first.amountUnit;
  String text(int amount, InventoryAmountUnit? unit) {
    if (unit == InventoryAmountUnit.gram ||
        unit == InventoryAmountUnit.milliliter) {
      return kochmodusItemAmountText(l10n, amount, unit, first);
    }
    final scale = cookAmountScale(first);
    final pieces = amount / scale;
    return keepTogether(
      l10n.inventoryEatSheetPiecesHeader(
        pieces,
        NumberFormat.decimalPattern(l10n.localeName).format(pieces),
      ),
    );
  }

  final byWeight =
      kept == InventoryAmountUnit.gram ||
      kept == InventoryAmountUnit.milliliter;
  final unit = line.need?.unit;
  if (byWeight && unit != null && unit != TemplateIngredientUnit.piece) {
    // Grams and ml count 1:1 while cooking.
    return l10n.kochmodusStockOf(text(free, unit.toInventoryAmountUnit()));
  }
  final weight = line.needFromItem?.amount;
  return byWeight && line.need != null && weight != null
      ? l10n.kochmodusStockApprox(text(weight, kept), text(free, kept))
      : l10n.kochmodusStockOf(text(free, kept));
}
