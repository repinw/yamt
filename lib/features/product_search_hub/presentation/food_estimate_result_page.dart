import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/domain/eat_selection.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/food_estimate.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/models/'
    'inventory_item_eat_sheet_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_chip.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_food_estimate_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_ingredient_list.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_text_link.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'inventory_item_eat_sheet_body.dart';
import 'package:yamt/features/product_search_hub/domain/food_estimate_item.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'manual_product_search_models.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'manual_product_ai_search_result.dart';
import 'package:yamt/l10n/app_localizations.dart';

// "Neu analysieren" keeps the key it had as the page's second button.
const _reanalyzeKey = Key('inventory_item_amount_dialog_add_more_button');

/// Shows an AI food estimate on the eat page.
///
/// Pops with the chosen result, or with null to go back to the input and
/// analyze again.
class FoodEstimateResultPage extends StatefulWidget {
  /// Creates the page.
  const new({
    required this.estimate,
    required this.baseItem,
    required this.eatsNow,
    required this.description,
    required this.initialLoggedAt,
    required this.initialMealType,
    this.offersEatInstead = false,
    this.imageBytes,
    this.takesOver = false,
    this.collects = false,
    this.replaces = false,
    this.fillsReceiptLine = false,
    this.offersMore = false,
    super.key,
  });

  /// The AI estimate.
  final FoodEstimate estimate;

  /// Item that carries the caller's household and store context.
  final InventoryItem baseItem;

  /// Whether confirming logs the food; otherwise it goes to the Vorrat.
  final bool eatsNow;

  /// Whether a Vorrat page offers to eat the food instead, or to plan it
  /// from the Vorrat, as the Vorrat's own add sheet does; a picked
  /// ingredient does not.
  final bool offersEatInstead;

  /// The user's description, shown under the name.
  final String description;

  /// Preselected log time.
  final DateTime initialLoggedAt;

  /// Preselected meal.
  final MealType initialMealType;

  /// First photo of the food.
  final Uint8List? imageBytes;

  /// Whether the result takes over a stored AI food ("Übernehmen"), whose
  /// stock stays, so the page shows no amount (#763).
  final bool takesOver;

  /// Whether the food joins a collection, so the button says "Hinzufügen".
  final bool collects;

  /// Whether the food replaces the product of a food of the Vorrat, so the
  /// button says "Ersetzen" (#940).
  final bool replaces;

  /// Whether the food goes to a receipt line, so the button says
  /// "Übernehmen": the Vorrat gets it only with the receipt (#350, K97).
  final bool fillsReceiptLine;

  /// Whether the page offers "Noch etwas", which collects the food (K52).
  final bool offersMore;

  @override
  State<FoodEstimateResultPage> createState() => _FoodEstimateResultPageState();
}

class _FoodEstimateResultPageState extends State<FoodEstimateResultPage> {
  FoodEstimateLevel _level = FoodEstimateLevel.normal;
  late int? _grams = widget.estimate.portionGrams.round();
  late DateTime _loggedAt = widget.initialLoggedAt;
  late MealType _mealType = widget.initialMealType;

  // The eat page reads its item once, so a new level starts a new page
  // with the amount and time chosen so far.
  var _generation = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final estimate = widget.estimate;
    final description = widget.description.trim();
    return InventoryItemEatSheetBody(
      // Where the Vorrat offers it, the diary icon eats the food instead of
      // storing it, and "Planen" stores it and plans it from the Vorrat.
      canPlan: widget.eatsNow || widget.offersEatInstead,
      collects: widget.collects,
      offersPlanDays: widget.eatsNow || widget.offersEatInstead,
      onEatInstead: !widget.eatsNow && widget.offersEatInstead
          ? _eatInstead
          : null,
      key: ValueKey(_generation),
      item: _item(estimate.portionGrams.round()),
      confirmIntent: InventoryItemEatSheetIntent.logOnly,
      confirmLabel: widget.eatsNow
          ? null
          : widget.replaces
          ? l10n.productSearchReplaceAction
          : widget.takesOver || widget.fillsReceiptLine
          ? l10n.foodEstimateApply
          : l10n.foodEstimateAddToStock,
      showAmount: !widget.takesOver,
      showsWhen: !widget.fillsReceiptLine,
      initialInventoryAmount: _grams,
      initialLoggedAt: _loggedAt,
      initialMealType: _mealType,
      hasOpenStock: true,
      headerBrand: l10n.foodEstimateOverline,
      headerCaption: description.isEmpty ? null : description,
      headerImageBytes: widget.imageBytes,
      onCollectMore: widget.offersMore
          ? (result) => _submit(result, joinsCollection: true)
          : null,
      onSelectionChanged: (selection) => setState(() {
        _grams = selection.inventoryAmount;
        _loggedAt = selection.loggedAt;
        _mealType = selection.mealType;
      }),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xxl,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final level in FoodEstimateLevel.values)
                EatChip(
                  label: foodEstimateLevelLabel(l10n, level),
                  isSelected: level == _level,
                  onPressed: () => _pickLevel(level),
                ),
              // At its own width the link stays on the line of the choice
              // where it fits.
              IntrinsicWidth(
                child: EatTextLink(
                  buttonKey: _reanalyzeKey,
                  label: l10n.foodEstimateReanalyze,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
          EatIngredientList(
            ingredients: foodEstimateIngredients(
              l10n,
              estimate,
              _level,
              grams: _grams,
            ),
          ),
        ],
      ),
      onSubmitted: _submit,
    );
  }

  InventoryItem _item(int grams) => buildFoodEstimateItem(
    baseItem: widget.baseItem,
    estimate: widget.estimate,
    level: _level,
    grams: grams,
    description: widget.description,
  );

  void _pickLevel(FoodEstimateLevel level) {
    if (level == _level) return;
    setState(() {
      _level = level;
      _generation++;
    });
  }

  void _submit(
    InventoryItemEatSheetResult result, {
    bool joinsCollection = false,
  }) {
    final request = result.request;
    // A plan in the Vorrat stores the food and eats it from there on its
    // day (#946); the Vorrat's collection plans nothing.
    final plans = request.isPlan && !joinsCollection;
    _pop(
      request.inventoryAmount,
      eats: widget.eatsNow,
      loggedAt: request.loggedAt,
      mealType: request.mealType,
      eatRequest: widget.eatsNow || plans ? request : null,
      joinsCollection: joinsCollection,
    );
  }

  void _eatInstead(InventoryItemEatSheetResult result) {
    final request = result.request;
    _pop(
      request.inventoryAmount,
      eats: true,
      loggedAt: request.loggedAt,
      mealType: request.mealType,
      eatRequest: request,
    );
  }

  void _pop(
    int grams, {
    required bool eats,
    required DateTime loggedAt,
    required MealType mealType,
    InventoryItemEatRequest? eatRequest,
    bool joinsCollection = false,
  }) {
    Navigator.of(context).pop(
      ManualProductAiSearchResult(
        item: _item(grams),
        action: eats
            ? InventoryReceiptManualProductAction.eatNow
            : InventoryReceiptManualProductAction.addToInventory,
        globalPackageWeight: '$grams g',
        eatSelection: eats
            ? EatSelection(
                inventoryAmount: grams,
                loggedAt: loggedAt,
                mealType: mealType,
              )
            : null,
        eatRequest: eatRequest,
        joinsCollection: joinsCollection,
      ),
    );
  }
}
