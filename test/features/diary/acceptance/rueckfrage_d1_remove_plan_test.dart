import 'package:firebase_auth/firebase_auth.dart';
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
import 'package:yamt/features/inventory/data/'
    'inventory_discard_event_repository.dart';
import 'package:yamt/features/inventory/data/inventory_item_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';

import '../../../helpers/fake_inventory_item_repository.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/prepared_meal_service_fakes.dart';
import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart';
import 'tile_edit_harness.dart' show place, saveLayout;

// Source: D1, RA1-RA3, E33 in lib/features/diary/CRITERIA.md (Rückfrage vor
// Datenverlust). "Haferflocken" is planned for Frühstück. German texts.

const _title = 'Haferflocken aus dem Plan entfernen?';
const _row = 'Aus Plan entfernen';
const _sentence = 'Wir löschen den geplanten Eintrag.';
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
    inventoryDiscardEventRepositoryProvider.overrideWithValue(
      NoDiscardEvents(),
    ),
    inventoryActivityEventRepositoryProvider.overrideWithValue(
      NoActivityEvents(),
    ),
  ];

  /// "Haferflocken" planned for Frühstück [daysAhead] days from today. It was
  /// planned from a meal that is not in the Vorrat any more, so eating the
  /// plan fails in the real accept service.
  void planOats({required int daysAhead}) {
    final at = DateTime(now.year, now.month, now.day + daysAhead, 8);
    plans.plans.add(
      CalorieEntry.create(
        id: _planId,
        userId: 'user-1',
        name: 'Haferflocken',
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
      ).copyWith(
        bundleSourcePreparedMealId: 'meal-gone',
        nutritionPending: true,
      ),
    );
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
  await tester.tap(find.byKey(DiaryMealsSectionKeys.plannedEntryTile(_planId)));
  await settle(tester);
  final remove = find.byKey(DiaryPlanDetailsPage.removeKey);
  await tester.ensureVisible(remove);
  await settle(tester);
  await tester.tap(remove);
  await settle(tester);
  return account;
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
    group('D1 ($wayName)', () {
      testWidgets('D1: "Aus Plan entfernen" asks, the plan stays', (
        tester,
      ) async {
        final account = await open(tester);

        expectQuestion(
          tester,
          title: _title,
          deed: _row,
          sentence: _sentence,
          safe: safeKeep,
        );
        expect(account.plans.plans, hasLength(1), reason: 'not deleted yet');
        expect(find.text('Plan gelöscht'), findsNothing);
      });

      testWidgets('D1: the row removes the plan, "Rückgängig" brings it back', (
        tester,
      ) async {
        final account = await open(tester);

        await tapDeed(tester);
        await settle(tester);

        expect(account.plans.plans, isEmpty);
        expect(find.text('Plan gelöscht'), findsOneWidget);
        expect(find.text('Rückgängig'), findsOneWidget);

        await tester.tap(find.text('Rückgängig'));
        await settle(tester);
        expect(account.plans.plans.single.id, _planId);
      });

      for (final leave in QuestionWayOut.values) {
        testWidgets('D1: ${leave.name} keeps the plan', (tester) async {
          final account = await open(tester);
          expect(questionIsOpen(), isTrue);

          await leaveQuestionBy(tester, leave);
          await settle(tester);

          expect(questionIsOpen(), isFalse);
          expect(account.plans.plans, hasLength(1));
          expect(find.text('Plan gelöscht'), findsNothing);
          if (wayName == 'details page') {
            expect(
              find.byType(DiaryPlanDetailsPage),
              findsOneWidget,
              reason: 'the details page stays open as it was',
            );
          }
        });
      }
    });
  }
}
