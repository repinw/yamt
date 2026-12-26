import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/utils/no_break_space.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/widgets/stock_amount_text.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_take_ask.dart';
import 'package:yamt/features/kochmodus/application/cook_takes.dart';
import 'package:yamt/features/kochmodus/presentation/controllers/kochmodus_controller.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_line_view.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_view.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_amount_text.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_take_sheet.dart';
import 'package:yamt/features/kochmodus/presentation/widgets/kochmodus_weigh_sheet.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_text.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The line's own amount for this cooking that the cook answered to "Wie
/// viel nimmst du?": `amount`, `null` for the recipe's; in `unit` when the
/// line's text names none.
typedef KochmodusTakeAmount = ({int? amount, TemplateIngredientUnit? unit});

/// What the cook chose for a line, not stored yet: it stores the choice
/// through the controller and returns `false` when the write failed. A food
/// found for it leaves the Vorrat again when the write fails.
typedef KochmodusLineChoice = Future<bool> Function(
  KochmodusController controller,
);

/// "Wie viel nimmst du?" after the cook picked one Vorrat food for a line.
abstract final class KochmodusTakeFlow {
  const new _();

  /// What [choice] stores, which takes [items] from the Vorrat for [line] of
  /// [view]: when that is one food, with the line's own amount the cook
  /// answers to "Wie viel nimmst du?", or with the weight in grams he gives
  /// for a food kept by weight on a line that does not count in its unit, in
  /// the same change; with `null` (the line keeps its amount and weight) for
  /// several foods, when nothing is asked, and when he keeps the line's amount
  /// or weighs while cooking. A food counted in pieces for a line in grams or
  /// ml is asked about too, and all of it is then the `whole` take. With the
  /// grams [weighed] he typed already, they go in with the food and nothing is
  /// asked. "Austauschen" ([swap]) takes the line's amount of the new food
  /// without asking, where the unit can say it.
  ///
  /// Returns `null` when the cook closes the question: nothing is to be
  /// stored then. When the page goes while a sheet is open, the line keeps its
  /// amount and weight.
  static Future<KochmodusLineChoice?> taken(
    BuildContext context, {
    required KochmodusView view,
    required KochmodusLineView line,
    required List<InventoryItem> items,
    required KochmodusLineChoice Function(
      KochmodusTakeAmount? own, {
      int? weighed,
      int? whole,
    })
    choice,
    int? weighed,
    bool swap = false,
  }) async {
    if (weighed != null || items.length != 1) {
      return choice(null, weighed: weighed);
    }
    final item = items.single;
    final food = view.items[item.id] ?? item;
    final there = cookAvailableFor(
      view.pickedRun(line),
      line.line,
      food,
      view.otherReservations,
    );
    if (cookTakeUnasked(
          line: line.line,
          need: line.need,
          item: food,
          there: there,
        )
        case (:final whole)) {
      return choice(null, whole: whole);
    }
    final need = line.parsed ?? line.need;
    if (cookTakeAsksWeight(
      line: line.line,
      need: need,
      item: food,
      there: there,
    )) {
      final answer = await _askWithoutRecipe(
        context,
        line: line,
        food: food,
        there: there,
      );
      if (answer == null) return null;
      return choice(null, weighed: answer.all ? there : answer.weighed);
    }
    // Pieces for grams or ml, and no weight of a piece to count them by.
    if (line.line.weighed == null &&
        there > 0 &&
        need != null &&
        need.amount > 0 &&
        need.unit != TemplateIngredientUnit.piece &&
        !cookKeptByWeight(food) &&
        cookTakeFor(need, food, line.line.conversion) == null) {
      final answer = await _askWithoutRecipe(
        context,
        line: line,
        food: food,
        there: there,
      );
      if (answer == null) return null;
      return choice(
        null,
        weighed: answer.weighed,
        whole: answer.all ? there : null,
      );
    }
    if (swap) return choice(null);
    final answer = await _ask(
      context,
      view: view,
      line: line,
      food: food,
      there: there,
    );
    if (answer == null) return null;
    final own = answer.amount;
    return choice(
      own == null
          ? null
          : (
              amount: own.own,
              unit: line.parsed == null ? line.amountUnit : null,
            ),
    );
  }

  /// [choice], which tells [onFood] of [food] once it is stored.
  static KochmodusLineChoice told(
    KochmodusLineChoice choice,
    ValueChanged<KochmodusNewFood>? onFood,
    KochmodusNewFood food,
  ) => (controller) async {
    final stored = await choice(controller);
    if (stored) onFood?.call(food);
    return stored;
  };

  // Asks how much of [food] the cook takes for [line] of [view] when it
  // holds a bit more than the recipe's amount, or the line's when its text
  // names none (`cookTakeAsk`); "Andere Menge" opens the amount sheet, and
  // closing that asks again. The `amount` is the line's own for this cooking,
  // `(own: null)` for the recipe's ("400 g · wie im Rezept", also over an own
  // amount), or `null` to keep the line's amount: when nothing is asked, for
  // the first answer of a line whose text names no amount, and when the page
  // is gone. `null` as a whole when the cook closes the question.
  static Future<({KochmodusAmountChoice? amount})?> _ask(
    BuildContext context, {
    required KochmodusView view,
    required KochmodusLineView line,
    required InventoryItem food,
    required int there,
  }) async {
    final recipe = line.parsed;
    final ask = cookTakeAsk(
      line: line.line,
      need: recipe ?? line.need,
      rough: line.roughNeed,
      item: food,
      there: there,
    );
    if (ask == null) return (amount: null);
    final l10n = AppLocalizations.of(context)!;
    String amount(int value) =>
        kochmodusItemAmountText(l10n, value, food.amountUnit, food);
    while (true) {
      if (!context.mounted) return (amount: null);
      final answer = await KochmodusTakeSheet.show(
        context,
        line: keepNumbersWithUnits(line.text),
        instead: _instead(l10n, line),
        food: keepNumbersWithUnits(
          l10n.kochmodusTakeAskAmountFood(amount(there), food.name),
        ),
        keep: amount(ask.needed),
        fromRecipe: recipe != null,
        all: amount(there),
      );
      switch (answer) {
        case null:
          // A page that is gone took the sheet with it; nobody closed it.
          return context.mounted ? null : (amount: null);
        case KochmodusTakeAnswer.recipe:
          return (
            amount: recipe == null || line.line.amount == null
                ? null
                : (own: null),
          );
        case KochmodusTakeAnswer.all:
          return (amount: (own: line.ownAmountFor(ask.all)));
        case KochmodusTakeAnswer.later:
          return (amount: null);
        case KochmodusTakeAnswer.other:
          if (!context.mounted) return (amount: null);
          final own = await KochmodusAmountSheet.show(
            context,
            line: line,
            portions: view.run.portions,
          );
          if (own != null) return (amount: own);
      }
    }
  }

  // Asks how much of [food] the cook takes for [line], which cannot say it in
  // its own unit, as [there] holds: all of it, the grams of the keypad of
  // "Wiegen" ("Andere Menge"; closing it asks again), or neither to weigh
  // while cooking ("Beim Kochen wiegen"), as also when the page is gone.
  // `null` when the cook closes the question.
  static Future<({bool all, int? weighed})?> _askWithoutRecipe(
    BuildContext context, {
    required KochmodusLineView line,
    required InventoryItem food,
    required int there,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    // Kept by weight it reads "1 kg" from 1000 on, else "1 Stück".
    final amount = cookKeptByWeight(food)
        ? stockAmountText(l10n, amount: there, unit: food.amountUnit!)
        : productSearchStockAmountText(
            l10n,
            there / cookAmountScale(food),
            InventoryAmountUnit.piece,
          );
    const later = (all: false, weighed: null);
    while (true) {
      if (!context.mounted) return later;
      final answer = await KochmodusTakeSheet.show(
        context,
        line: keepNumbersWithUnits(line.text),
        instead: _instead(l10n, line),
        food: keepNumbersWithUnits(
          l10n.kochmodusTakeAskAmountFood(amount, food.name),
        ),
        keep: null,
        fromRecipe: false,
        all: keepTogether(amount),
      );
      if (answer == null) return context.mounted ? null : later;
      if (answer != KochmodusTakeAnswer.other) {
        return (all: answer == KochmodusTakeAnswer.all, weighed: null);
      }
      if (!context.mounted) return later;
      final grams = await KochmodusWeighSheet.show(
        context,
        title: line.text,
        sub: food.name,
      );
      if (grams != null) return (all: false, weighed: grams);
    }
  }

  // "statt Spitzkohl" under a swapped line.
  static String? _instead(AppLocalizations l10n, KochmodusLineView line) =>
      switch (line.swappedFrom) {
        final food? => l10n.recipeRowSwapped(food),
        null => null,
      };
}
