import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/diary_plan_details_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/inventory/data/'
    'inventory_activity_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/food_snack_bar_test_utils.dart';
import '../../../helpers/prepared_meal_service_fakes.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'tile_edit_harness.dart' show place, saveLayout;

// Source: D1, E33 in lib/features/diary/CRITERIA.md. Since 2026-12-29 (user)
// removing a plan asks nothing. "Haferflocken" is planned for Frühstück.
// German texts.

const _row = 'Aus Plan entfernen';
const _removed = 'Haferflocken aus dem Plan entfernt';
const _planId = 'plan-hafer';

class _MockFirebaseAuth extends Mock implements FirebaseAuth;

class _MockUser extends Mock implements User;

FirebaseAuth _signedInAuth() {
  final user = _MockUser();
  when(() => user.uid).thenReturn('user-1');
  final auth = _MockFirebaseAuth();
  when(() => auth.currentUser).thenReturn(user);
  return auth;
}

class _PlanHarness extends DiaryAcceptanceHarness {
  new() : super(now: DateTime(2026, 11, 18, 9));

  /// The plans as they were before anything was tapped.
  final planned = <CalorieEntry>[];

  /// An empty Vorrat and no cooked meals, as repositories: the meal the plan
  /// was made from is gone.
  @override
  List<Override> overrides() => [
    ...super.overrides(),
    inventoryItemRepositoryProvider.overrideWithValue(
      FakeInventoryItemRepository(const []),
    ),
    preparedMealRepositoryProvider.overrideWithValue(
      FakePreparedMealRepository(),
    ),
    firebaseAuthProvider.overrideWithValue(_signedInAuth()),
    inventoryActivityEventRepositoryProvider.overrideWithValue(
      NoActivityEvents(),
    ),
  ];

  /// "Haferflocken" planned for Frühstück [daysAhead] days from today. It was
  /// planned from a meal that is not in the Vorrat any more, so eating the
  /// plan fails in the real accept service.
  void planOats({
    required int daysAhead,
    String id = _planId,
    String name = 'Haferflocken',
  }) {
    final at = DateTime(now.year, now.month, now.day + daysAhead, 8);
    final plan = CalorieEntry.create(
      id: id,
      userId: 'user-1',
      name: name,
      mealType: MealType.breakfast,
      consumedAmount: 50,
      consumedUnit: ConsumedUnit.grams,
      per100Kcal: 370,
      per100Protein: 13,
      per100Carbs: 60,
      per100Fat: 7,
      loggedAt: at,
      createdAt: at,
      updatedAt: at,
    ).copyWith(bundleSourcePreparedMealId: 'meal-gone', nutritionPending: true);
    planned.add(plan);
    plans.plans.add(plan);
  }
}

/// The food list in "Liste": its rows carry the plan keys these flows tap (a
/// new install shows "Balken", whose rows open in place).
Future<void> _showList(DiaryAcceptanceHarness account) => saveLayout(
  account,
  tiles: [place(DiaryTileIds.entries, mode: FoodListView.list.id)],
);

/// Opens the diary on tomorrow, taps the plan and its "Aus Plan entfernen".
Future<_PlanHarness> _fromDetails(WidgetTester tester) async {
  final account = _PlanHarness()..planOats(daysAhead: 1);
  await _showList(account);
  await account.pumpDiary(tester);
  await nextDay(tester);
  await _removeFromDetails(tester, _planId);
  return account;
}

/// Taps the plan [id] in the diary and "Aus Plan entfernen" on its page.
Future<void> _removeFromDetails(WidgetTester tester, String id) async {
  final row = find.byKey(DiaryMealsSectionKeys.plannedEntryTile(id));
  await tester.ensureVisible(row);
  await settle(tester);
  await tester.tap(row);
  await settle(tester);
  final remove = find.byKey(DiaryPlanDetailsPage.removeKey);
  await tester.ensureVisible(remove);
  await settle(tester);
  await tester.tap(remove);
  await settle(tester);
}

/// Eats today's plan, which fails, and taps "Aus Plan entfernen" on the error
/// snack bar.
Future<_PlanHarness> _fromErrorSnackBar(WidgetTester tester) async {
  final account = _PlanHarness()..planOats(daysAhead: 0);
  await _showList(account);
  await account.pumpDiary(tester);
  await tester.tap(find.byKey(DiaryMealsSectionKeys.planAcceptButton(_planId)));
  await settle(tester);
  await tester.tap(find.text(_row));
  await settle(tester);
  return account;
}

typedef _Way = Future<_PlanHarness> Function(WidgetTester tester);

void main() {
  final ways = <String, _Way>{
    'details page': _fromDetails,
    'error snack bar': _fromErrorSnackBar,
  };
  for (final MapEntry(key: wayName, value: open) in ways.entries) {
    testWidgets('D1 ($wayName): "Aus Plan entfernen" removes at once without a '
        'question, "Rückgängig" brings the plan back', (tester) async {
      final account = await open(tester);
      final original = account.planned.single;

      expect(questionIsOpen(), isFalse);
      expect(account.plans.plans, isEmpty);
      expect(find.byType(DiaryPlanDetailsPage), findsNothing);
      expectFoodSnackBar(tester, _removed, 'Haferflocken');

      await tester.tap(find.text('Rückgängig'));
      await settle(tester);
      expect(account.plans.plans.single.toJson(), original.toJson());
    });
  }

  testWidgets('D1: two plans removed right after each other: "Rückgängig" '
      'brings the last one back, the other plans stay', (tester) async {
    final account = _PlanHarness()
      ..planOats(daysAhead: 1)
      ..planOats(daysAhead: 1, id: 'plan-2', name: 'Skyr')
      ..planOats(daysAhead: 1, id: 'plan-3', name: 'Banane');
    await _showList(account);
    await account.pumpDiary(tester);
    await nextDay(tester);
    await _removeFromDetails(tester, _planId);
    await _removeFromDetails(tester, 'plan-2');
    expectFoodSnackBar(tester, 'Skyr aus dem Plan entfernt', 'Skyr');
    expect(account.plans.plans.map((plan) => plan.name), ['Banane']);

    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    expect(
      [for (final plan in account.plans.plans) plan.toJson()],
      [account.planned[2].toJson(), account.planned[1].toJson()],
    );
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('D1: a long name at text size $scale shows in full and leaves '
        '"Rückgängig" in reach', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const name =
          'Haferflocken Vollkorn zart mit Apfel, Zimt und gerösteten Mandeln';
      final account = _PlanHarness()..planOats(daysAhead: 1, name: name);
      await _showList(account);
      await account.pumpDiary(tester);
      await nextDay(tester);
      await _removeFromDetails(tester, _planId);

      expect(tester.takeException(), isNull);
      expectFoodSnackBar(tester, '$name aus dem Plan entfernt', name);
      final text = tester.renderObject<RenderParagraph>(
        find.text('$name aus dem Plan entfernt'),
      );
      expect(text.didExceedMaxLines, isFalse);
      final undo = find.text('Rückgängig').hitTestable();
      expect(undo, findsOneWidget);
      await tester.tap(undo);
      await settle(tester);
      expect(account.plans.plans.single.name, name);
    });
  }
}
