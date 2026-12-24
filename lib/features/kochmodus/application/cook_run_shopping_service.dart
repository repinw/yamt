import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/domain/item_icon.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/inventory/domain/cook_line_food.dart';
import 'package:yamt/features/inventory/domain/recipe_line_icon.dart';
import 'package:yamt/features/kochmodus/application/cook_line_amount.dart';
import 'package:yamt/features/kochmodus/application/cook_line_parse.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/recipes_exceptions.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_names_service.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_recipe_line.dart';

part 'cook_run_shopping_service.g.dart';

/// The pause of the household's cook runs for the shopping.
@riverpod
CookRunShoppingService cookRunShoppingService(Ref ref) =>
    CookRunShoppingService(
      runs: ref.watch(cookRunRepositoryProvider),
      shopping: ref.watch(shoppingListNamesServiceProvider),
      parser: ref.watch(templateIngredientParserProvider),
      icons: ref.watch(itemIconsProvider.notifier),
    );

/// Pauses a cook run until its shopping is done.
class CookRunShoppingService {
  /// Creates the service.
  const new({
    required this._runs,
    required this._shopping,
    required this._parser,
    required this._icons,
  });

  final CookRunRepository _runs;
  final ShoppingListNamesService _shopping;
  final TemplateIngredientParser _parser;
  final ItemIcons _icons;

  /// Puts the shopping lines of the run [runId] on the shopping list, then
  /// pauses the run ("Pausieren bis zum Einkauf"). Each line goes on the
  /// list as the page shows it (`cookLineLabel`): what this cooking needs,
  /// scaled to the portions, or the cook's own amount. When the list fails
  /// the run stays where it is and
  /// the error propagates. Throws a [CookRunGoneException] when the run is
  /// gone. A line takes the drawn icon it shows to the list (#967).
  Future<void> pause(String runId) async {
    await _runs.pending;
    final run = await _runs.load(runId);
    if (run == null) {
      throw CookRunGoneException(runId);
    }
    final lines = <ShoppingRecipeLine>[];
    final icons = <String, ItemIcon>{};
    for (final line in run.lines) {
      if (line.settlement is! LineShopping) continue;
      final need = cookLineNeed(
        run,
        line,
        parseKochmodusLine(_parser, run, line),
      );
      final text = cookRunLineLabel(run, line, need);
      lines.add((text: text, pieces: _pieces(need)));
      if (_iconOf(run.recipeId, cookRunLineText(run, line)) case final icon?) {
        icons[text] = icon;
      }
    }
    if (lines.isNotEmpty) {
      await _shopping.addMissingLines(
        lines,
        source: runId,
        recipe: run.name,
        icons: icons,
      );
    }
    await _runs.mutate(runId, (run) => run.toStep(CookRunStep.paused));
  }

  /// The icon of the recipe line [line]: the one the recipe [recipeId] stores
  /// for its food, else a known one of that food.
  ItemIcon? _iconOf(String? recipeId, String line) {
    final known = _icons.known();
    final stored = recipeId == null
        ? null
        : known.ofItem(recipeLineIconId(recipeId, line));
    return shownRecipeLineIcon(line, stored, known);
  }

  /// The count of pieces of the food that [need] asks for, `null` when it is
  /// no such count: an amount in grams or ml, in spoons or another measure
  /// ("2 EL Öl"), or part of a piece ("1/2 Zitrone").
  int? _pieces(TemplateIngredientRequirement? need) {
    if (need == null || need.unit != TemplateIngredientUnit.piece) return null;
    if (need.countMeasureLabel?.trim().isNotEmpty ?? false) return null;
    final exact = need.exactQuantity;
    return exact != null && exact < 1 ? null : need.amount;
  }
}
