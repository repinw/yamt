import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';
import 'package:yamt/features/product_search_hub/presentation/models/'
    'product_search_hub_route_args.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_collection_page.dart';
import 'package:yamt/features/product_search_hub/presentation/'
    'product_search_hub_collection_save_flow.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_guard.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_collection_view.dart';

/// The search with what it collects: it asks before it closes over collected
/// foods (K31), saves them from the bar or opens their list, and closes once
/// all of them are saved (K30).
class ProductSearchCollectionHost extends ConsumerStatefulWidget {
  /// Creates the host of the search that [builder] builds.
  const new({
    required this.args,
    required this.onSaved,
    required this.builder,
    super.key,
  });

  /// Route args of the search.
  final ProductSearchHubRouteArgs args;

  /// Closes the search.
  final VoidCallback onSaved;

  /// Builds the search with what its bar does.
  final Widget Function(VoidCallback onOpenList, VoidCallback onSave) builder;

  @override
  ConsumerState<ProductSearchCollectionHost> createState() =>
      _ProductSearchCollectionHostState();
}

class _ProductSearchCollectionHostState
    extends ConsumerState<ProductSearchCollectionHost> {
  // What the list saved; shown in place of the search while both close.
  List<CollectedFood>? _savedFromList;

  @override
  Widget build(BuildContext context) {
    if (_savedFromList case final foods?) {
      return ProductSearchCollectionView(
        args: widget.args,
        foods: foods,
        isBusy: true,
      );
    }
    // Only a search with the plus sees the collection, so a search opened
    // over it never takes its foods.
    final collection = widget.args.offersPlus
        ? ref.watch(productSearchCollectionControllerProvider)
        : const ProductSearchCollection();
    return ProductSearchCollectionGuard(
      count: collection.foods.length,
      isDiary: widget.args.isDiary,
      isSaving: collection.isSaving,
      child: widget.builder(
        () => _openList(isSaving: collection.isSaving),
        () => unawaited(_saveFromBar()),
      ),
    );
  }

  void _openList({required bool isSaving}) {
    if (isSaving) return;
    unawaited(
      ProductSearchCollectionPage.open(
        context,
        widget.args,
        (list, foods) => unawaited(_closeSavedList(list, foods)),
      ),
    );
  }

  Future<void> _saveFromBar() async {
    final saved = await saveProductSearchCollection(
      context: context,
      args: widget.args,
    );
    if (saved && mounted) widget.onSaved();
  }

  // The list saved everything (S83): the search under it gives way to a copy
  // of the list first, so it never shows while the list and it close.
  Future<void> _closeSavedList(
    Route<Object?> list,
    List<CollectedFood> foods,
  ) async {
    setState(() => _savedFromList = foods);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    Navigator.of(context).removeRoute(list);
    widget.onSaved();
  }
}
