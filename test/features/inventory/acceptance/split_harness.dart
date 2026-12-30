import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/calories/domain/calorie_entry_delete_result.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/application/inventory_entry_delete_service.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/inventory_plan_accept_service.dart';
import 'package:yamt/features/inventory/application/inventory_quick_eat_application.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/meal_stock_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_calorie_entry_commit_store.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_rules.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'inventory_items_controller.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'prepared_meals_controller.dart';
import 'package:yamt/features/inventory/presentation/prepared_meal_detail_flow.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_actions_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/'
    'prepared_meal_weight_dialog.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_meal_stock_repository.dart';
import '../../../helpers/household_members_overrides.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../helpers/prepared_meal_service_fakes.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import 'acceptance_harness.dart' show acceptanceNow, settle;
import 'discard_free_harness.dart' show StreamingMeals;
import 'eat_dock_handles.dart';

export 'discard_free_harness.dart' show StreamingMeals;

// The kitchen of the criteria K82 to K87 ("Anders teilen"): the meal's detail
// page (the eat page with its dock, K112) over a fake data layer with real
// asynchronous
// streams. Eating a meal and deleting its entry run through the real
// application services; only the stores below them are faked.

/// The key of the button that opens the meal [id].
Key splitOpenKey(String id) => Key('split_open_$id');

/// "−" of the sheet "Anders teilen" (builder: this key).
const splitLessKey = Key('split_meal_less');

/// "+" of the sheet "Anders teilen" (builder: this key).
const splitMoreKey = Key('split_meal_more');

/// The close button of the sheet "Anders teilen" (builder: this key).
const splitCloseKey = Key('split_meal_close');

/// The error line inside the sheet "Anders teilen" (builder: this key).
const splitErrorKey = Key('split_meal_error');

/// The example meal of the criteria: "Hack-Spitzkohl-Pfanne mit Reis", cooked
/// as 4 portions, [weight] g in all (null: no weight known), 1952 kcal,
/// 64 g fat, 208 g carbs and 136 g protein, with [remaining] portions left.
PreparedMeal pfanne({
  num remaining = 4,
  int total = 4,
  int? weight = 1892,
  String id = 'pfanne',
}) => PreparedMeal(
  id: id,
  name: 'Hack-Spitzkohl-Pfanne mit Reis',
  totalPortions: total,
  remainingPortions: remaining,
  totalKcal: 1952,
  totalProtein: 136,
  totalCarbs: 208,
  totalFat: 64,
  finalNetWeight: weight,
  createdAt: acceptanceNow,
  updatedAt: acceptanceNow,
  components: const [],
);

/// The store of the commit of a meal's eating and of the return of its
/// portions, over the fake meals and the fake diary. The rules (what a meal
/// allows, what comes back) are those of the app; only the Firestore batch
/// is replaced.
class _MealCommitStore implements PreparedMealCalorieEntryCommitStore {
  new(this._meals, this._diary, this._now);

  final StreamingMeals _meals;
  final FakeCalorieLogRepository _diary;
  final DateTime Function() _now;

  PreparedMeal? _find(CalorieEntry entry) {
    final id = entry.bundleSourcePreparedMealId;
    for (final meal in _meals.meals) {
      if (meal.id == id) return meal;
    }
    return null;
  }

  @override
  Future<bool> saveEntryAndRetakePreparedMeals({required CalorieEntry entry}) =>
      commitEntryAndPreparedMeal(entry: entry);

  @override
  Future<bool> commitEntryAndPreparedMeal({required CalorieEntry entry}) async {
    final meal = _find(entry);
    final portions = entry.bundleConsumedPortions ?? 0;
    if (meal == null ||
        !meal.allowsPortions(PreparedMealAction.eat, portions)) {
      return false;
    }
    await _meals.save(
      meal.withPortionsEaten(portions, at: _now(), eatenAt: entry.loggedAt),
    );
    await _diary.saveEntry(entry);
    return true;
  }

  @override
  Future<CalorieEntryDeleteResult> deleteEntryAndRestorePreparedMeal({
    required CalorieEntry entry,
  }) async {
    final meal = _find(entry);
    final portions = entry.bundleConsumedPortions ?? 0;
    if (meal == null) {
      return const CalorieEntryDeleteResult.failure(
        CalorieEntryDeleteFailureReason.sourceMissing,
      );
    }
    if (portions <= 0 ||
        meal.remainingPortions + portions > meal.totalPortions) {
      return const CalorieEntryDeleteResult.failure(
        CalorieEntryDeleteFailureReason.restoreFailed,
      );
    }
    await _meals.save(meal.withPortionsReturned(portions, _now()));
    await _diary.deleteEntry(entry.id);
    return const CalorieEntryDeleteResult.success(restoredToInventory: true);
  }
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

/// The clock of the app, which a test can move.
class SplitClock {
  new(this.now);

  /// The day now.
  DateTime now;
}

/// What a test looks at after the app ran.
class SplitWorld {
  const new _({
    required this.container,
    required this.meals,
    required this.diary,
    required this.plans,
    required this.clock,
  });

  /// The day the app lives on now; a test moves it to the day of a plan.
  final SplitClock clock;

  /// The providers of the app.
  final ProviderContainer container;

  /// The stored meals; each write is reported on their stream.
  final StreamingMeals meals;

  /// The fake diary.
  final FakeCalorieLogRepository diary;

  /// The fake store of plans (not yet eaten).
  final FakePlannedEntryRepository plans;

  /// The meal [id] as stored.
  PreparedMeal meal([String id = 'pfanne']) =>
      meals.meals.firstWhere((meal) => meal.id == id);
}

/// Opens a page with one button per meal of [meals] (key [splitOpenKey]),
/// each of which opens the meal's detail page, in German, on the day
/// [now] (default: the day of all acceptance tests).
Future<SplitWorld> pumpSplit(
  WidgetTester tester, {
  required List<PreparedMeal> meals,
  DateTime? now,
}) async {
  final clock = SplitClock(now ?? acceptanceNow);
  final firestore = FakeFirebaseFirestore();
  final key = await tester.runAsync(PayloadCipher.newDataKey);
  final cipher = PayloadCipher(key!);
  final vorrat = FakeInventoryItemRepository(const []);
  final storedMeals = StreamingMeals(meals);
  final diary = FakeCalorieLogRepository();
  final plans = FakePlannedEntryRepository();
  final settings = FakeCalorieSettingsRepository();
  final auth = _MockFirebaseAuth();
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  when(() => auth.currentUser).thenReturn(user);
  final container = ProviderContainer(
    overrides: [
      ...householdMembersOverrides(memberCount: 2),
      householdDataScopeProvider.overrideWithValue((
        householdId: 'household-1',
        firestore: firestore,
        cipher: cipher,
      )),
      firebaseAuthProvider.overrideWithValue(auth),
      inventoryItemRepositoryProvider.overrideWithValue(vorrat),
      preparedMealRepositoryProvider.overrideWithValue(storedMeals),
      mealStockRepositoryProvider.overrideWithValue(
        FakeMealStockRepository(items: vorrat, meals: storedMeals),
      ),
      preparedMealCalorieEntryCommitStoreProvider.overrideWithValue(
        _MealCommitStore(storedMeals, diary, () => clock.now),
      ),
      calorieLogRepositoryProvider.overrideWithValue(diary),
      plannedEntryRepositoryProvider.overrideWithValue(plans),
      calorieSettingsRepositoryProvider.overrideWithValue(settings),
      inventoryActivityEventRepositoryProvider.overrideWithValue(
        NoActivityEvents(),
      ),
      appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
      appUpdateStatusProvider.overrideWith(
        (ref) => Stream.value(const AppUpToDate()),
      ),
      clockProvider.overrideWithValue(() => clock.now),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(diary.dispose);
  addTearDown(settings.dispose);
  container
    ..listen(inventoryItemsProvider, (_, _) {})
    ..listen(preparedMealsProvider, (_, _) {})
    // The writers keep their undo state, as the app keeps them warm.
    ..listen(inventoryItemsControllerProvider, (_, _) {})
    ..listen(preparedMealsControllerProvider, (_, _) {});
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (context, ref, _) => Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final meal in meals)
                    FilledButton(
                      key: splitOpenKey(meal.id),
                      onPressed: () => PreparedMealDetailFlow.open(
                        context: context,
                        ref: ref,
                        meal: ref
                            .read(preparedMealsProvider)
                            .requireValue
                            .firstWhere((stored) => stored.id == meal.id),
                      ),
                      child: Text('open ${meal.id}'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await settle(tester);
  // The fake stores answer in real time.
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await settle(tester);
  addTearDown(() async {
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  return SplitWorld._(
    container: container,
    meals: storedMeals,
    diary: diary,
    plans: plans,
    clock: clock,
  );
}

/// Lets a tap, a page and the writes behind them finish, but not the snack
/// bar that follows.
Future<void> splitBrief(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Taps [target] (scrolled into view) and lets the app answer.
Future<void> splitTap(WidgetTester tester, Finder target) async {
  expect(target, findsOneWidget, reason: 'the control to tap is on screen');
  await tester.ensureVisible(target);
  await tester.tap(target);
  await splitBrief(tester);
}

/// The card "Mahlzeit" of the meal's page.
Finder get mahlzeitCard => find.byType(EatMealActionsCard);

/// The row "Anders teilen" in the open portion list (K112).
Finder get splitRow => find.descendant(
  of: find.byKey(eatDockPortionListKey),
  matching: find.text('Anders teilen'),
);

/// Whether the portion list of the page has the row "Anders teilen": opens
/// the list, looks, closes it again.
Future<bool> hasSplitRow(WidgetTester tester) async {
  await openPortionList(tester);
  final shown = splitRow.evaluate().isNotEmpty;
  await tester.tap(find.byKey(eatDockPortionFieldKey));
  await dockSettle(tester);
  expect(find.byKey(eatDockPortionListKey), findsNothing);
  return shown;
}

/// Expects that the portion list has ([shown]) or has not the row "Anders
/// teilen".
Future<void> expectSplitRow(
  WidgetTester tester, {
  required bool shown,
  required String reason,
}) async {
  expect(await hasSplitRow(tester), shown, reason: reason);
}

/// The sheet "Anders teilen".
Finder get splitSheet => find.byType(BottomSheet);

/// Opens the page of the meal [id] and expects its card "Mahlzeit".
Future<void> openMealPage(WidgetTester tester, [String id = 'pfanne']) async {
  await splitTap(tester, find.byKey(splitOpenKey(id)));
  expect(mahlzeitCard, findsOneWidget, reason: 'the meal page is open');
}

/// Opens the portion list and taps its row "Anders teilen", which must be
/// there.
Future<void> openSplitSheet(WidgetTester tester) async {
  await openPortionList(tester);
  expect(splitRow, findsOneWidget, reason: 'the row "Anders teilen"');
  await splitTap(tester, splitRow);
  expect(splitSheet, findsOneWidget, reason: 'the sheet opens');
}

/// The text of [scope], every text in tree order, a no-break space read as
/// a space and every run of spaces as one.
String textOf(Finder scope) {
  final parts = <String>[];
  for (final element
      in find
          .descendant(of: scope, matching: find.byType(RichText))
          .evaluate()) {
    parts.add((element.widget as RichText).text.toPlainText());
  }
  return parts
      .join(' ')
      .replaceAll('\u00A0', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// The text of the open sheet.
String get sheetText => textOf(splitSheet);

/// The whole number between "−" and "+" now.
int shownNumber() {
  final numbers = find.descendant(
    of: splitSheet,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Text && RegExp(r'^\d+$').hasMatch(widget.data ?? ''),
      description: 'the number of the sheet',
    ),
  );
  expect(numbers, findsOneWidget, reason: 'one number in the sheet');
  return int.parse((numbers.evaluate().single.widget as Text).data!);
}

/// Taps "−" or "+" until the sheet shows [wanted].
Future<void> chooseNumber(WidgetTester tester, int wanted) async {
  for (var i = 0; i < 20 && shownNumber() != wanted; i++) {
    await splitTap(
      tester,
      find.descendant(
        of: splitSheet,
        matching: find.byKey(
          shownNumber() < wanted ? splitMoreKey : splitLessKey,
        ),
      ),
    );
  }
  expect(shownNumber(), wanted, reason: 'the sheet shows $wanted');
}

/// The button "In N Portionen teilen" (or "In 1 Portion teilen").
Finder splitButton(int portions) => find.descendant(
  of: splitSheet,
  matching: find.text(
    portions == 1 ? 'In 1 Portion teilen' : 'In $portions Portionen teilen',
  ),
);

/// Taps the button "In N Portionen teilen" and lets the app answer.
Future<void> tapSplitButton(WidgetTester tester, int portions) =>
    splitTap(tester, splitButton(portions));

/// Eats the number [amount] (default: 1 portion) on the open meal page, "Ins
/// Tagebuch", today. Leaves the page.
Future<void> eatOnPage(WidgetTester tester, {String? amount}) async {
  if (amount != null) await dockEnterNumber(tester, amount);
  await tapDockMain(tester);
  await splitBrief(tester);
}

/// Another member of the household eats [portions] of the meal [id]: the
/// write reaches this phone on the stream of the meals.
Future<void> annaEats(
  WidgetTester tester,
  SplitWorld world,
  num portions, {
  String id = 'pfanne',
}) async {
  final meal = world.meal(id);
  await tester.runAsync(
    () => world.meals.save(
      meal.withPortionsEaten(
        portions,
        at: acceptanceNow,
        eatenAt: acceptanceNow,
      ),
    ),
  );
  await splitBrief(tester);
}

/// The day after the day of all acceptance tests.
final tomorrow = DateTime(2026, 11, 26, 12);

/// I plan [portions] of the meal [id] for tomorrow, as the eat page plans
/// them, and return the plan.
Future<CalorieEntry> planForTomorrow(
  WidgetTester tester,
  SplitWorld world, {
  num portions = 1,
  String id = 'pfanne',
}) async {
  final made = await tester.runAsync(
    () => world.container
        .read(inventoryQuickEatApplicationProvider)
        .planPreparedMealOnDays(
          meal: world.meal(id),
          consumedPortions: portions,
          mealType: MealType.lunch,
          days: [tomorrow],
        ),
  );
  await splitBrief(tester);
  expect(made, isNotNull, reason: 'the plan is saved');
  return made!.single;
}

/// The owner of [plan] accepts it into the diary, for lunch; returns the
/// entry.
Future<CalorieEntry> acceptPlan(
  WidgetTester tester,
  SplitWorld world,
  CalorieEntry plan,
) async {
  // A plan is accepted on its day.
  world.clock.now = plan.loggedAt;
  final accepted = await tester.runAsync(
    () => world.container
        .read(inventoryPlanAcceptServiceProvider)
        .accept(
          plan,
          items: const [],
          meals: world.meals.meals,
          mealType: MealType.lunch,
        ),
  );
  await splitBrief(tester);
  return accepted!.entry;
}

/// I delete the diary [entry] of a meal; its portions come back.
Future<void> deleteEntry(
  WidgetTester tester,
  SplitWorld world,
  CalorieEntry entry,
) async {
  final result = await tester.runAsync(
    () => world.container
        .read(inventoryEntryDeleteServiceProvider)
        .delete(entry, restoreToInventory: true),
  );
  await splitBrief(tester);
  expect(result!.isSuccess, isTrue, reason: 'the entry is deleted');
}

/// With the page of the meal open: "Gewicht ändern", the food weighs
/// [grams] g now.
Future<void> weighAgain(WidgetTester tester, int grams) async {
  await splitTap(tester, find.byKey(EatMealActionsCard.weightKey));
  await tester.enterText(
    find.byKey(PreparedMealWeightDialog.fieldKey),
    '$grams',
  );
  await tester.pump();
  await splitTap(tester, find.byKey(PreparedMealWeightDialog.saveKey));
}

/// With the page of the meal open: opens "Anders teilen", chooses [portions]
/// and taps "In N Portionen teilen".
Future<void> splitInto(WidgetTester tester, int portions) async {
  await openSplitSheet(tester);
  await chooseNumber(tester, portions);
  await tapSplitButton(tester, portions);
}

/// The number in the dock of the eat page.
String amountFieldText(WidgetTester tester) => numberText(tester);
