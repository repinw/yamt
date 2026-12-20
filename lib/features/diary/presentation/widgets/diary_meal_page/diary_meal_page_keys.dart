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

  /// The plus icon before the word "Hinzufügen". Inside [addButton].
  static const addIcon = ValueKey<String>('diary-meal-page-add-icon');

  /// The kcal line above the macro tiles: number, target and "+N geplant".
  static const kcalLine = ValueKey<String>('diary-meal-page-kcal-line');

  /// The big eaten number of the kcal line.
  static const kcalNumber = ValueKey<String>('diary-meal-page-kcal-number');

  /// The muted text after the big number: "/ 730 kcal", or "kcal".
  static const kcalTarget = ValueKey<String>('diary-meal-page-kcal-target');

  /// The text "+200 geplant" at the right end of the kcal line.
  static const kcalPlanned = ValueKey<String>('diary-meal-page-kcal-planned');

  /// The track of the thin bar under the kcal line.
  static const kcalBar = ValueKey<String>('diary-meal-page-kcal-bar');

  /// The eaten part of the thin bar.
  static const kcalBarEaten = ValueKey<String>('diary-meal-page-kcal-eaten');

  /// The planned part of the thin bar.
  static const kcalBarPlanned = ValueKey<String>(
    'diary-meal-page-kcal-planned-part',
  );

  /// The part of the thin bar above the target.
  static const kcalBarOver = ValueKey<String>('diary-meal-page-kcal-over');

  /// The value on top of a macro tile.
  static ValueKey<String> macroValue(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-meal-page-macro-value-${kind.name}');

  /// The word below the value of a macro tile.
  static ValueKey<String> macroWord(DiaryBudgetMacroKind kind) =>
      ValueKey<String>('diary-meal-page-macro-word-${kind.name}');

  /// The one segmented control with both sides of the switch.
  static const switchControl = ValueKey<String>('diary-meal-page-switch');

  /// The text button "Alle essen" in the heading of the planned entries.
  static const eatAll = ValueKey<String>('diary-meal-page-eat-all');

  /// The text of a meal time without entries or plans.
  static const emptyText = ValueKey<String>('diary-meal-page-empty');
}
