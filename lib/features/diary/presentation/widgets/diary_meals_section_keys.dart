import 'package:flutter/widgets.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/diary_quick_eat_flow.dart';

/// Stable keys for diary meal section tests.
abstract final class DiaryMealsSectionKeys {
  /// Group key for a logged meal type.
  static Key mealGroup(MealType mealType) {
    return ValueKey<String>('diary-meal-group-${mealType.jsonValue}');
  }

  /// Row key for a logged entry.
  static Key entryTile(String entryId) {
    return ValueKey<String>('diary-meal-entry-$entryId');
  }

  /// Row key for a plan.
  static Key plannedEntryTile(String planId) {
    return ValueKey<String>('diary-meal-plan-$planId');
  }

  /// Key of the box that the dashed frame of a plan is painted along.
  static Key planFrame(String planId) {
    return ValueKey<String>('diary-meal-plan-frame-$planId');
  }

  /// Key of the food image box of a row of the entry or plan [entryId].
  static Key rowImage(String entryId) {
    return ValueKey<String>('diary-row-image-$entryId');
  }

  /// Key of the button that eats every plan of [mealType].
  static Key planAcceptAllButton(MealType mealType) {
    return ValueKey<String>('diary-meal-plan-accept-all-${mealType.name}');
  }

  /// Key of the icon that copies the meal [mealType] as plans.
  static Key mealCopyButton(MealType mealType) {
    return ValueKey<String>('diary-meal-copy-${mealType.name}');
  }

  /// Key of the "fehlt" tag on a plan the Vorrat cannot cover.
  static const planShortTag = Key('diary-meal-plan-short');

  /// Key of the check button that eats a plan.
  static Key planAcceptButton(String planId) {
    return ValueKey<String>('diary-meal-plan-accept-$planId');
  }

  /// Button key for a quick-eat source.
  static Key quickEatSource(DiaryQuickEatSource source) {
    return ValueKey<String>('diary-quick-eat-source-${source.name}');
  }

  /// The thin line between the E and the K column of a macro line.
  static const macroSeparatorFirst = ValueKey<String>(
    'diary-entry-macro-separator-1',
  );

  /// The thin line between the K and the F column of a macro line.
  static const macroSeparatorSecond = ValueKey<String>(
    'diary-entry-macro-separator-2',
  );

  /// The badge on the food image of a row that stands for several entries.
  static const entryCountBadge = ValueKey<String>('diary-entry-count-badge');

  /// Hint shown on a day without logged food.
  static const emptyState = ValueKey<String>('diary-meals-empty-state');

  /// Retry button key.
  static const retryButton = ValueKey<String>('diary-meals-retry-button');

  /// A meal's counted kcal against its part of the day's target.
  static ValueKey<String> mealKcalOfTarget(MealType mealType) =>
      ValueKey<String>('diary-meal-kcal-of-target-${mealType.name}');
}
