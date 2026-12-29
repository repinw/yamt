// What the tests of the diary pages of the new eat page (AM1 to AM5) share.
// The keys and finders of the dock are those of
// `test/features/inventory/acceptance/eat_dock_handles.dart`.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/inventory/data/inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/prepared_meal_service_fakes.dart'
    show NoActivityEvents;
import '../../inventory/acceptance/eat_memory.dart';
import '../../inventory/acceptance/k58_k59_support.dart';
import 'acceptance_contract.dart' show FoodListView;
import 'acceptance_harness.dart' as d;
import 'tile_edit_harness.dart' show place, saveLayout;

export '../../inventory/acceptance/eat_dock_handles.dart';
export '../../inventory/acceptance/eat_dock_harness.dart'
    show ateBefore, chili, eier, milch, skyr;
export '../../inventory/acceptance/eat_memory.dart' show EatMemory, EatenBefore;
export '../../inventory/acceptance/k58_k59_support.dart'
    show closeButton, k57Now, openDetailsPage, useScreen, whenPill, whenText;

/// The id of the entry that the details page opens.
const entryId = 'entry-1';

/// Haferflocken, 372 kcal per 100 g, by Kölln, eaten at breakfast on [at]
/// (default: today of the tests).
CalorieEntry haferflocken({
  double amount = 60,
  DateTime? at,
  ConsumedUnit unit = ConsumedUnit.grams,
  String name = 'Haferflocken',
  double? portionAmount,
  String? portionLabel,
}) {
  final when = at ?? DateTime(2026, 12, 12, 8);
  final entry = CalorieEntry.create(
    id: entryId,
    userId: 'user-1',
    name: name,
    brand: 'Kölln',
    mealType: MealType.breakfast,
    consumedAmount: amount,
    consumedUnit: unit,
    per100Kcal: 372,
    per100Protein: 13.5,
    per100Carbs: 58,
    per100Fat: 7,
    loggedAt: when,
    createdAt: when,
    updatedAt: when,
  );
  return portionAmount == null
      ? entry
      : entry.copyWith(
          portionAmount: portionAmount,
          portionLabel: portionLabel,
        );
}

/// The same entry as a plan for tomorrow.
CalorieEntry plannedHaferflocken({double amount = 60}) =>
    haferflocken(amount: amount, at: DateTime(2026, 12, 13, 8));

/// Schnelleintrag "Kuchen", 300 kcal.
CalorieEntry kuchen() => buildQuickCalorieEntry(
  id: entryId,
  userId: 'user-1',
  name: 'Kuchen',
  mealType: MealType.breakfast,
  loggedAt: DateTime(2026, 12, 12, 8),
  now: DateTime(2026, 12, 12, 8),
  kcal: 300,
);

/// A diary entry of [name] eaten at lunch on the day of the tests: [amount]
/// in [unit], from the Vorrat item [itemId] when given.
CalorieEntry plainEntry(
  String name, {
  required double amount,
  String? brand,
  String? itemId,
  ConsumedUnit unit = ConsumedUnit.grams,
  double per100Kcal = 100,
}) {
  final at = DateTime(2026, 12, 12, 12);
  return CalorieEntry.create(
    id: entryId,
    userId: 'user-1',
    name: name,
    brand: brand,
    mealType: MealType.lunch,
    consumedAmount: amount,
    consumedUnit: unit,
    per100Kcal: per100Kcal,
    per100Protein: 5,
    per100Carbs: 10,
    per100Fat: 1,
    loggedAt: at,
    createdAt: at,
    updatedAt: at,
    sourceInventoryItemId: itemId,
  );
}

/// Opens the details page of [entry] at text size 1. [memory] is what the
/// pages remember of foods (default: nothing), [vorrat] the Vorrat and
/// [meals] its cooked meals.
Future<void> openEntry(
  WidgetTester tester,
  CalorieEntry entry, {
  EatMemory? memory,
  List<InventoryItem> vorrat = const [],
  List<PreparedMeal> meals = const [],
  List<Override> more = const [],
  ThemeData? theme,
}) => openDetailsPage(
  tester,
  1,
  theme: theme ?? AppTheme.light(),
  entryOverride: entry,
  moreOverrides: [
    ...(memory ?? EatMemory()).provide,
    inventoryItemRepositoryProvider.overrideWithValue(
      FakeInventoryItemRepository(vorrat),
    ),
    preparedMealRepositoryProvider.overrideWithValue(
      FakePreparedMealRepository(meals: meals),
    ),
    ...more,
  ],
);

/// The same food as a plan for today at noon (it can be eaten).
CalorieEntry plannedTodayHaferflocken({double amount = 60}) =>
    haferflocken(amount: amount, at: DateTime(2026, 12, 12, 12));

/// An account of the plan page: the pages remember [memory], the Vorrat
/// holds [vorrat] and the cooked meals [meals].
class _PlanAccount extends d.DiaryAcceptanceHarness {
  new({
    required this.memory,
    required this.vorrat,
    required this.meals,
    required this.signedIn,
    this.more = const [],
  }) : super(now: DateTime(2026, 12, 12, 9));

  final EatMemory memory;
  final List<InventoryItem> vorrat;
  final List<PreparedMeal> meals;
  final FirebaseAuth signedIn;
  final List<Override> more;

  @override
  List<Override> overrides() => [
    ...super.overrides(),
    ...memory.provide,
    inventoryItemRepositoryProvider.overrideWithValue(
      FakeInventoryItemRepository(vorrat),
    ),
    preparedMealRepositoryProvider.overrideWithValue(
      FakePreparedMealRepository(meals: meals),
    ),
    firebaseAuthProvider.overrideWithValue(signedIn),
    inventoryActivityEventRepositoryProvider.overrideWithValue(
      NoActivityEvents(),
    ),
    ...more,
  ];
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// Opens the plan page of [plan] from the diary, the way a tap on the plan
/// does: the diary on the plan's day, the plan in the list, a tap on it.
/// Plans never live in the log, so this is the only way to a plan page.
Future<d.DiaryAcceptanceHarness> openPlan(
  WidgetTester tester,
  CalorieEntry plan, {
  EatMemory? memory,
  List<InventoryItem> vorrat = const [],
  List<PreparedMeal> meals = const [],
  List<Override> more = const [],
  Locale locale = const Locale('de'),
  ThemeData? theme,
}) async {
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  final auth = _MockFirebaseAuth();
  when(() => auth.currentUser).thenReturn(user);
  final account = _PlanAccount(
    memory: memory ?? EatMemory(),
    vorrat: vorrat,
    meals: meals,
    signedIn: auth,
    more: more,
  );
  account.plans.plans.add(plan);
  await saveLayout(
    account,
    tiles: [place(DiaryTileIds.entries, mode: FoodListView.list.id)],
  );
  await account.pumpDiary(
    tester,
    locale: locale,
    theme: theme ?? AppTheme.light(),
  );
  final today = DateUtils.dateOnly(account.now);
  final days = DateUtils.dateOnly(plan.loggedAt).difference(today).inDays;
  if (days > 0) {
    await d.nextDay(tester, times: days);
  }
  await tester.tap(find.byKey(DiaryMealsSectionKeys.plannedEntryTile(plan.id)));
  await d.settle(tester);
  return account;
}
