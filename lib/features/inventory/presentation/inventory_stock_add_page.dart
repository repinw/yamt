import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/utils/date_utils.dart';
import 'package:yamt/core/widgets/app_snack_bar.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/inventory/domain/eat_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_consumption.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/domain/inventory_stock_count.dart';
import 'package:yamt/features/inventory/domain/product_missing_values.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/formatters/inventory_nutrition_format.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_hub_action.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_list_entry.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_stock_add_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_count_row.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_item_actions_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_missing_values_hint.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_header.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/shoppinglist/application/shopping_list_operations.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Item details of a new product before it goes into the Vorrat: the label
/// of one package, how many packages to add, and the item's actions. A plain
/// food without packages counted in pieces shows one piece and counts pieces
/// instead (S51).
///
/// Pops with an [InventoryStockAddResult]. There is no replace or remove,
/// since the product is not in the Vorrat yet.
class InventoryStockAddPage extends ConsumerStatefulWidget {
  /// Creates the page for [item].
  const new({
    required this.item,
    this.initialPackages = 1,
    this.offersEat = false,
    this.collects = false,
    this.offersMore = false,
    super.key,
  });

  /// Key of the confirm button.
  static const confirmKey = Key('inventory_stock_add_confirm');

  /// Key of the button that takes one package away.
  static const decreaseKey = Key('inventory_stock_add_decrease');

  /// Key of the button that adds one package.
  static const increaseKey = Key('inventory_stock_add_increase');

  /// Key of the package count.
  static const countKey = Key('inventory_stock_add_count');

  /// The new product.
  final InventoryItem item;

  /// Number of packages, or pieces, to start with, at least one.
  final int initialPackages;

  /// Whether the page also offers to eat or plan the product instead.
  final bool offersEat;

  /// Whether the product only joins a collection: "Hinzufügen" (K52).
  final bool collects;

  /// Whether the page offers "Noch etwas", which starts a collection (K52).
  final bool offersMore;

  @override
  ConsumerState<InventoryStockAddPage> createState() =>
      _InventoryStockAddPageState();
}

class _InventoryStockAddPageState extends ConsumerState<InventoryStockAddPage> {
  // The card sits below the page's own snackbar messenger, so its context
  // shows the shopping list hint on this page.
  final GlobalKey _cardKey = GlobalKey();
  late int _packages = widget.initialPackages;

  /// Whether "buy again" still saves; the page stays open until it is done,
  /// so its snack bar and undo reach the user.
  var _isRunning = false;

  /// Asks for the day, from today on, then plans the picked packages for it
  /// at the time of day of now, so the eat page picks the meal for that time.
  void _plan() => unawaited(() async {
    final now = ref.read(clockProvider)();
    final day = await showEatPlanDayPicker(context, today: now, loggedAt: now);
    if (day != null && mounted) {
      Navigator.of(context)
          .pop(InventoryStockAddPlan(loggedAtOnDay(day, now: now), _packages));
    }
  }());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = widget.item;
    // The label shows one package, also after the editor changed its size.
    final package = item.withDerivedAmount(
      quantity: 1,
      fallbackUnit: item.amountUnit,
    );
    final isOnShoppingList = ref.watch(
      sourceItemInActiveShoppingListProvider((
        name: item.name,
        brand: item.brand,
        initialQuantity: item.initialQuantity,
        unitPrice: item.unitPrice,
      )),
    );
    final weight = item.weight?.trim() ?? '';
    final countsPieces = isPlainFoodInPieces(item);
    // The g or ml of one piece, for a food counted in pieces.
    final piece = countsPieces ? item.servingQuantity : null;
    final unit =
        (countsPieces ? item.servingQuantityUnit : item.amountUnit?.code) ==
            InventoryAmountUnit.milliliter.code
        ? l10n.inventoryUnitMilliliter
        : l10n.caloriesUnitGram;
    final caption = piece != null
        ? l10n.inventoryStockAddPieceSize(
            formatNutritionHeaderAmount(l10n, piece, unit),
          )
        : weight.isEmpty
        ? null
        : l10n.receiptReviewPackageSize(weight);

    // Every exit waits for "buy again": X and back, and its buttons.
    return PopScope(
      canPop: !_isRunning,
      child: IgnorePointer(
        ignoring: _isRunning,
        child: EatPageScaffold(
          whenControl: const SizedBox.shrink(),
          kcal: null,
          confirmButtonKey: InventoryStockAddPage.confirmKey,
          confirmLabel: widget.collects
              ? l10n.productSearchCollectAddAction
              : countsPieces
              ? l10n.inventoryStockAddPieceConfirm(_packages)
              : l10n.inventoryStockAddConfirm(_packages),
          onConfirm: () =>
              Navigator.of(context).pop(InventoryStockAddConfirmed(_packages)),
          cancelButtonKey: const Key('inventory_stock_add_close'),
          secondaryLabel: widget.offersMore ? l10n.productSearchMoreRow : null,
          secondaryButtonKey: EatPageScaffold.moreButtonKey,
          onSecondary: () => Navigator.of(context)
              .pop(InventoryStockAddConfirmed(_packages, collectsMore: true)),
          onPlan: widget.offersEat ? _plan : null,
          onDiary: widget.offersEat
              ? () => Navigator.of(context).pop(const InventoryStockAddEat())
              : null,
          children: [
            EatPageHeader(
              title: item.name,
              brand: item.brand,
              caption: caption,
              imageUrl: item.imageUrl,
              fallbackLetter: inventoryPictureLetter(item.name),
              icon: ref.watch(
                itemIconsProvider.select(
                  (known) => inventoryItemIcon(item, known),
                ),
              ),
            ),
            if (missingItemValues(item, checkPackageSize: true)
                case final missing when missing.isNotEmpty)
              EatMissingValuesHint(
                missing: missing,
                onPressed: () => _run(InventoryItemHubAction.edit),
              ),
            if (_shownNutrition(package, piece) case final nutrition?)
              EatLabelTable(
                rows: nutritionFactsRows(
                  context,
                  eaten: nutrition.eaten,
                  per100: nutrition.per100,
                  unknownEaten: l10n.eatPageAmountUnknown,
                ),
                per100Header: l10n.caloriesEntryPer100Label(unit),
                eatenHeader: switch (nutrition.amount) {
                  final amount? => formatNutritionHeaderAmount(
                    l10n,
                    amount,
                    unit,
                  ),
                  null => l10n.eatPageAmountUnknown,
                },
              ),
            EatCountRow(
              label: countsPieces ? l10n.eatPagePieces : l10n.eatPagePackages,
              count: _packages,
              decreaseTooltip: countsPieces
                  ? l10n.eatPageRemovePiece
                  : l10n.eatPageRemovePackage,
              increaseTooltip: countsPieces
                  ? l10n.eatPageAddPiece
                  : l10n.eatPageAddPackage,
              onDecrease: _packages > 1
                  ? () => setState(() => _packages -= 1)
                  : null,
              onIncrease: () => setState(() => _packages += 1),
              decreaseKey: InventoryStockAddPage.decreaseKey,
              increaseKey: InventoryStockAddPage.increaseKey,
              valueKey: InventoryStockAddPage.countKey,
            ),
            EatItemActionsCard(
              key: _cardKey,
              isOnShoppingList: isOnShoppingList,
              actions: const [
                InventoryItemHubAction.addToShoppingList,
                InventoryItemHubAction.edit,
              ],
              onPicked: _run,
            ),
          ],
        ),
      ),
    );
  }

  /// Nutrition of one [piece] in g or ml, else of one package, or per 100
  /// only when the package has no weight, such as a pack of rolls.
  static EatNutrition? _shownNutrition(InventoryItem package, double? piece) {
    final nutrition = package.nutrition;
    if (nutrition == null || !nutrition.hasAnyNutritionValue) {
      return null;
    }
    if (piece != null) return EatNutrition.fromPer100(nutrition, piece);
    final amount = consumableInventoryAmount(package);
    final isWeighed =
        package.amountUnit == InventoryAmountUnit.gram ||
        package.amountUnit == InventoryAmountUnit.milliliter;
    if (amount == null || !isWeighed) {
      return EatNutrition.per100Only(nutrition);
    }
    return EatNutrition.fromPer100(nutrition, amount / package.amountScale);
  }

  Future<void> _run(InventoryItemHubAction action) async {
    if (_isRunning) return;
    if (action == InventoryItemHubAction.edit) {
      Navigator.of(context).pop(InventoryStockAddEdit(_packages));
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(inventoryItemsControllerProvider.notifier);
    setState(() => _isRunning = true);
    final revert = await controller.buyAgainItem(widget.item).whenComplete(() {
      if (mounted) setState(() => _isRunning = false);
    });
    final cardContext = _cardKey.currentContext;
    if (!mounted || cardContext == null || !cardContext.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(cardContext);
    if (revert == null) {
      messenger.showAppSnackBar(
        l10n.inventoryItemActionFailed,
        tone: AppSnackBarTone.error,
      );
      return;
    }
    messenger.showAppSnackBar(
      l10n.inventoryItemBuyAgainSucceeded,
      onUndo: () => controller.undoBuyAgainItem(revert),
    );
  }
}
