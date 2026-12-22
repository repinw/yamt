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
  const new({required this.isCollecting, required this.rowBuilder, super.key});

  /// Whether foods are collected.
  final bool isCollecting;

  /// Builds the row of a food.
  final Widget Function(ProductSearchRow row) rowBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ref
        .watch(productSearchHubRecentRowsProvider)
        .when(
          loading: () => _ProductSearchHubRecentlySelectedSection(
            child: _ProductSearchHubRecentlySelectedLoading(
              label: l10n.productSearchHubRecentlySelectedLoading,
            ),
          ),
          error: (error, stackTrace) =>
              _ProductSearchHubRecentlySelectedSection(
                child: _ProductSearchHubRecentlySelectedError(
                  message: l10n.productSearchHubRecentlySelectedLoadFailed,
                  retryLabel: l10n.productSearchHubRecentlySelectedRetryAction,
                  onRetry: () =>
                      ref.invalidate(productSearchHubRecentItemsProvider),
                ),
              ),
          data: (rows) {
            if (rows.isNotEmpty) {
              return _ProductSearchHubRecentlySelectedSection(
                child: _ProductSearchHubRecentlySelectedList(
                  rows: rows,
                  rowBuilder: rowBuilder,
                ),
              );
            }
            if (isCollecting) return const SizedBox.shrink();
            return _ProductSearchHubRecentlySelectedEmpty(
              message: l10n.productSearchHubRecentlySelectedEmptyState,
            );
          },
        );
  }
}

/// The heading "Zuletzt" over [child].
class _ProductSearchHubRecentlySelectedSection extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProductSearchSectionHeading(
          title: AppLocalizations.of(context)!.productSearchRecent,
        ),
        Expanded(child: child),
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

class _ProductSearchHubRecentlySelectedList extends StatelessWidget {
  const new({required this.rows, required this.rowBuilder});

  final List<ProductSearchRow> rows;
  final Widget Function(ProductSearchRow row) rowBuilder;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: const Key('product_search_hub_recently_selected_list'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.zero,
      itemCount: rows.length,
      separatorBuilder: (_, _) =>
          Divider(height: 1, color: FoodLabelColors.of(context).rule),
      itemBuilder: (_, index) => rowBuilder(rows[index]),
    );
  }
}
