import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/constants/app_shopping_constants.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_item_icons_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_page_view.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_shelf_cleanup.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_flights.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_line_cut.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_page_body.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_page/shopping_state_switch.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The shopping list, "Zuhause" and "Im Laden".
class ShoppingListPage extends ConsumerStatefulWidget {
  /// The shopping list page.
  const new({
    this.suggestions = const AsyncData([]),
    this.onRetrySuggestions,
    this.stockImages = const {},
    super.key,
  });

  /// What the plans need and the stock runs out of, which a later feature
  /// knows: the tiles of "Geht aus" and of "Zuletzt verwendet", and hits
  /// while something is typed.
  final AsyncValue<List<ShoppingSuggestion>> suggestions;

  /// Loads [suggestions] again after they failed, composed by the feature
  /// that owns them.
  final VoidCallback? onRetrySuggestions;

  /// The current image of each Vorrat item by its id, which a later feature
  /// knows. An entry tied to one of them shows its image in place of its
  /// drawn icon; the entry keeps that image for when the item is gone.
  final Map<String, String> stockImages;

  @override
  ConsumerState<ShoppingListPage> createState() => _ShoppingListPageState();
}

class _ShoppingListPageState extends ConsumerState<ShoppingListPage> {
  final _flights = ShoppingFlights();
  var _isInShop = false;

  /// The images of [ShoppingListPage.stockImages] for the sheets, which stay
  /// open while a new map arrives.
  late final ValueNotifier<Map<String, String>> _stockImages = ValueNotifier(
    widget.stockImages,
  );

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(shoppingListControllerProvider.notifier).processDue());
    _keepStockImages();
  }

  @override
  void dispose() {
    _stockImages.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ShoppingListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!mapEquals(oldWidget.stockImages, widget.stockImages)) {
      // Not now: a sheet that listens must not rebuild during this build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _stockImages.value = widget.stockImages;
      });
      _keepStockImages();
    }
  }

  /// Stores the images the tiles show on their entries, so that they keep
  /// the last one when its Vorrat item is gone.
  void _keepStockImages() {
    if (widget.stockImages.isEmpty) return;
    unawaited(
      ref
          .read(shoppingListControllerProvider.notifier)
          .keepStockImages(widget.stockImages),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // The entries shown here get their drawn icons.
    ref
      ..watch(shoppingItemIconsControllerProvider)
      // Runs while the page shows; there is nothing to show for it.
      ..listen(shoppingShelfCleanupProvider, (_, _) {});
    final viewAsync = ref.watch(shoppingPageViewProvider);
    return Scaffold(
      // "Zuhause" makes room for the keyboard itself.
      resizeToAvoidBottomInset: false,
      appBar: _appBar(context, viewAsync.value),
      body: ShoppingFlightScope(
        flights: _flights,
        child: viewAsync.when(
          data: (view) => ShoppingPageBody(
            view: view,
            isInShop: _isInShop,
            onAdd: () => _setInShop(false),
            suggestions: widget.suggestions,
            stockImages: _stockImages,
            onRetrySuggestions: widget.onRetrySuggestions,
          ),
          loading: () => const AppLoadingView(),
          error: (error, stackTrace) => AppErrorRetryView(
            onRetry: () => unawaited(
              ref.read(shoppingListControllerProvider.notifier).refresh(),
            ),
            message: l10n.shoppingListLoadFailed,
            retryLabel: l10n.shoppingListRetryAction,
          ),
        ),
      ),
    );
  }

  AppBar _appBar(BuildContext context, ShoppingPageView? view) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final openCount = view == null
        ? null
        : l10n.shoppingListOpenCount(view.openCount);
    final isBeside = _isRoomForSwitch(context, openCount);
    final stateSwitch = ShoppingStateSwitch(
      isInShop: _isInShop,
      onChanged: _setInShop,
    );
    return AppBar(
      toolbarHeight: AppShopping.pageBarHeight,
      leading: IconButton(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () => _onBackPressed(context),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      titleSpacing: 0,
      // Only a title too big even on its own shrinks.
      title: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeShopping),
            if (openCount != null)
              Text(
                openCount,
                key: ShoppingListPageKeys.titleCount,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      actions: [
        if (isBeside) ...[stateSwitch, const SizedBox(width: AppSpacing.xxl)],
      ],
      bottom: isBeside ? null : _ownLine(context, stateSwitch),
    );
  }

  /// Whether the switch fits beside the title with a gap between them.
  bool _isRoomForSwitch(BuildContext context, String? openCount) {
    final theme = Theme.of(context);
    // The app bar caps the text size of its title.
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: AppShopping.barTitleMaxTextScale);
    double widthOf(String text, TextStyle? style) {
      final measure = shoppingMeasure(context, style, textScaler: scaler);
      final width = measure.width(text);
      measure.dispose();
      return width;
    }

    final title = math.max(
      widthOf(
        AppLocalizations.of(context)!.homeShopping,
        theme.textTheme.titleLarge,
      ),
      openCount == null ? 0.0 : widthOf(openCount, theme.textTheme.bodyMedium),
    );
    return ShoppingStateSwitch.heightOf(context) <= AppShopping.pageBarHeight &&
        kToolbarHeight +
                title +
                AppSpacing.md +
                ShoppingStateSwitch.widthOf(context) +
                AppSpacing.xxl <=
            MediaQuery.sizeOf(context).width -
                MediaQuery.paddingOf(context).horizontal;
  }

  /// The switch on its own line under the title.
  PreferredSizeWidget _ownLine(BuildContext context, Widget stateSwitch) =>
      PreferredSize(
        preferredSize: Size.fromHeight(
          ShoppingStateSwitch.heightOf(context) + AppSpacing.xs,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            0,
            AppSpacing.xxl,
            AppSpacing.xs,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FittedBox(fit: BoxFit.scaleDown, child: stateSwitch),
          ),
        ),
      );

  void _setInShop(bool isInShop) => setState(() => _isInShop = isInShop);

  void _onBackPressed(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.homeInventory);
  }
}
