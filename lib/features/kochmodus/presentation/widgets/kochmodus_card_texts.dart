import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/kochmodus/domain/cook_line_weight.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/recipes/domain/cook_line_measure.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// One calm line on the card of a line; `warn` for what is missing.
typedef KochmodusCardHint = ({String text, bool warn});

/// What the card of [line] says large: the amount ("250 g", "3", "1 Dose",
/// "≈ 20 g", "1 Prise", what was weighed) and the food under it ("Mehl",
/// "Butter zum Braten", "Salz"). A text with a measure of its own that cannot
/// be split safely stays whole as the name, without an amount. A weight or the
/// cook's own amount takes the place of such a measure ("10 g" and "Öl" for
/// "etwas Öl"). A number stays with its unit on one line. Without [weighed]
/// the weight is left aside: the amount as the line's own text says it.
({String? amount, String name}) kochmodusCardTitle(
  AppLocalizations l10n,
  KochmodusLineView line, {
  bool weighed = true,
}) {
  final need = line.shown;
  final text = line.namedText.trim();
  // Where the recipe names no amount, the need carries the whole text.
  final food = line.parsed == null ? cookTextMeasure(text)?.food : null;
  final grams = weighed && line.weighsInstead ? line.line.weighed : null;
  if (grams != null) {
    return (
      amount: keepNumbersWithUnits(l10n.cookAmountGrams('$grams')),
      name: food ?? (need == null ? text : kochmodusNeedParts(l10n, need).name),
    );
  }
  // A rough weight adds nothing to a text with its own measure.
  if (need != null && !(line.roughNeed && cookTextStartsWithMeasure(text))) {
    // With a `food`, the need is the cook's own amount: a rough one with a
    // measure in its text does not get here.
    final (:amount, :name) = food == null
        ? kochmodusNeedParts(l10n, need)
        : (amount: kochmodusNeedText(l10n, need), name: food);
    return (
      amount: keepNumbersWithUnits(
        line.roughNeed ? l10n.eatPageApprox(amount) : amount,
      ),
      name: name,
    );
  }
  final measure = cookTextMeasure(text);
  return measure == null
      ? (amount: null, name: line.text)
      : (amount: keepNumbersWithUnits(measure.measure), name: measure.food);
}

/// What the row of [line] says of it: its amount at the right and its food.
/// A "nicht gewogen" line says the weight we assume once there is one
/// ("≈ 6 g"); any other its amount in this cooking, [weighed] as in
/// [kochmodusCardTitle].
({String? amount, String name}) kochmodusRowTitle(
  AppLocalizations l10n,
  KochmodusLineView line, {
  required bool weighed,
}) {
  final title = kochmodusCardTitle(l10n, line, weighed: weighed);
  if (line.notCounted) {
    return switch (line.weight) {
      CookWeightEstimated(:final grams) => (
        amount: l10n.eatPageApprox(
          kochmodusWeightText(l10n, grams, line.pictureItem),
        ),
        name: title.name,
      ),
      _ => title,
    };
  }
  final need = line.shown;
  // A used rough weight stands in place of a measure in words ("≈ 3 g" and
  // "Zucker" for "etwas Zucker").
  return weighed &&
          line.settlement is LineAssigned &&
          line.roughNeed &&
          need != null &&
          !(line.weighsInstead && line.line.weighed != null)
      ? (
          amount: l10n.eatPageApprox(kochmodusNeedText(l10n, need)),
          name: cookTextMeasure(line.namedText)?.food ?? need.name,
        )
      : title;
}

/// [need] as its amount and its food: "1 Dose" and "Mais" for "1 Dose Mais",
/// "2 EL" and "Mayonnaise", "500 g" and "Hack". A measure word the parser
/// left in the name of a count ("Dose") goes to the amount.
({String amount, String name}) kochmodusNeedParts(
  AppLocalizations l10n,
  TemplateIngredientRequirement need,
) {
  final amount = kochmodusNeedText(l10n, need);
  final measure =
      need.unit == TemplateIngredientUnit.piece &&
          need.countMeasureLabel == null
      ? cookTextMeasure(need.name)
      : null;
  return measure == null
      ? (amount: amount, name: need.name)
      : (
          amount: keepNumbersWithUnits('$amount ${measure.measure}'),
          name: measure.food,
        );
}

/// [text] with a no-break space behind each number written in digits or as a
/// fraction, so the number never stands alone at the end of a line. Where
/// [fits] says that a number and its next word ("2 Knoblauchzehen") are wider
/// than the line, the space stays, so that the word is not cut. For display
/// only.
String kochmodusNumberText(String text, {bool Function(String pair)? fits}) =>
    text.replaceAllMapped(
      _numberBeforeSpace,
      (match) => fits?.call('${match[1]} ${match[2]}') ?? true
          ? '${match[1]}$noBreakSpace'
          : match[0]!,
    );

// A word that ends in a digit or a fraction, with what sticks to its front
// ("(2"), the plain space behind it, and the next word with what sticks to it.
final _numberBeforeSpace = RegExp(r'(\S*[\d½¼¾⅓⅔⅛]) (?=(\S*))');

/// What the card of [line] asks or says in small capitals, before they are
/// made capitals.
String kochmodusCardLabel(AppLocalizations l10n, KochmodusLineView line) =>
    switch (line.settlement) {
      _ when line.notCounted => l10n.kochmodusRowNotCounted,
      LineOpen() => l10n.kochmodusCardAsk,
      LineAssigned() when line.shortBy != null => l10n.kochmodusRowShort,
      LineAssigned() when line.needsOtherFood => l10n.kochmodusRowUnclear,
      LineAssigned() => l10n.kochmodusCardReady,
      LineShopping() => l10n.kochmodusRowShopping,
      LineIgnored() => l10n.kochmodusRowIgnored,
    };

/// The state of [line] in its row on "Vorbereiten" in a word or two: "offen",
/// "bereit", "im Einkauf", "weggelassen", "nicht gewogen", and as a warning
/// "zu wenig da", "Menge unklar" or "Gewicht fehlt" for a line that is weighed
/// while cooking.
String kochmodusRowWord(AppLocalizations l10n, KochmodusLineView line) =>
    switch (line.settlement) {
      _ when line.notCounted => l10n.kochmodusRowNotCounted,
      LineOpen() => l10n.kochmodusRowOpen,
      LineAssigned() when line.shortBy != null => l10n.kochmodusRowShort,
      LineAssigned() when line.needsOtherFood => l10n.kochmodusRowUnclear,
      LineAssigned() when line.weighWhileCooking => l10n.kochmodusWeightMissing,
      LineAssigned() => l10n.recipeRowReady,
      LineShopping() => l10n.kochmodusRowShopping,
      LineIgnored() => l10n.kochmodusRowIgnored,
    };

/// The calm lines on the card of [line]. An open line has none: the cook
/// picks the food, so the card never says what the Vorrat might hold. A line
/// taken from the Vorrat names its
/// foods with what is there, the notes ("Nur 300 ml", "Rest steht auf der
/// Einkaufsliste", "≈ 180 g") and, as warnings, what is missing.
List<KochmodusCardHint> kochmodusCardHints(
  AppLocalizations l10n,
  KochmodusLineView line,
) {
  KochmodusCardHint calm(String text) => (text: text, warn: false);
  KochmodusCardHint warn(String text) => (text: text, warn: true);
  return switch (line.settlement) {
    LineOpen() => const [],
    LineAssigned() => [
      if (_items(l10n, line) case final items?) calm(items),
      if (line.need case final need? when line.takesLess)
        calm(l10n.kochmodusReadyOnly(kochmodusNeedText(l10n, need))),
      if (line.restOnList) calm(l10n.kochmodusReadyRestOnList),
      if (line.weight case CookWeightEstimated(:final grams))
        calm(
          l10n.eatPageApprox(
            kochmodusWeightText(l10n, grams, line.pictureItem),
          ),
        ),
      ..._problems(l10n, line).map(warn),
    ],
    LineShopping() => const [],
    LineIgnored() when line.notCounted => const [],
    LineIgnored() => [calm(l10n.kochmodusChangeIgnoreSub)],
  };
}

// The items a line takes: the first by name, then how many more, with what
// they have for the line in the first one's unit ("Mehl 405 · 500 g da").
String? _items(AppLocalizations l10n, KochmodusLineView line) {
  final first = line.pictureItem;
  if (first == null) return null;
  final items = l10n.kochmodusAssignItems(
    keepNumbersWithUnits(first.name),
    line.itemCount - 1,
  );
  return switch (kochmodusThereText(l10n, line)) {
    final amount? => l10n.kochmodusAssignItemThere(items, amount),
    null => items,
  };
}

// What keeps a line from going into the pot as it is, in the order the cook
// fixes them. What is missing of a line with too little says it once.
List<String> _problems(AppLocalizations l10n, KochmodusLineView line) => [
  if (line.entryMissing) l10n.kochmodusEntryMissing,
  if (line.shortBy case final missing?)
    if (line.need case final need?)
      l10n.kochmodusAmountMissing(
        kochmodusAmountText(l10n, missing, need.unit, need.countMeasureLabel),
      ),
  if (line.shortBy == null)
    if (line.onlyAvailable case (item: final short, :final available)?)
      l10n.kochmodusOnlyAvailable(
        kochmodusItemAmountText(l10n, available, short.amountUnit, short),
      ),
  if (line.uncounted case final food?)
    l10n.kochmodusUncounted(food.name)
  else if (line.needsOtherFood)
    l10n.kochmodusTakesNothing
  else if (line.weighWhileCooking)
    l10n.kochmodusCardWeighWhileCooking,
  if (line.nutritionMissing) l10n.kochmodusNutritionMissing,
];
