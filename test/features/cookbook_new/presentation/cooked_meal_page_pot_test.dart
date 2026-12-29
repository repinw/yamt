import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/cookbook_new/presentation/cooked_meal_page.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_pot_section.dart';
import 'package:yamt/features/cookbook_new/presentation/widgets/'
    'cooked_meal_save_bar.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_cooking_service.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_inventory_math.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kitchen_utensils/application/'
    'kitchen_utensil_list_provider.dart';
import 'package:yamt/features/kitchen_utensils/domain/kitchen_utensil.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_vorrat_lists.dart';
import '../../../helpers/prepared_meal_edit_harness.dart';

// K159 (#1062), the sentence after the weighed table: a combined meal with a
// food in ml, at "Gekocht" a pot is picked and no weight typed. When the ml
// food leaves the meal on another device, the meal weighs the sum of its
// ingredients and counts as never weighed: no pot weight is stored.

/// What the page asked the cooking service to store.
typedef _Stored = ({int? potTareWeight, int? finalNetWeight});

class _Cooking implements PreparedMealCookingService {
  _Stored? stored;

  @override
  Future<PreparedMeal> finishCooking({
    required String mealId,
    required int totalPortions,
    required bool servedInPieces,
    required int? potTareWeight,
    required int? finalNetWeight,
    String? name,
  }) async {
    stored = (potTareWeight: potTareWeight, finalNetWeight: finalNetWeight);
    return mealWith(milk: false).copyWith(inPot: false);
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// "Reis" 80 g and "Butter" 60 g combined, with 200 ml "Milch" when [milk].
PreparedMeal mealWith({required bool milk}) {
  final rice = gramItem('reis', 'Reis', grams: 1000);
  final butter = gramItem('butter', 'Butter', grams: 1000);
  final milkItem = gramItem('milch', 'Milch', grams: 1000);
  return mealOf([
    componentOf(rice, 80),
    componentOf(butter, 60),
    if (milk)
      buildPreparedMealComponent(
        item: milkItem,
        usedAmount: 200,
        usedUnit: InventoryAmountUnit.milliliter,
        nutrition: nutrition,
      ),
  ]).copyWith(inPot: true);
}

final _pot = KitchenUtensil(
  id: 'u-1',
  name: 'Topf',
  weightGrams: 500,
  createdAt: DateTime.utc(2026, 12),
  updatedAt: DateTime.utc(2026, 12),
);

Future<(StreamController<List<PreparedMeal>>, _Cooking)> _open(
  WidgetTester tester,
) async {
  final meals = StreamController<List<PreparedMeal>>();
  addTearDown(meals.close);
  final cooking = _Cooking();
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold()),
      GoRoute(
        path: '/cooked',
        builder: (_, _) => const CookedMealPage(mealId: 'pan'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preparedMealsProvider.overrideWith(
          () => FakePreparedMeals(meals.stream),
        ),
        preparedMealCookingServiceProvider.overrideWithValue(cooking),
        kitchenUtensilListProvider.overrideWith((ref) => Stream.value([_pot])),
      ],
      child: MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  unawaited(router.push<void>('/cooked'));
  meals.add([mealWith(milk: true).copyWith(id: 'pan')]);
  await tester.pumpAndSettle();
  return (meals, cooking);
}

Future<void> _pickPot(WidgetTester tester) async {
  final utensil = find.byKey(CookedMealPotSection.utensilKey);
  await tester.ensureVisible(utensil);
  await tester.pumpAndSettle();
  await tester.tap(utensil);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(CookedMealPotSection.utensilOptionKey('u-1')));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  final save = find.byKey(CookedMealSaveBar.saveKey);
  await tester.ensureVisible(save);
  await tester.tap(save);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('K159: a pot picked, no weight typed, the ml food leaves the '
      'meal: no pot weight is stored, the weight is the sum', (tester) async {
    final (meals, cooking) = await _open(tester);
    await _pickPot(tester);

    meals.add([mealWith(milk: false).copyWith(id: 'pan')]);
    await tester.pumpAndSettle();
    await _save(tester);

    expect(cooking.stored?.finalNetWeight, 140, reason: 'the sum');
    expect(cooking.stored?.potTareWeight, isNull, reason: 'never weighed');
  });

  testWidgets('K159: a pot really weighed still stores its tare', (
    tester,
  ) async {
    final (_, cooking) = await _open(tester);
    await _pickPot(tester);
    await tester.enterText(find.byKey(CookedMealPotSection.grossKey), '740');
    await tester.pumpAndSettle();

    await _save(tester);

    expect(cooking.stored?.finalNetWeight, 240, reason: '740 g minus 500 g');
    expect(cooking.stored?.potTareWeight, 500);
  });
}
