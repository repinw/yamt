import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_list_top_fade.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_section_heading.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The hits of a typed search (K14): the own packs and plain foods in a card
/// on top, then the brand hits under "Bestimmte Marke", then why there are
/// none.
class ProductSearchHubSearchResults extends StatelessWidget {
  /// Creates the hits.
  const new({
    required this.cardRows,
    required this.brandRows,
    required this.isSearching,
    required this.hasFailed,
    required this.isOffline,
    required this.onRetry,
    required this.nothingFoundActions,
    required this.rowBuilder,
    this.cardLine,
    this.brandLine,
    this.footer,
    super.key,
  });

  /// Key of the text shown for an empty result.
  static const emptyStateKey = Key('product_search_hub_search_empty_state');

  /// Key of the text shown instead of an empty result while offline.
  static const offlineStateKey = Key('product_search_hub_search_offline_state');

  /// The own packs, then the plain foods.
  final List<ProductSearchRow> cardRows;

  /// The brand hits.
  final List<ProductSearchRow> brandRows;

  /// The line above the card (K62), if one stands there.
  final ProductSearchGroupLine? cardLine;

  /// The line beside the heading of the brand hits; null for the usual.
  final ProductSearchGroupLine? brandLine;

  /// Whether the search request is running.
  final bool isSearching;

  /// Whether the last search failed.
  final bool hasFailed;

  /// Whether the device is offline, so an empty result says why.
  final bool isOffline;

  /// Searches again.
  final VoidCallback onRetry;

  /// Stands directly under "nothing found" (K13).
  final Widget nothingFoundActions;

  /// Builds the row of a food.
  final Widget Function(ProductSearchRow row) rowBuilder;

  /// Ends the hits and scrolls with them.
  final Widget? footer;

  /// Whether the page says that nothing was found, or that it cannot search
  /// offline, and so shows [nothingFoundActions].
  static bool showsNothingFound({
    required bool hasRows,
    required bool isSearching,
    required bool hasFailed,
    required bool isOffline,
  }) => !hasRows && !isSearching && (isOffline || !hasFailed);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ProductSearchListTopFade(
          list: CustomScrollView(
            key: const Key('product_search_hub_search_result_list'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const ClampingScrollPhysics(),
            slivers: [
              // The room below the search field (K83).
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xs)),
              if (cardLine case final line?)
                SliverToBoxAdapter(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: ProductSearchGroupLineText(line: line),
                  ),
                ),
              if (cardRows.isNotEmpty)
                SliverToBoxAdapter(
                  child: ProductSearchTopCard(
                    rows: cardRows,
                    rowBuilder: rowBuilder,
                  ),
                ),
              if (brandRows.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: ProductSearchSectionHeading(
                    title: AppLocalizations.of(context)!
                        .productSearchBrandHeading,
                    line: brandLine,
                  ),
                ),
                SliverList.separated(
                  itemCount: brandRows.length,
                  separatorBuilder: (_, _) => const _RowRule(),
                  itemBuilder: (_, index) => rowBuilder(brandRows[index]),
                ),
              ],
              SliverToBoxAdapter(child: _state(context)),
              if (footer case final footer?) SliverToBoxAdapter(child: footer),
            ],
          ),
        ),
        if (isSearching && brandRows.isNotEmpty)
          const LinearProgressIndicator(),
      ],
    );
  }

  Widget _state(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Offline a failed search is the missing connection too.
    if (hasFailed && !isOffline) {
      return _SearchNote(
        message: l10n.productSearchHubSearchLoadFailed,
        messageKey: const Key('product_search_hub_search_error'),
        below: FilledButton.icon(
          key: const Key('product_search_hub_search_retry_button'),
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(l10n.productSearchHubSearchRetryAction),
        ),
      );
    }
    if (brandRows.isNotEmpty) return const SizedBox.shrink();
    if (isSearching) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Center(
          child: Semantics(
            label: l10n.productSearchHubSearchLoading,
            child: const CircularProgressIndicator(
              key: Key('product_search_hub_search_loading'),
            ),
          ),
        ),
      );
    }
    // Offline an empty result does not mean that the product is unknown.
    if (isOffline) {
      return _SearchNote(
        message: l10n.productSearchHubSearchOfflineState,
        messageKey: offlineStateKey,
        below: cardRows.isEmpty ? nothingFoundActions : null,
      );
    }
    if (cardRows.isNotEmpty) return const SizedBox.shrink();
    return _SearchNote(
      message: l10n.productSearchHubSearchEmptyState,
      messageKey: emptyStateKey,
      below: nothingFoundActions,
    );
  }
}

/// The framed card of the rows that stand on top of the hits (K14).
class ProductSearchTopCard extends StatelessWidget {
  /// Creates the card of [rows].
  const new({required this.rows, required this.rowBuilder, super.key});

  /// The rows, ruled off from each other.
  final List<ProductSearchRow> rows;

  /// Builds the row of one of [rows].
  final Widget Function(ProductSearchRow row) rowBuilder;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: FoodLabelColors.of(context).card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Column(
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) const _RowRule(),
              rowBuilder(row),
            ],
          ],
        ),
      ),
    );
  }
}

class _RowRule extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: FoodLabelColors.of(context).rule);
}

class _SearchNote extends StatelessWidget {
  const new({required this.message, required this.messageKey, this.below});

  final String message;
  final Key messageKey;
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxxl),
      child: Column(
        children: [
          Text(
            message,
            key: messageKey,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (below case final below?) ...[
            const SizedBox(height: AppSpacing.xl),
            below,
          ],
        ],
      ),
    );
  }
}
