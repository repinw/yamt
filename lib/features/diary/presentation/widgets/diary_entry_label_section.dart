import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/constants/hero_tags.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/item_icons.dart';
import 'package:yamt/core/widgets/nutrition_facts_rows.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_nutrition_facts.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_entry_ingredients.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_head.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_label_table.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_recipe_picture.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_sheet_l10n.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// Head of the diary entry pages: the entry's picture, its name and brand
/// line, and the values of its nutrition label. A recipe plan shows the recipe
/// picture as it is now ([eatRecipePicture]). An eaten entry keeps the picture
/// it was saved with; without one it shows the recipe picture too, as do
/// portions of the meal of a recipe's last cooking.
///
/// The picture is the landing spot of the image that flies in from the diary
/// row.
EatHead diaryEntryHead({
  required BuildContext context,
  required WidgetRef ref,
  required CalorieEntry entry,
  required bool isPlan,
}) {
  final l10n = AppLocalizations.of(context)!;
  final imageRef = maybeLocalImageAssetRef(entry.imageAssetId);
  final imageBytes = imageRef == null
      ? null
      : ref.watch(localImageBytesProvider(imageRef)).asData?.value;
  final icons = ref.watch(itemIconsProvider);
  final hasOwnPicture = entry.imageUrl != null || entry.imageAssetId != null;
  final recipe = eatRecipePicture(
    ref,
    // A recipe plan lists no foods.
    recipeId: entry.bundleComponents.isEmpty && (isPlan || !hasOwnPicture)
        ? entry.bundleSourceTemplateId
        : null,
    mealId: hasOwnPicture ? null : entry.bundleSourcePreparedMealId,
  );

  return EatHead(
    name: entry.name,
    facts: entry.nutritionPending
        ? const <NutritionFactsRow>[]
        : _rows(context, entry),
    brand: _brandLine(l10n, entry),
    imageUrl: recipe == null ? entry.imageUrl : recipe.imageUrl,
    imageBytes: recipe == null ? imageBytes : recipe.imageBytes,
    icon: recipe == null ? icons.shownIcon(entry.name, entry.icon) : null,
    foods:
        recipe?.foods ??
        [
          for (final food in diaryBundleIngredients(
            icons,
            entry,
            l10n.localeName,
          ))
            food.food,
        ],
    heroTag: HeroTags.loggedEntryImage(entry.id),
  );
}

// The rows of the head and of the table. While the values are estimated, the
// energy starts with "≈", as the kcal of the diary row do.
List<NutritionFactsRow> _rows(BuildContext context, CalorieEntry entry) {
  List<NutritionFactsRow> rows({bool isApproximate = false}) =>
      nutritionFactsRows(
        context,
        eaten: calorieEntryEatenFacts(entry),
        per100: calorieEntryPer100Facts(entry),
        atLeast: entry.nutrientDetails?.atLeast ?? const {},
        isApproximate: isApproximate,
      );
  if (!entry.nutritionEstimated) return rows();
  // The energy is the first row.
  return [rows(isApproximate: true).first, ...rows().skip(1)];
}

/// The first brand, that the values are estimated, or what kind of
/// bundle the entry is. Product databases often list the retailer, the
/// maker, and the label in one comma-separated field.
String? _brandLine(AppLocalizations l10n, CalorieEntry entry) {
  final brand = entry.brand?.split(',').first.trim();
  if (brand != null && brand.isNotEmpty) {
    return brand;
  }
  if (entry.nutritionEstimated) {
    return l10n.diaryEntryNutritionEstimated;
  }
  if (entry.isCombined) {
    return l10n.caloriesCombinedEntryLabel;
  }
  return entry.isBundle ? l10n.eatPageMealTitle : null;
}

/// The nutrition label of a diary entry or plan, for the eaten amount.
class DiaryEntryLabelSection extends StatelessWidget {
  /// Creates the label for [entry].
  const new({required this.entry, this.eatenHeader, super.key});

  /// Key of the nutrition label.
  static const labelKey = Key('diary_entry_details_label');

  /// The entry, with the totals of the entered amount.
  final CalorieEntry entry;

  /// The header of the eaten column instead of the stored amount.
  final String? eatenHeader;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final per100 = calorieEntryPer100Facts(entry);

    return EatLabelTable(
      key: labelKey,
      rows: _rows(context, entry),
      per100Header: per100 == null
          ? null
          : l10n.caloriesEntryPer100Label(
              consumedUnitSymbol(l10n, entry.consumedUnit),
            ),
      eatenHeader: eatenHeader ?? _eatenHeader(l10n, entry),
    );
  }

  static String _eatenHeader(AppLocalizations l10n, CalorieEntry entry) {
    if (entry.isQuickEntry) {
      return l10n.diaryQuickEntryValuesHeader;
    }
    final number = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 1;
    if (entry.isCombined) {
      return l10n.caloriesCombinedFoodCount(entry.bundleComponents.length);
    }
    // A recipe without a Vorrat food is portions too.
    if (entry.isBundle || entry.bundleSourceTemplateId != null) {
      return l10n.caloriesBundlePortions(
        number.format(entry.bundleConsumedPortions ?? 0),
        entry.bundleTotalPortions ?? 0,
      );
    }
    return l10n.inventoryEatSheetAmountWithUnit(
      number.format(entry.consumedAmount),
      consumedUnitSymbol(l10n, entry.consumedUnit),
    );
  }
}
