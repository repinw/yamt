import 'package:flutter/foundation.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;

/// Keys of the page of one meal time.
abstract final class DiaryMealPageKeys {
  /// The page.
  static const page = ValueKey<String>('diary-meal-page');

  /// The title with the meal's name.
  static const title = ValueKey<String>('diary-meal-page-title');

  /// The tile of one macro.
  static ValueKey<String> macroTile(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-meal-page-macro-${kind.name}');

  /// The heading over the eaten entries.
  static const eatenHeading = ValueKey<String>('diary-meal-page-eaten');

  /// The heading over the planned entries.
  static const plannedHeading = ValueKey<String>('diary-meal-page-planned');

  /// The side of the switch that counts the eaten entries only.
  static const switchEaten = ValueKey<String>('diary-meal-page-switch-eaten');

  /// The side of the switch that also counts the planned entries.
  static const switchWithPlanned = ValueKey<String>(
    'diary-meal-page-switch-planned',
  );

  /// The mark of the picked side of the switch.
  static const switchSelected = ValueKey<String>(
    'diary-meal-page-switch-selected',
  );

  /// The loading state, while the day's entries load.
  static const loading = ValueKey<String>('diary-meal-page-loading');

  /// The fixed button that adds food to the meal.
  static const addButton = ValueKey<String>('diary-meal-page-add');
}
