import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/app_layout_constants.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/features/diary/application/'
    'diary_quick_eat_inventory_provider.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_inventory_food_picker/diary_inventory_food_picker_status.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_inventory_food_picker/diary_inventory_food_tile.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_icon.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_portions.dart';
import 'package:yamt/features/inventory/presentation/widgets/inventory_kcal_comparison.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Food selected from the diary inventory quick-eat picker.
sealed class DiaryInventoryFoodSelection {
  /// Creates a diary inventory food selection.
  const new();
}

/// Inventory item selected from the diary quick-eat picker.
class DiaryInventoryItemFoodSelection extends DiaryInventoryFoodSelection {
  /// Creates an inventory item selection.
  const new(this.item);

  /// Selected inventory item.
  final InventoryItem item;
}

/// Prepared meal selected from the diary quick-eat picker.
class DiaryPreparedMealFoodSelection extends DiaryInventoryFoodSelection {
  /// Creates a prepared meal selection.
  const new(this.meal);

  /// Selected prepared meal.
  final PreparedMeal meal;
}

/// Vorrat meal picked from the diary quick-eat picker that still waits for
/// the cook, in the pot or with open rows. The diary opens it to finish.
class DiaryOpenPreparedMealSelection extends DiaryInventoryFoodSelection {
  /// Creates an open meal selection.
  const new(this.meal);

  /// Selected meal in the pot or with open rows.
  final PreparedMeal meal;
}

/// Lazily loads inventory and prepared meals inside the quick-eat sheet.
class DiaryInventoryFoodPickerSheet extends ConsumerWidget {
  /// Creates lazy diary inventory picker sheet.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryState = ref.watch(diaryQuickEatInventoryProvider);

    return _DiaryInventoryFoodPickerShell(
      child: inventoryState.when(
        loading: () => const DiaryInventoryFoodPickerLoading(),
        error: (_, _) {
          return DiaryInventoryFoodPickerError(
            onRetry: () => ref.invalidate(diaryQuickEatInventoryProvider),
          );
        },
        data: (inventoryData) {
          return _DiaryInventoryFoodPickerContent(
            items: inventoryData.items,
            meals: inventoryData.meals,
            openMeals: inventoryData.openMeals,
          );
        },
      ),
    );
  }
}

/// Inventory and prepared-meal picker used by diary quick eat.
class DiaryInventoryFoodPicker extends StatelessWidget {
  /// Creates inventory and prepared-meal picker.
  const new({
    required this.items,
    required this.meals,
    this.openMeals = const <PreparedMeal>[],
    super.key,
  });

  /// Row key of the Vorrat item [itemId].
  static Key itemKey(String itemId) =>
      ValueKey<String>('diary-inventory-food-item-$itemId');

  /// Row key of the prepared meal [mealId].
  static Key mealKey(String mealId) =>
      ValueKey<String>('diary-inventory-food-meal-$mealId');

  /// Available inventory items.
  final List<InventoryItem> items;

  /// Available prepared meals.
  final List<PreparedMeal> meals;

  /// Meals in the pot or with open rows, shown greyed out.
  final List<PreparedMeal> openMeals;

  @override
  Widget build(BuildContext context) {
    return _DiaryInventoryFoodPickerShell(
      child: _DiaryInventoryFoodPickerContent(
        items: items,
        meals: meals,
        openMeals: openMeals,
      ),
    );
  }
}

class _DiaryInventoryFoodPickerShell extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: AppInsets.pageLarge,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.diaryQuickEatInventoryTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.62,
                      ),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DiaryInventoryFoodPickerContent extends ConsumerWidget {
  const new({
    required this.items,
    required this.meals,
    required this.openMeals,
  });

  final List<InventoryItem> items;
  final List<PreparedMeal> meals;
  final List<PreparedMeal> openMeals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final icons = ref.watch(itemIconsProvider);
    final mealCount = items.length + meals.length;
    final visibleCount = mealCount + openMeals.length;

    if (visibleCount == 0) {
      return Center(
        child: Padding(
          padding: AppInsets.card,
          child: Text(l10n.diaryQuickEatInventoryEmpty),
        ),
      );
    }

    final itemBars = [
      for (final item in items) inventoryItemKcalComparison(l10n, item),
    ];
    final mealBars = [
      for (final meal in [...meals, ...openMeals])
        preparedMealKcalComparison(l10n, meal),
    ];
    final pictureWidth = kcalComparisonWidth(context, [
      ...itemBars,
      ...mealBars,
    ]);

    return ListView.builder(
      itemCount: visibleCount,
      itemBuilder: (context, index) {
        if (index < items.length) {
          final item = items[index];
          return DiaryInventoryFoodTile(
            key: DiaryInventoryFoodPicker.itemKey(item.id),
            imageUrl: item.imageUrl,
            icon: inventoryItemIcon(item, icons),
            title: item.name,
            kcal: itemBars[index],
            pictureWidth: pictureWidth,
            subtitle: item.brand,
            onTap: () =>
                Navigator.of(context)
                    .pop(DiaryInventoryItemFoodSelection(item)),
          );
        }

        if (index >= mealCount) {
          final meal = openMeals[index - mealCount];
          return DiaryInventoryFoodTile(
            key: DiaryInventoryFoodPicker.mealKey(meal.id),
            imageUrl: meal.imageUrl,
            icon: icons.shownIcon(meal.name, null),
            imageBytes: _storedMealImageBytes(ref, meal),
            title: meal.name,
            kcal: mealBars[index - items.length],
            pictureWidth: pictureWidth,
            // The pot comes first, as in the Vorrat list and on the tap.
            subtitle: meal.isInPot
                ? l10n.inventoryMealInPot
                : l10n.cookedOpenRows(meal.pendingRecipeIngredients.length),
            isMuted: true,
            onTap: () =>
                Navigator.of(context).pop(DiaryOpenPreparedMealSelection(meal)),
          );
        }

        final meal = meals[index - items.length];
        return DiaryInventoryFoodTile(
          key: DiaryInventoryFoodPicker.mealKey(meal.id),
          imageUrl: meal.imageUrl,
          icon: icons.shownIcon(meal.name, null),
          imageBytes: _storedMealImageBytes(ref, meal),
          title: meal.name,
          kcal: mealBars[index - items.length],
          pictureWidth: pictureWidth,
          subtitle:
              (meal.isServedInPieces
              ? l10n.preparedMealPiecesRemaining
              : l10n.preparedMealPortionsRemaining)(
                formatPreparedMealPortions(
                  meal.remainingPortions,
                  localeName: l10n.localeName,
                ),
                meal.totalPortions,
              ),
          onTap: () =>
              Navigator.of(context).pop(DiaryPreparedMealFoodSelection(meal)),
        );
      },
    );
  }

  static Uint8List? _storedMealImageBytes(WidgetRef ref, PreparedMeal meal) {
    final imageRef = maybeLocalImageAssetRef(meal.imageAssetId);
    if (imageRef == null) {
      return null;
    }
    return ref.watch(localImageBytesProvider(imageRef)).asData?.value;
  }
}
