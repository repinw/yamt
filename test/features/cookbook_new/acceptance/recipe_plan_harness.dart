// Shared setup of the acceptance tests of recipe plans: cookbook_new P1 to P4
// and diary RP1 to RP12. It is the ONLY file that names what the builder must
// provide beyond the public app; the test files use what it offers.
//
// The world: the real app (CookbookAcceptance) over fake Firestore for the
// household (cook runs, meals, last cookings, recipes) and, for the private
// data of the user, the real PlannedEntryRepository and calorie log over a
// second fake Firestore (userDataCipherProvider + firebaseFirestoreProvider
// overridden). The diary page gets the settings fakes of the diary harness.
// Cooking is written through the real repositories (cooked meals, last
// cooking service), as "Fertig" does; the linking of plans must follow from
// that data (also for a cooking of the partner), not from a screen.
//
// Since 2026-12-24 (P1) "Planen" opens the eat page's sheet `EatPlanDaysSheet`
// ("Für welche Tage?", 14 days) and not an own sheet. Keys used:
//   EatPlanDaysSheet.confirmKey   the confirm button ("Tage wählen",
//                                 "2 Tage planen")
//   EatPlanDaysSheet.dayKey(day)  one of the 14 day cells
//   recipe-plan                   the "Planen" button of the recipe page
//   plan-take-sheet               the sheet "Wie viel hast du genommen?" (RP12)
//   plan-take-row-<mealId>        one meal in that sheet
//   plan-take-amount-<mealId>     the TextField with its amount (digits only)
//   plan-take-values              the kcal and macro line of what is chosen
//
// Invented reading seam: a plan counts as LINKED to a meal when its
// `CalorieEntry.bundleSourcePreparedMealId` names that meal (the field that
// the plans of a meal already use, inventory K35); `nutritionEstimated` is the
// "≈". If the builder stores the link elsewhere, only [PlanWorld.plans] and
// [linkOf] change.
import 'package:cryptography/cryptography.dart' show SecretKey;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/constants/app_routes.dart';
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/provider/firebase_firestore_provider.dart';
import 'package:yamt/features/auth/data/user_data_key_session.dart';
import 'package:yamt/features/calories/data/calorie_log_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meal_group/diary_meal_bar_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/household/application/household_key_session.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_plan_days_sheet.dart';
import 'package:yamt/features/inventory/presentation/widgets/recipe_reminder_plan_listener.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../diary/acceptance/acceptance_harness.dart' as diary;
import 'acceptance_harness.dart';
import 'list_harness.dart';

export 'recipe_plan_cooking.dart';

/// Today of the plan criteria: Wednesday 2026-12-23.
final DateTime wednesday = DateTime(2026, 12, 23, 12);

/// Noon of the day [day] of December 2026.
DateTime dec(int day) => DateTime(2026, 12, day, 12);

/// The keys of the plan sheet and the take sheet (see the header).
abstract final class PlanKeys {
  /// The sheet "Für welche Tage?" of the eat page.
  static Finder get sheet => find.byType(EatPlanDaysSheet);
  static const Key submit = EatPlanDaysSheet.confirmKey;
  static const planButton = ValueKey<String>('recipe-plan');

  /// The cell of the day [december] of 2026 (1 to 31).
  static Key day(int december) =>
      EatPlanDaysSheet.dayKey(DateTime(2026, 12, december));

  /// The cell of the day [day] of the sheet.
  static Key sheetDay(DateTime day) => EatPlanDaysSheet.dayKey(day);

  /// The cell of the day [january] of 2027.
  static Key januaryDay(int january) =>
      EatPlanDaysSheet.dayKey(DateTime(2027, 1, january));
  static const takeSheet = ValueKey<String>('plan-take-sheet');
  static const takeValues = ValueKey<String>('plan-take-values');
  static Key takeRow(String mealId) =>
      ValueKey<String>('plan-take-row-$mealId');
  static Key takeAmount(String mealId) =>
      ValueKey<String>('plan-take-amount-$mealId');
}

/// A plan as the data layer holds it.
typedef PlanRow = ({
  String id,
  DateTime day,
  MealType? meal,
  double kcal,
  double fat,
  double carbs,
  double protein,
  bool estimated,
  String? linkedMealId,
});

/// The text widget that contains [text], whatever spaces it uses (the macro
/// line keeps its number and unit together with a no-break space).
Finder textWithKcal(String text) => find.byWidgetPredicate((widget) {
  final plain = switch (widget) {
    RichText() => widget.text.toPlainText(),
    _ => null,
  };
  return plain?.replaceAll('\u00a0', ' ').contains(text) ?? false;
});

/// The meal a plan is linked to, or null.
String? linkOf(CalorieEntry plan) =>
    plan.bundleSourcePreparedMealId ?? plan.recipeCooking?.mealIds.first;

/// One pot of a cooking: [count] portions (or pieces) with [kcal] and the
/// given macros in total, of which [left] are still in the Vorrat.
class Pot {
  const new(
    this.id,
    this.count,
    this.kcal, {
    this.inPieces = false,
    this.left,
    this.fat = 0,
    this.carbs = 0,
    this.protein = 0,
  });

  final String id;
  final int count;
  final double kcal;
  final bool inPieces;
  final int? left;
  final double fat;
  final double carbs;
  final double protein;
}

/// The one pot of the standard "Shakshuka" cooking: 4 portions of 351 kcal,
/// F 22, K 17, E 22 each.
const shakshukaPot = Pot('p1', 4, 1404, fat: 88, carbs: 68, protein: 88);

/// The recipe "Shakshuka" with the estimate 324 kcal, F 21, K 16, E 19.
PreparedMeal shakshuka({String id = 'shakshuka'}) =>
    listRecipe(id, 'Shakshuka', kcal: 324);

class PlanWorld {
  new _(this.app, this.userStore, this.userCipher);

  /// Opens the household of "Shakshuka" (and `more` recipes), today being
  /// [wednesday].
  static Future<PlanWorld> open(
    WidgetTester tester, {
    List<PreparedMeal>? recipes,
    List<InventoryItem> stock = const [],
    List<RecipeLastCook> lastCooks = const [],
  }) async {
    final app = await CookbookAcceptance.open(
      recipes: recipes ?? [shakshuka()],
      stock: stock,
    );
    // One database for the household and the user's data, as in the app: a
    // meal and the diary entry that eats it are written in one batch.
    final world = PlanWorld._(
      app,
      app.kitchen.firestore,
      PayloadCipher(await PayloadCipher.newDataKey()),
    );
    if (lastCooks.isNotEmpty) await app.seedLastCooks(tester, lastCooks);
    return world;
  }

  final CookbookAcceptance app;
  final FakeFirebaseFirestore userStore;
  final PayloadCipher userCipher;

  /// The clock of the app; change it between two [start]s.
  DateTime now = wednesday;

  /// How many cookings the world saw (the minute of the next one).
  int cookings = 0;

  List<Override> _overrides() {
    final diaryFakes = diary.DiaryAcceptanceHarness(now: now);
    return [
      for (final override in diaryFakes.overrides())
        if (!_mine.contains(override.origin)) override,
      clockProvider.overrideWithValue(() => now),
      firebaseFirestoreProvider.overrideWithValue(userStore),
      householdCipherProvider.overrideWithValue((
        householdId: 'h1',
        // Only the cipher is used; the key stays with the kitchen's cipher.
        key: SecretKey(List<int>.filled(32, 0)),
        cipher: app.kitchen.cipher,
      )),
      userDataCipherProvider.overrideWithValue((
        uid: 'user-1',
        cipher: userCipher,
      )),
    ];
  }

  // Providers whose fakes of the diary harness must not be used: the plans and
  // the log run on the real data layer here.
  static final Set<Object> _mine = {
    plannedEntryRepositoryProvider,
    calorieLogRepositoryProvider,
    userDataKeySessionProvider,
    firebaseFirestoreProvider,
    clockProvider,
  };

  /// Starts the app on the Kochbuch tab, or at [location]. [extra] come last
  /// and so win over the overrides of the world.
  Future<void> start(
    WidgetTester tester, {
    String location = AppRoutes.homeInventoryTemplates,
    List<Override> extra = const [],
  }) async {
    app.extraOverrides = [..._overrides(), ...extra];
    // The app wraps itself in the listener that keeps the plans linked.
    app.appBuilder = (context, child) =>
        RecipeReminderPlanListener(child: child!);
    await app.start(tester, location: location);
  }

  /// Starts the diary on the day [today] of December.
  Future<void> openDiaryOn(WidgetTester tester, int today) async {
    now = dec(today);
    await start(tester, location: AppRoutes.homeDiary);
    // The weekly check-in sheet comes first; put it off as a user would.
    final later = find.text('Später');
    if (later.evaluate().isNotEmpty) {
      await tester.tap(later.last);
      await app.settle(tester);
    }
  }

  /// Opens the recipe page and plans [days] (December) through the sheet, then
  /// gives the new plans the meal [meal], as dragging them in the diary does;
  /// with null they keep no meal. Returns their ids.
  Future<List<String>> planOnPage(
    WidgetTester tester,
    List<int> days, {
    String recipeId = 'shakshuka',
    MealType? meal = MealType.dinner,
  }) async {
    final before = {for (final plan in await plans()) plan.id};
    // Back to the Kochbuch, so that a second plan opens a fresh page.
    app.router.go(AppRoutes.homeInventoryTemplates);
    await app.settle(tester);
    await app.openRecipe(tester, recipeId);
    await openSheet(tester);
    for (final day in days) {
      await tester.tap(find.byKey(PlanKeys.day(day)));
      await app.settle(tester);
    }
    await tester.tap(find.byKey(PlanKeys.submit));
    await app.settle(tester);
    final ids = [
      for (final plan in await plans())
        if (!before.contains(plan.id)) plan.id,
    ];
    if (meal == null) return ids;
    final repository = app.container.read(plannedEntryRepositoryProvider);
    await real(() async {
      for (final plan in await repository.loadPlannedEntries(dec(1), dec(31))) {
        if (!ids.contains(plan.id)) continue;
        await repository.savePlannedEntry(plan.copyWith(mealType: meal));
      }
    });
    await app.settle(tester);
    return ids;
  }

  /// Taps "Planen" on the open recipe page.
  Future<void> openSheet(WidgetTester tester) async {
    expect(find.byKey(PlanKeys.planButton), findsOneWidget, reason: 'Planen');
    await tester.tap(find.byKey(PlanKeys.planButton));
    await app.settle(tester);
  }

  /// Every plan of my account from 23 to 31 December, in time order.
  Future<List<PlanRow>> plans() async {
    final repository = app.container.read(plannedEntryRepositoryProvider);
    final entries = await real(
      () => repository.loadPlannedEntries(dec(1), dec(31)),
    );
    return [
      for (final e in entries)
        (
          id: e.id,
          day: e.loggedAt,
          meal: e.mealOrNone,
          kcal: e.totalKcal,
          fat: e.totalFat,
          carbs: e.totalCarbs,
          protein: e.totalProtein,
          estimated: e.nutritionEstimated,
          linkedMealId: linkOf(e),
        ),
    ];
  }

  /// The plan [id].
  Future<PlanRow> plan(String id) async =>
      (await plans()).singleWhere((plan) => plan.id == id);

  /// What I have eaten on the day [december].
  Future<List<CalorieEntry>> eaten(int december) => real(
    () => app.container
        .read(calorieLogRepositoryProvider)
        .readEntriesForDay(dec(december)),
  );

  Future<T> real<T>(Future<T> Function() read) async {
    final tester = TestWidgetsFlutterBinding.instance;
    final result = await tester.runAsync(read);
    return result as T;
  }

  /// Ticks off the plan [id] with its check button (the diary shows its day).
  Future<void> tickOff(WidgetTester tester, String id) async {
    final button = find.byKey(DiaryMealsSectionKeys.planAcceptButton(id));
    await _reveal(tester, id, button);
    expect(button, findsOneWidget, reason: 'check button of plan $id');
    await tester.tap(button);
    await app.settle(tester);
  }

  /// Taps "alle wie geplant gegessen" of the meal time of the plan [id].
  Future<void> tickOffAll(WidgetTester tester, String id) async {
    final meal = (await plan(id)).meal!;
    final button = find.byKey(DiaryMealsSectionKeys.planAcceptAllButton(meal));
    await _reveal(tester, id, button);
    expect(button, findsOneWidget, reason: 'the button for all plans');
    await tester.tap(button);
    await app.settle(tester);
  }

  /// Every text inside the planned row of [id].
  Future<List<String>> rowTexts(WidgetTester tester, String id) async {
    final row = find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id));
    await _reveal(tester, id, row);
    expect(row, findsOneWidget, reason: 'the planned row $id');
    return [
      for (final e
          in find
              .descendant(of: row, matching: find.byType(RichText))
              .evaluate())
        (e.widget as RichText).text.toPlainText(),
    ];
  }

  /// Opens the meal time of the plan [id] in the diary (a tap on its image
  /// row, diary M14) when its rows are not shown, and scrolls to [target].
  Future<void> _reveal(WidgetTester tester, String id, Finder target) async {
    if (target.evaluate().isEmpty) {
      final meal = (await plan(id)).meal!;
      final row = find.byKey(DiaryMealBarKeys.imageRow(meal));
      await tester.ensureVisible(row);
      await app.settle(tester);
      await tester.tap(row);
      await app.settle(tester);
    }
    await tester.ensureVisible(target);
    await app.settle(tester);
  }
}
