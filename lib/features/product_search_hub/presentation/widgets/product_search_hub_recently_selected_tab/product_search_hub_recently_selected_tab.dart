import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_hub_recent_items.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_hub_rows.dart';
import 'package:yamt/features/product_search_hub/presentation/widgets/'
    'product_search_section_heading.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// "Zuletzt": the recently picked foods, shown while the search field is
/// empty (K12). Without any, one quiet line stands there without the heading,
/// and nothing while foods are collected (K48).
class ProductSearchHubRecentlySelectedTab extends ConsumerWidget {
  /// Creates the list.
  const new({
    required this.isCollecting,
    required this.rowBuilder,
    this.footer,
    super.key,
  });

  /// Whether foods are collected.
  final bool isCollecting;

  /// Builds the row of a food.
  final Widget Function(ProductSearchRow row) rowBuilder;

  /// Ends the list and scrolls with it.
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final footer = this.footer;
    // A state fills the page; before a footer it takes only its own height.
    Widget state(Widget child) => footer == null
        ? SliverFillRemaining(hasScrollBody: false, child: child)
        : SliverToBoxAdapter(child: child);
    return ref
        .watch(productSearchHubRecentRowsProvider)
        .when(
          loading: () => _ProductSearchHubRecentlySelectedSection(
            footer: footer,
            sliver: state(
              _ProductSearchHubRecentlySelectedLoading(
                label: l10n.productSearchHubRecentlySelectedLoading,
              ),
            ),
          ),
          error: (error, stackTrace) =>
              _ProductSearchHubRecentlySelectedSection(
                footer: footer,
                sliver: state(
                  _ProductSearchHubRecentlySelectedError(
                    message: l10n.productSearchHubRecentlySelectedLoadFailed,
                    retryLabel:
                        l10n.productSearchHubRecentlySelectedRetryAction,
                    onRetry: () =>
                        ref.invalidate(productSearchHubRecentItemsProvider),
                  ),
                ),
              ),
          data: (rows) {
            if (rows.isNotEmpty) {
              return _ProductSearchHubRecentlySelectedSection(
                scrollKey: const Key(
                  'product_search_hub_recently_selected_list',
                ),
                footer: footer,
                sliver: SliverList.separated(
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    color: FoodLabelColors.of(context).rule,
                  ),
                  itemBuilder: (_, index) => rowBuilder(rows[index]),
                ),
              );
            }
            return _ProductSearchHubRecentlySelectedSection(
              hasHeading: false,
              footer: footer,
              sliver: isCollecting
                  ? const SliverToBoxAdapter()
                  : state(
                      _ProductSearchHubRecentlySelectedEmpty(
                        message:
                            l10n.productSearchHubRecentlySelectedEmptyState,
                      ),
                    ),
            );
          },
        );
  }
}

/// The heading "Zuletzt" over [sliver]. With a [footer] the heading scrolls
/// along, so a very low page does not overflow.
class _ProductSearchHubRecentlySelectedSection extends StatelessWidget {
  const new({
    required this.sliver,
    required this.footer,
    this.hasHeading = true,
    this.scrollKey,
  });

  final Widget sliver;
  final Widget? footer;
  final bool hasHeading;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    final footer = this.footer;
    final heading = hasHeading
        ? ProductSearchSectionHeading(
            title: AppLocalizations.of(context)!.productSearchRecent,
          )
        : null;
    final scroll = CustomScrollView(
      key: scrollKey,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (footer != null && heading != null)
          SliverToBoxAdapter(child: heading),
        sliver,
        if (footer != null) SliverToBoxAdapter(child: footer),
      ],
    );
    if (footer != null || heading == null) return scroll;
    return Column(
      children: [
        heading,
        Expanded(child: scroll),
      ],
    );
  }
}

class _ProductSearchHubRecentlySelectedLoading extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: label,
        child: const CircularProgressIndicator(
          key: Key('product_search_hub_recently_selected_loading'),
        ),
      ),
    );
  }
}

class _ProductSearchHubRecentlySelectedError extends StatelessWidget {
  const new({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            key: const Key('product_search_hub_recently_selected_error'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            key: const Key('product_search_hub_recently_selected_retry_button'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}

class _ProductSearchHubRecentlySelectedEmpty extends StatelessWidget {
  const new({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        key: const Key('product_search_hub_recently_selected_empty_state'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: FoodLabelColors.of(context).muted),
      ),
    );
  }
}
