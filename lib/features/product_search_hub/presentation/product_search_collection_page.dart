import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collection_save_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_amount_sheet.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_view.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Told that the list on the route [list] saved all of [foods].
typedef ProductSearchCollectionSaved = void Function(
  Route<Object?> list,
  List<CollectedFood> foods,
);

/// The list of everything collected (K26, K34), over the search. It saves and
/// plans itself and stays in front meanwhile (S83). It closes by itself when
/// nothing is left.
class ProductSearchCollectionPage extends ConsumerStatefulWidget {
  /// Creates the list of the search [args].
  const new({required this.args, required this.onSaved, super.key});

  /// Route args of the search.
  final ProductSearchHubRouteArgs args;

  /// Closes the list and the search once all is saved.
  final ProductSearchCollectionSaved onSaved;

  /// Opens the list.
  static Future<void> open(
    BuildContext context,
    ProductSearchHubRouteArgs args,
    ProductSearchCollectionSaved onSaved,
  ) => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => ProductSearchCollectionPage(args: args, onSaved: onSaved),
    ),
  );

  @override
  ConsumerState<ProductSearchCollectionPage> createState() =>
      _ProductSearchCollectionPageState();
}

class _ProductSearchCollectionPageState
    extends ConsumerState<ProductSearchCollectionPage> {
  // The foods as they stood when the save started. The list shows them until
  // it closes, so nothing in it changes while it saves.
  List<CollectedFood>? _saving;

  ProductSearchCollectionController get _controller =>
      ref.read(productSearchCollectionControllerProvider.notifier);

  @override
  Widget build(BuildContext context) {
    final collection = ref.watch(productSearchCollectionControllerProvider);
    final isBusy = _saving != null;
    final plans = productSearchCollectionPlans(
      collection,
      widget.args,
      ref.watch(clockProvider)(),
    );
    final canSave = plans ? collection.canPlan : collection.canSave;

    return PopScope(
      canPop: !isBusy,
      child: ProductSearchCollectionView(
        args: widget.args,
        foods: _saving ?? collection.foods,
        isBusy: isBusy,
        onBack: () => Navigator.of(context).pop(),
        onAmountPressed: _changeAmount,
        onRemove: _remove,
        onSave: canSave ? () => unawaited(_save()) : null,
        onPlan: () => unawaited(_save(asPlan: true)),
        onPlanDays: () => unawaited(_planDays()),
      ),
    );
  }

  Future<void> _save({
    bool asPlan = false,
    List<DateTime> planDays = const [],
  }) async {
    if (_saving != null) return;
    final foods = ref.read(productSearchCollectionControllerProvider).foods;
    setState(() => _saving = foods);
    final saved = await saveProductSearchCollection(
      context: context,
      args: widget.args,
      asPlan: asPlan,
      planDays: planDays,
    );
    if (!mounted) return;
    // A saved list stays as it is until the search closes it.
    if (saved) return widget.onSaved(ModalRoute.of(context)!, foods);
    setState(() => _saving = null);
  }

  Future<void> _planDays() async {
    final l10n = AppLocalizations.of(context)!;
    final foods = ref.read(productSearchCollectionControllerProvider).foods;
    final days = await showEatPlanDaysSheet(
      context,
      name: foods.length == 1
          ? l10n.inventoryRowInfo(
              l10n.eatPagePlanIconTooltip,
              foods.single.name,
            )
          : l10n.productSearchPlanDaysTitle(foods.length),
      today: ref.read(clockProvider)(),
    );
    if (days != null && mounted) {
      await _save(asPlan: true, planDays: days);
    }
  }

  void _remove(CollectedFood food) {
    _controller.remove(food.key);
    if (ref.read(productSearchCollectionControllerProvider).isEmpty) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _changeAmount(CollectedFood food) async {
    final controller = _controller;
    final amount = await showProductSearchAmountSheet(
      context,
      food: food.name,
      amount: food.amount,
      // An amount of the diary may be taken away; saving then waits (K30).
      allowsEmpty: widget.args.isDiary,
    );
    if (amount != null) controller.changeAmount(food.key, amount);
  }
}
