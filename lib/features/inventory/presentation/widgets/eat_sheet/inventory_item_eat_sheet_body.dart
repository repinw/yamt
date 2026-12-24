import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/product_missing_values.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_eat_sheet_submission.dart';
import 'package:yamt/features/inventory/presentation/models/inventory_item_eat_sheet_result.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_missing_values_hint.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_page_scaffold.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_when_menu.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/inventory_item_eat_amount_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/inventory_item_eat_label_section.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/inventory_item_eat_selection.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/inventory_item_eat_sheet_fields.dart';
import 'package:yamt/l10n/app_localizations.dart';

const _confirmKey = Key('inventory_item_amount_dialog_confirm_button');
const _addMoreKey = Key('inventory_item_amount_dialog_add_more_button');
const Key _moreKey = EatPageScaffold.moreButtonKey;

/// Eat page content for an inventory item.
class InventoryItemEatSheetBody extends ConsumerStatefulWidget {
  /// Creates the item eat page content.
  const new({
    required this.item,
    required this.confirmIntent,
    this.initialInventoryAmount,
    this.initialLoggedAt,
    this.initialMealType,
    this.addMoreActionText,
    this.hasOpenStock = false,
    this.footer,
    this.onSubmitted,
    this.confirmLabel,
    this.canPlan,
    this.collects = false,
    this.plansOnly = false,
    this.offersPlanDays = false,
    this.onStore,
    this.onEatInstead,
    this.mealKcal,
    this.onCollectMore,
    this.headerBrand,
    this.headerCaption,
    this.headerImageBytes,
    this.onSelectionChanged,
    this.header,
    this.showAmount = true,
    this.showsInedibleLink = true,
    this.onCompleteValues,
    this.onRemove,
    this.canChangeIcon = false,
    super.key,
  });

  /// Item to eat.
  final InventoryItem item;

  /// Intent of the confirm button.
  final InventoryItemEatSheetIntent confirmIntent;

  /// Inventory amount to start with, also a part of a g, ml or piece.
  final num? initialInventoryAmount;

  /// Preselected log time.
  final DateTime? initialLoggedAt;

  /// Preselected meal.
  final MealType? initialMealType;

  /// Text of the "add more" button. The button is hidden when null.
  final String? addMoreActionText;

  /// Whether the stock does not limit the amount, as for a new product.
  final bool hasOpenStock;

  /// Content below the amount, such as the item hub's action card.
  final Widget? footer;

  /// Called with the entered result. Pops the page with it when null.
  final ValueChanged<InventoryItemEatSheetResult>? onSubmitted;

  /// Text of the confirm button. Defaults to "Ins Tagebuch".
  final String? confirmLabel;

  /// Whether the page offers to plan; off where the result drops the plan.
  /// By default only a page without its own [confirmLabel] plans.
  final bool? canPlan;

  /// Whether the page only collects the food: "Hinzufügen", no plan (K52).
  final bool collects;

  /// Whether the main button plans the food ("Einplanen"), but no past day.
  final bool plansOnly;

  /// Whether the plan button's arrow plans several days, one per `planDays`.
  final bool offersPlanDays;

  /// Shows the "In den Vorrat" button, which runs this instead of eating.
  final VoidCallback? onStore;

  /// Shows "Ins Tagebuch", which submits here in place of [onSubmitted].
  final ValueChanged<InventoryItemEatSheetResult>? onEatInstead;

  /// Kcal of the whole meal on the button; null when a food lacks them.
  final ({double? kcal})? mealKcal;

  /// Shows "Noch etwas", which submits here to start a collection.
  final ValueChanged<InventoryItemEatSheetResult>? onCollectMore;

  /// Line above the name in place of the item's brand.
  final String? headerBrand;

  /// Line under the name in place of the stock.
  final String? headerCaption;

  /// Local image in place of the item's image.
  final Uint8List? headerImageBytes;

  /// Called when the amount, the day, or the meal changes.
  final ValueChanged<InventoryItemEatSelection>? onSelectionChanged;

  /// Head in place of the item's header and nutrition label.
  final Widget? header;

  /// Whether the item's picture opens "Icon ändern", as on the Vorrat page.
  final bool canChangeIcon;

  /// Whether the page shows its amount ruler.
  final bool showAmount;

  /// Whether the inedible link shows while unused; off where a menu has it.
  final bool showsInedibleLink;

  /// Opens the editor from the line naming missing values (hidden when null).
  /// Only a stock item checks its package size; eating needs no package.
  final VoidCallback? onCompleteValues;

  /// Shows the trash button ("Aussortieren"), which runs this.
  final VoidCallback? onRemove;

  @override
  ConsumerState<InventoryItemEatSheetBody> createState() =>
      _InventoryItemEatSheetBodyState();
}

class _InventoryItemEatSheetBodyState
    extends ConsumerState<InventoryItemEatSheetBody> {
  late final InventoryItemEatSheetControllerProvider _provider =
      inventoryItemEatSheetControllerProvider(
        item: widget.item,
        initialInventoryAmount: widget.initialInventoryAmount,
        initialLoggedAt: widget.initialLoggedAt,
        initialMealType: widget.initialMealType,
        hasOpenStock: widget.hasOpenStock,
      );
  final _fields = InventoryItemEatSheetFields();

  InventoryItemEatSheetController get _controller =>
      ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    _fields.sync(ref.read(_provider));
  }

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(_provider, (previous, next) {
      _fields.follow(previous, next, isMounted: () => mounted);
      widget.onSelectionChanged?.call((
        inventoryAmount: next.enteredInventoryAmount,
        loggedAt: next.loggedAt,
        mealType: next.mealType,
      ));
    });
    final state = ref.watch(_provider);
    final addMoreText = widget.addMoreActionText;
    final more = widget.onCollectMore;
    final amountField = state.usesPortionMode
        ? _fields.pieceWeight
        : _fields.inventoryAmount;
    final plansOnly = widget.plansOnly && !state.isPastDay;
    final l10n = AppLocalizations.of(context)!;

    return EatPageScaffold(
      whenControl: EatWhenMenu(
        loggedAt: state.loggedAt,
        today: state.today,
        mealType: state.mealType,
        onDayPicked: _controller.setLoggedDay,
        onMealTypeChanged: _controller.setMealType,
        allowsPlanDays: _canPlan,
      ),
      isPlan: state.isPlan || plansOnly,
      kcal: (widget.mealKcal ?? (kcal: state.nutrition?.eaten.kcal)).kcal,
      confirmLabel: widget.collects
          ? l10n.productSearchCollectAddAction
          : widget.confirmLabel,
      confirmButtonKey: _confirmKey,
      onConfirm: () => _submit(widget.confirmIntent, asPlan: plansOnly),
      // On a later day the confirm button plans already.
      onPlan: _canPlan && !widget.collects && !widget.plansOnly && !state.isPlan
          ? _plan
          : null,
      onPlanDays: widget.offersPlanDays ? _planDays : null,
      onStore: widget.onStore,
      onDelete: widget.onRemove,
      deleteTooltip: l10n.inventoryItemRemoveAction,
      onDiary: widget.onEatInstead == null
          ? null
          : () => _submit(widget.confirmIntent, to: widget.onEatInstead),
      cancelButtonKey: const Key('inventory_item_amount_dialog_cancel_button'),
      secondaryLabel: more == null ? addMoreText : l10n.productSearchMoreRow,
      secondaryButtonKey: more == null ? _addMoreKey : _moreKey,
      // Without a label the frame has no second button.
      onSecondary: () => _submit(InventoryItemEatSheetIntent.logOnly, to: more),
      children: [
        widget.header ??
            InventoryItemEatLabelSection(
              item: widget.item,
              state: state,
              brand: widget.headerBrand,
              caption: widget.headerCaption,
              imageBytes: widget.headerImageBytes,
              canChangeIcon: widget.canChangeIcon,
            ),
        if (_missingValues.isNotEmpty)
          EatMissingValuesHint(
            missing: _missingValues,
            onPressed: widget.onCompleteValues!,
          ),
        if (widget.showAmount)
          InventoryItemEatAmountSection(
            state: state,
            controller: _controller,
            amountField: amountField,
            inedibleAmount: _fields.inedibleAmount,
            showsInedibleLink: widget.showsInedibleLink,
          ),
        ?widget.footer,
      ],
    );
  }

  bool get _canPlan => widget.canPlan ?? widget.confirmLabel == null;
  List<ProductMissingValue> get _missingValues =>
      widget.onCompleteValues == null
      ? const []
      : missingItemValues(widget.item, checkPackageSize: !widget.hasOpenStock);

  /// Plans the food at once for the day at the top. The page closes as it
  /// is; showing the day first would rename the main button to "Einplanen".
  void _plan() => _submit(widget.confirmIntent, asPlan: true);

  Future<void> _planDays() async {
    final state = ref.read(_provider);
    final days = await showEatPlanDaysSheet(
      context,
      name: widget.item.name,
      today: state.today,
    );
    if (days != null && mounted) {
      _submit(widget.confirmIntent, asPlan: true, planDays: days);
    }
  }

  void _submit(
    InventoryItemEatSheetIntent intent, {
    bool asPlan = false,
    List<DateTime> planDays = const [],
    ValueChanged<InventoryItemEatSheetResult>? to,
  }) {
    final outcome = _controller.submit(
      intent,
      asPlan: asPlan,
      planDays: planDays,
    );
    if (outcome is! InventoryItemEatSubmitted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final onSubmitted = to ?? widget.onSubmitted;
    if (onSubmitted == null) {
      Navigator.of(context).pop(outcome.result);
    } else {
      onSubmitted(outcome.result);
    }
  }
}
