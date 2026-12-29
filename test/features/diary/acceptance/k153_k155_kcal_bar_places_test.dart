// K153 and K154 of lib/features/diary/CRITERIA.md (#1021): the kcal bar on
// planned rows and in "Aus Vorrat essen".
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/widgets/app_kcal_picture.dart';
import 'package:yamt/features/diary/presentation/diary_inventory_food_picker.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/kcal_bar_handles.dart';
import '../../../support/prepared_meal_test_data.dart';

InventoryItem _food(String name, double? kcal, InventoryAmountUnit unit) =>
    InventoryItem.create(
      id: name,
      name: name,
      entryDate: DateTime.utc(2026, 12),
      storeName: 'Markt',
      quantity: 1,
      initialAmount: 1000,
      currentAmount: 1000,
      amountUnit: unit,
      nutrition: GlobalFoodNutrition(
        qualityStatus: GlobalFoodNutritionQualityStatus.verified,
        per100Kcal: kcal,
      ),
    );

PreparedMeal _meal(String name, double kcal, int portions) =>
    preparedMealTestData(id: name, name: name).copyWith(
      totalKcal: kcal,
      totalPortions: portions,
      remainingPortions: portions,
    );

void main() {
  setUpAll(loadRealFonts);

  testWidgets('K154: "Aus Vorrat essen" shows the comparison bar of foods, '
      'portions, and pieces, all equally wide', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: DiaryInventoryFoodPicker(
              items: [
                _food('reis', 350, InventoryAmountUnit.gram),
                _food('milch', 47, InventoryAmountUnit.milliliter),
                _food('drink', null, InventoryAmountUnit.gram),
              ],
              meals: [
                _meal('chili', 1552, 4),
                _meal('frikadellen', 1552, 12).copyWith(servedInPieces: true),
              ],
              openMeals: [_meal('topf', 900, 3).copyWith(inPot: true)],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    List<String> item(String id) =>
        kcalBarLines(tester, find.byKey(DiaryInventoryFoodPicker.itemKey(id)));
    List<String> meal(String id) =>
        kcalBarLines(tester, find.byKey(DiaryInventoryFoodPicker.mealKey(id)));
    expect(item('reis'), ['350 kcal', 'je 100 g']);
    expect(item('milch'), ['47 kcal', 'je 100 ml']);
    expect(item('drink'), isEmpty);
    expect(meal('chili'), ['388 kcal', 'pro Portion']);
    expect(meal('frikadellen'), ['129 kcal', 'pro Stück']);
    expect(meal('topf'), isEmpty, reason: 'its portion is not set yet');
    final pieces = find.byType(AppKcalPicture);
    expect(pieces, findsNWidgets(6));
    expect({
      for (final piece in pieces.evaluate()) piece.size!.width,
    }, hasLength(1));
  });
}
