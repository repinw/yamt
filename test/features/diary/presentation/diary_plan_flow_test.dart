import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/diary/presentation/diary_plan_accept_flow.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_plan_accept_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/domain/inventory_exceptions.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../calories/support/fake_planned_entry_repository.dart';

/// Eats a plan, or throws [error] when it is set.
class _FakeAcceptService implements InventoryPlanAcceptService {
  new([this.error, this.missedStock = false]);

  final InventoryException? error;

  /// Whether the Vorrat no longer held the food.
  final bool missedStock;

  @override
  Future<InventoryPlanAcceptResult> accept(
    CalorieEntry plan, {
    required List<InventoryItem> items,
    required List<PreparedMeal> meals,
    MealType? mealType,
  }) async {
    if (error case final error?) {
      throw error;
    }
    return (
      entry: plan.copyWith(id: 'entry', mealType: mealType),
      missedStock: missedStock,
    );
  }

  @override
  Future<void> undo(CalorieEntry entry, CalorieEntry plan) async {}
}

const _acceptKey = ValueKey<String>('accept');

final CalorieEntry _recipePlan = buildQuickCalorieEntry(
  id: 'plan',
  userId: 'user-1',
  name: 'Bauerntopf',
  mealType: MealType.dinner,
  loggedAt: DateTime(2026, 10, 6, 19),
  now: DateTime(2026, 10, 5, 12),
  kcal: 700,
).copyWith(bundleSourceTemplateId: 'stew');

/// A recipe plan linked to the meal "meal" of the Vorrat (RP5).
final CalorieEntry _linkedPlan = _recipePlan.copyWith(
  bundleSourcePreparedMealId: 'meal',
);

/// Accepts [plan] through the diary flow, with an accept service that throws
/// [error] when it is set.
Future<void> _accept(
  WidgetTester tester, {
  CalorieEntry? plan,
  InventoryException? error,
  bool missedStock = false,
}) async {
  final accepted = plan ?? _recipePlan;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        plannedEntryRepositoryProvider.overrideWithValue(
          FakePlannedEntryRepository(plans: [accepted]),
        ),
        inventoryPlanAcceptServiceProvider.overrideWithValue(
          _FakeAcceptService(error, missedStock),
        ),
        inventoryQuickEatInventoryProvider.overrideWith(
          (ref) async =>
              const InventoryQuickEatInventoryData(items: [], meals: []),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: _acceptKey,
              onPressed: () => acceptDiaryPlanFlow(context, plan: accepted),
              child: const Text('Annehmen'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(_acceptKey));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('RP6: an accepted recipe plan that is not linked says the stock '
      'stays', (tester) async {
    await _accept(tester);

    expect(find.text('Eingetragen – Vorrat nicht abgezogen'), findsOneWidget);
  });

  testWidgets('RP5: an accepted linked recipe plan names what was '
      'logged', (tester) async {
    await _accept(tester, plan: _linkedPlan);

    expect(find.text('${_linkedPlan.name} eingetragen'), findsOneWidget);
    expect(find.text('Eingetragen – Vorrat nicht abgezogen'), findsNothing);
  });

  testWidgets('SB4: an accepted recipe plan names its portions as the diary '
      'row does', (tester) async {
    await _accept(
      tester,
      plan:
          CalorieEntry.create(
            id: 'plan',
            userId: 'user-1',
            name: 'Bauerntopf',
            mealType: MealType.dinner,
            consumedAmount: 100,
            consumedUnit: ConsumedUnit.grams,
            per100Kcal: 700,
            per100Protein: 40,
            per100Carbs: 50,
            per100Fat: 30,
            loggedAt: DateTime(2026, 10, 6, 19),
          ).copyWith(
            bundleSourceTemplateId: 'stew',
            bundleSourcePreparedMealId: 'meal',
            bundleConsumedPortions: 1,
            bundleTotalPortions: 4,
          ),
    );

    expect(find.text('Bauerntopf eingetragen'), findsOneWidget);
    expect(find.text('1 von 4 Portionen · gerade eben'), findsOneWidget);
  });

  testWidgets('SB4: a plan whose food is no longer in the Vorrat says so, with '
      'its amount', (tester) async {
    await _accept(
      tester,
      missedStock: true,
      plan: CalorieEntry.create(
        id: 'plan',
        userId: 'user-1',
        name: 'Skyr',
        mealType: MealType.dinner,
        consumedAmount: 200,
        consumedUnit: ConsumedUnit.grams,
        per100Kcal: 60,
        per100Protein: 10,
        per100Carbs: 4,
        per100Fat: 0,
        loggedAt: DateTime(2026, 10, 6, 19),
      ),
    );

    expect(find.text('Eingetragen – nicht mehr im Vorrat'), findsOneWidget);
    expect(find.text('200 g · gerade eben'), findsOneWidget);
  });

  testWidgets('a recipe plan without values says the recipe has none', (
    tester,
  ) async {
    await _accept(tester, error: const PlanNutritionPendingException('open'));

    expect(find.text('Das Rezept hat noch keine Nährwerte.'), findsOneWidget);
    expect(find.text('Aus Plan entfernen'), findsNothing);
  });

  testWidgets('a linked plan of a meal that is gone offers to remove it', (
    tester,
  ) async {
    await _accept(
      tester,
      plan: _linkedPlan,
      error: const PlanSourceGoneException('gone'),
    );

    expect(find.text('Das Gericht ist nicht mehr im Vorrat'), findsOneWidget);
    expect(find.text('Aus Plan entfernen'), findsOneWidget);
  });
}
