import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart'
    show DiaryBudgetMacroKind;
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_page/diary_meal_page_keys.dart';

import '../acceptance/acceptance_contract.dart';

/// The acceptance tests find the widgets by the keys of their contract; the
/// app must use the very same values.
void main() {
  test('the meal bar keys have the values of the contract', () {
    for (final meal in MealType.values) {
      final name = meal.name;
      expect(DiaryMealBarKeys.block(meal), MealBarKeys.block(name));
      expect(DiaryMealBarKeys.heading(meal), MealBarKeys.heading(name));
      expect(
        DiaryMealBarKeys.headingArrow(meal),
        MealBarKeys.headingArrow(name),
      );
      expect(DiaryMealBarKeys.macroLine(meal), MealBarKeys.macroLine(name));
      expect(DiaryMealBarKeys.bar(meal), MealBarKeys.bar(name));
      expect(DiaryMealBarKeys.barEaten(meal), MealBarKeys.barEaten(name));
      expect(DiaryMealBarKeys.barPlanned(meal), MealBarKeys.barPlanned(name));
      expect(DiaryMealBarKeys.barOver(meal), MealBarKeys.barOver(name));
      expect(DiaryMealBarKeys.barNumber(meal), MealBarKeys.barNumber(name));
      expect(
        DiaryMealBarKeys.barPlannedLabel(meal),
        MealBarKeys.barPlannedLabel(name),
      );
      expect(DiaryMealBarKeys.imageRow(meal), MealBarKeys.imageRow(name));
      expect(DiaryMealBarKeys.imageMore(meal), MealBarKeys.imageMore(name));
      expect(DiaryMealBarKeys.rowArrow(meal), MealBarKeys.rowArrow(name));
      expect(DiaryMealBarKeys.paleImages(meal), MealBarKeys.paleImages(name));
      expect(DiaryMealBarKeys.headingName(meal), MealBarKeys.headingName(name));
    }
    expect(DiaryMealBarKeys.image('e1'), MealBarKeys.image('e1'));
    expect(DiaryMealBarKeys.imageFrame('e1'), MealBarKeys.imageFrame('e1'));
    expect(DiaryMealBarKeys.imagePicture('e1'), MealBarKeys.imagePicture('e1'));
    expect(DiaryMealBarKeys.imageLetter('e1'), MealBarKeys.imageLetter('e1'));
  });

  test('the meal page keys have the values of the contract', () {
    expect(DiaryMealPageKeys.page, MealPageKeys.page);
    expect(DiaryMealPageKeys.title, MealPageKeys.title);
    for (final kind in DiaryBudgetMacroKind.values) {
      expect(DiaryMealPageKeys.macroTile(kind), MealPageKeys.macroTile(kind));
    }
    expect(DiaryMealPageKeys.eatenHeading, MealPageKeys.eatenHeading);
    expect(DiaryMealPageKeys.plannedHeading, MealPageKeys.plannedHeading);
    expect(DiaryMealPageKeys.switchEaten, MealPageKeys.switchEaten);
    expect(DiaryMealPageKeys.switchWithPlanned, MealPageKeys.switchWithPlanned);
    expect(DiaryMealPageKeys.switchSelected, MealPageKeys.switchSelected);
    expect(DiaryMealPageKeys.addButton, MealPageKeys.addButton);
    expect(DiaryMealPageKeys.loading, MealPageKeys.loading);
    expect(DiaryMealPageKeys.addIcon, MealPageKeys.addIcon);
    expect(DiaryMealPageKeys.kcalLine, MealPageKeys.kcalLine);
    expect(DiaryMealPageKeys.kcalNumber, MealPageKeys.kcalNumber);
    expect(DiaryMealPageKeys.kcalTarget, MealPageKeys.kcalTarget);
    expect(DiaryMealPageKeys.kcalPlanned, MealPageKeys.kcalPlanned);
    expect(DiaryMealPageKeys.kcalBar, MealPageKeys.kcalBar);
    expect(DiaryMealPageKeys.kcalBarEaten, MealPageKeys.kcalBarEaten);
    expect(DiaryMealPageKeys.kcalBarPlanned, MealPageKeys.kcalBarPlanned);
    expect(DiaryMealPageKeys.kcalBarOver, MealPageKeys.kcalBarOver);
    expect(DiaryMealPageKeys.switchControl, MealPageKeys.switchControl);
    expect(DiaryMealPageKeys.eatAll, MealPageKeys.eatAll);
    expect(DiaryMealPageKeys.emptyText, MealPageKeys.emptyText);
    for (final kind in DiaryBudgetMacroKind.values) {
      expect(DiaryMealPageKeys.macroValue(kind), MealPageKeys.macroValue(kind));
      expect(DiaryMealPageKeys.macroWord(kind), MealPageKeys.macroWord(kind));
    }
  });

  test('the view sheet keys have the values of the contract', () {
    for (final view in FoodListView.values) {
      expect(
        DiaryTileEditKeys.viewPreview(view.id),
        FoodListViewKeys.preview(view.id),
      );
    }
    expect(DiaryTileEditKeys.viewShownTile, FoodListViewKeys.shownTile);
    expect(
      DiaryTileEditKeys.viewShownBackground,
      FoodListViewKeys.shownBackground,
    );
  });
}
