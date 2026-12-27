import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_sort_controller.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The button at the end of the heading "Rezepte": it names the order of the
/// recipes and offers the four of them.
class CookbookSortButton extends ConsumerWidget {
  /// Creates the button.
  const new({super.key});

  /// Key of the button.
  static const buttonKey = ValueKey<String>('cookbook-sort');

  /// Key of the menu entry of [order].
  static ValueKey<String> entryKey(CookbookSortOrder order) {
    final part = switch (order) {
      CookbookSortOrder.lastCooked => 'recent-cook',
      CookbookSortOrder.newest => 'newest',
      CookbookSortOrder.name => 'name',
      CookbookSortOrder.fewestKcal => 'kcal',
    };
    return ValueKey<String>('cookbook-sort-$part');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final chosen = ref.watch(cookbookSortControllerProvider);
    final theme = Theme.of(context);
    final ink = FoodLabelColors.of(context).ink;
    String label(CookbookSortOrder order) => switch (order) {
      CookbookSortOrder.lastCooked => l10n.cookbookSortLastCooked,
      CookbookSortOrder.newest => l10n.cookbookSortNewestFirst,
      CookbookSortOrder.name => l10n.cookbookSortAlphabetical,
      CookbookSortOrder.fewestKcal => l10n.cookbookSortFewestKcal,
    };

    return PopupMenuButton<CookbookSortOrder>(
      key: buttonKey,
      borderRadius: BorderRadius.circular(AppRadius.md),
      onSelected: (order) => unawaited(
        ref.read(cookbookSortControllerProvider.notifier).choose(order),
      ),
      itemBuilder: (_) => [
        for (final order in CookbookSortOrder.values)
          PopupMenuItem(
            key: entryKey(order),
            value: order,
            child: Semantics(
              selected: order == chosen,
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: Text(label(order))),
                  if (order == chosen) const Icon(Icons.check_rounded),
                ],
              ),
            ),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.tight,
          children: [
            Flexible(
              child: Text(
                label(chosen),
                style: theme.textTheme.titleSmall?.copyWith(color: ink),
              ),
            ),
            Icon(Icons.expand_more_rounded, color: ink),
          ],
        ),
      ),
    );
  }
}
