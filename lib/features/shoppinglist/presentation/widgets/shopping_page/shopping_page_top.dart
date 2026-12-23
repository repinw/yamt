import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/widgets/app_state_views.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_scope.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_recipe_filter.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_list_scope_controller.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_page_view.dart';
import 'package:yamt/features/shoppinglist/presentation/controllers/shopping_private_list_status.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_empty_message.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_scope_bar.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// What scrolls away above the entries, on "Zuhause" and "Im Laden" alike:
/// the switch of a shared household, the failure of the private list, the
/// recipe chips and, with no entry, what the list says then.
class ShoppingPageTop extends ConsumerWidget {
  /// Creates the top of [view].
  const new({
    required this.view,
    required this.filter,
    required this.emptyText,
    super.key,
  });

  /// What the page shows.
  final ShoppingPageView view;

  /// The recipe chips and the entries of the state shown.
  final ShoppingRecipeFilter filter;

  /// What the page says while no entry shows.
  final String emptyText;

  static const _side = EdgeInsets.symmetric(horizontal: AppSpacing.xxl);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          if (ref.watch(shoppingListIsSharedProvider))
            Padding(
              padding: _side,
              child: ShoppingListScopeBar(counts: view.scopeCounts),
            ),
          if (view.scope != ShoppingListScope.household &&
              ref.watch(shoppingPrivateListFailedProvider))
            Padding(
              padding: _side,
              child: AppErrorRetryView(
                message: l10n.shoppingPrivateListLoadFailed,
                retryLabel: l10n.shoppingListRetryAction,
                retryButtonKey: ShoppingListPageKeys.privateRetryButton,
                onRetry: () => unawaited(
                  ref.read(shoppingListControllerProvider.notifier).refresh(),
                ),
              ),
            ),
          if (filter.chips.isNotEmpty) _chips(context, ref),
          if (filter.entries.isEmpty)
            Padding(
              padding: _side,
              child: ShoppingEmptyMessage(
                message: emptyText,
                icon: Icons.shopping_bag_rounded,
              ),
            ),
        ],
      ),
    );
  }

  Widget _chips(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: _side,
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          for (final recipe in [null, ...filter.chips])
            ChoiceChip(
              key: recipe == null
                  ? ShoppingListPageKeys.recipeChipAll
                  : ShoppingListPageKeys.recipeChip(recipe),
              label: Text(recipe ?? l10n.shoppingListAllRecipes),
              selected: recipe == filter.picked,
              onSelected: (_) => ref
                  .read(shoppingRecipePickControllerProvider.notifier)
                  .pick(recipe),
            ),
        ],
      ),
    );
  }
}
