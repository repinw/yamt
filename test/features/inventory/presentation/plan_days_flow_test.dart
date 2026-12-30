import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/inventory_item_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/inventory_pack_eat_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_page_plan_button.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/food_snack_bar_test_utils.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../acceptance/acceptance_harness.dart';
import '../acceptance/eat_dock_handles.dart';
import '../acceptance/plan_days_support.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// Plans never write through the commit store, so it must stay unused.
class _UnusedCommitStore implements InventoryCalorieEntryCommitStore {
  @override
  Object? noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const Key _confirmKey = eatDockMainButtonKey;
const _openFlowKey = Key('plan_days_flow_open');

/// Opens a page with one button that runs [open], with only the data layer
/// faked, in German, on [planToday]. Returns the fake store of plans.
Future<FakePlannedEntryRepository> _pumpFlow(
  WidgetTester tester, {
  required List<InventoryItem> items,
  required void Function(BuildContext context) open,
}) async {
  final vorrat = FakeInventoryItemRepository(items);
  final plans = FakePlannedEntryRepository();
  final diary = FakeCalorieLogRepository();
  addTearDown(diary.dispose);
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final container = ProviderContainer(
    overrides: [
      ...householdMembersOverrides(memberCount: 1),
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      inventoryCalorieEntryCommitStoreProvider.overrideWithValue(
        _UnusedCommitStore(),
      ),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      plannedEntryRepositoryProvider.overrideWithValue(plans),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      clockProvider.overrideWithValue(() => planToday),
    ],
  );
  addTearDown(container.dispose);
  container.listen(inventoryItemsControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              key: _openFlowKey,
              onPressed: () => open(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await settle(tester);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
  });
  return plans;
}

/// Taps the arrow, picks [days] and plans them.
Future<void> _planDays(WidgetTester tester, List<(int, int, int)> days) async {
  await tester.tap(find.byKey(EatPagePlanButton.planDaysKey));
  await settle(tester);
  await pickDays(tester, days);
  await tester.tap(find.byKey(EatPlanDaysSheet.confirmKey));
  await settle(tester);
}

void main() {
  const threeDays = [(2026, 12, 10), (2026, 12, 12), (2026, 12, 14)];

  testWidgets('the diary eat flow of a Vorrat item plans every picked day', (
    tester,
  ) async {
    final item = haferflocken();
    final plans = await _pumpFlow(
      tester,
      items: [item],
      open: (context) => InventoryItemEatFlow.eat(
        context: context,
        item: item,
        initialLoggedAt: planToday,
        initialMealType: MealType.lunch,
      ),
    );

    await tester.tap(find.byKey(_openFlowKey));
    await settle(tester);
    await _planDays(tester, threeDays);

    expect([for (final plan in plans.plans) plan.loggedAt.day], [10, 12, 14]);
    expect(plans.plans.map((plan) => plan.sourceInventoryItemId), [
      'hafer-1',
      'hafer-1',
      'hafer-1',
    ]);
  });

  testWidgets('a pack page that opens for an eat plans the days picked on it', (
    tester,
  ) async {
    final pack = haferflocken();
    // Pieces without a serving size cannot be told in grams.
    final pieces = InventoryItem.create(
      id: 'pieces-1',
      name: 'Haferflocken',
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 3,
    );
    final plans = await _pumpFlow(
      tester,
      items: [pack],
      open: (context) => InventoryPackEatFlow.eat(
        context,
        from: pieces,
        pack: pack,
        request: InventoryItemEatRequest(
          inventoryAmount: 2,
          loggedAt: planToday,
          mealType: MealType.lunch,
        ),
      ),
    );

    await tester.tap(find.byKey(_openFlowKey));
    await settle(tester);
    // The amount does not convert, so the pack's own eat page opens.
    expect(find.byKey(_confirmKey), findsOneWidget);
    await _planDays(tester, threeDays);

    expect([for (final plan in plans.plans) plan.loggedAt.day], [10, 12, 14]);
  });

  group('days carried to a pack page', () {
    final pack = haferflocken();
    // Pieces without a serving size cannot be told in grams.
    final pieces = InventoryItem.create(
      id: 'pieces-1',
      name: 'Haferflocken',
      entryDate: DateTime.utc(2026, 11),
      storeName: 'Aldi',
      quantity: 3,
    );
    // What the diary search hands over after the arrow: two days picked.
    final carried = InventoryItemEatRequest(
      inventoryAmount: 2,
      loggedAt: DateTime(2026, 12, 14, 12),
      mealType: MealType.lunch,
      isPlan: true,
      planDays: [DateTime(2026, 12, 14), DateTime(2026, 12, 15)],
    );

    Future<FakePlannedEntryRepository> openCarried(WidgetTester tester) async {
      final plans = await _pumpFlow(
        tester,
        items: [pack],
        open: (context) => InventoryPackEatFlow.eat(
          context,
          from: pieces,
          pack: pack,
          request: carried,
        ),
      );
      await tester.tap(find.byKey(_openFlowKey));
      await settle(tester);
      expect(find.byKey(_confirmKey), findsOneWidget);
      return plans;
    }

    testWidgets('keeping the day plans both carried days', (tester) async {
      final plans = await openCarried(tester);

      await tester.tap(find.byKey(_confirmKey));
      await settle(tester);

      expect([for (final plan in plans.plans) plan.loggedAt.day], [14, 15]);
    });

    testWidgets('a day changed at the top plans that day, not the carried', (
      tester,
    ) async {
      final plans = await openCarried(tester);

      await tester.tap(find.byKey(EatWhenMenu.buttonKey));
      await settle(tester);
      await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
      await settle(tester);
      await tester.tap(find.text('20').last);
      await settle(tester);
      await tester.tap(find.text('OK').last);
      await settle(tester);
      await tester.tap(find.byKey(_confirmKey));
      await settle(tester);

      expect([for (final plan in plans.plans) plan.loggedAt.day], [20]);
    });
  });

  group('the message after planning from the sheet', () {
    Future<void> planItem(
      WidgetTester tester,
      List<(int, int, int)> days,
    ) async {
      final item = haferflocken();
      await pumpVorrat(
        tester,
        items: [item],
        openItemId: item.id,
        now: planToday,
      );
      await openEatPage(tester, grams: 60);
      await _planDays(tester, days);
    }

    Future<void> planMeal(
      WidgetTester tester,
      List<(int, int, int)> days,
    ) async {
      final meal = preparedMealTestData(
        name: 'Linsencurry',
        totalPortions: 4,
        remainingPortions: 4,
      );
      await pumpVorrat(
        tester,
        items: [haferflocken()],
        openItemId: 'hafer-1',
        now: planToday,
        preparedMeals: [meal],
        openMealId: meal.id,
      );
      await openMealEatPage(tester);
      await _planDays(tester, days);
    }

    testWidgets('item page, one day: names the food and the day', (
      tester,
    ) async {
      await planItem(tester, [(2026, 12, 10)]);

      expectFoodSnackBar(
        tester,
        'Haferflocken für morgen geplant',
        'Haferflocken',
      );
    });

    testWidgets('item page, two days: "Haferflocken für 2 Tage geplant"', (
      tester,
    ) async {
      await planItem(tester, [(2026, 12, 10), (2026, 12, 12)]);

      expectFoodSnackBar(
        tester,
        'Haferflocken für 2 Tage geplant',
        'Haferflocken',
      );
    });

    testWidgets('meal page, one day: names the food and the day', (
      tester,
    ) async {
      await planMeal(tester, [(2026, 12, 10)]);

      expectFoodSnackBar(
        tester,
        'Linsencurry für morgen geplant',
        'Linsencurry',
      );
    });

    testWidgets('meal page, two days: "Linsencurry für 2 Tage geplant"', (
      tester,
    ) async {
      await planMeal(tester, [(2026, 12, 10), (2026, 12, 12)]);

      expectFoodSnackBar(
        tester,
        'Linsencurry für 2 Tage geplant',
        'Linsencurry',
      );
    });
  });
}
