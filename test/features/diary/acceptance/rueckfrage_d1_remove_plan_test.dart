import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/calories/domain/calorie_entry.dart';
import 'package:yamt/features/diary/presentation/diary_plan_details_page.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_meals_section_keys.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_plan_accept_service.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_quick_eat_data_providers.dart';
import 'package:yamt/features/inventory/domain/inventory_exceptions.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/rueckfrage_choice_question_utils.dart';
import 'acceptance_harness.dart';

// Source: D1, RA1-RA3, E33 in lib/features/diary/CRITERIA.md (Rückfrage vor
// Datenverlust). "Haferflocken" is planned for Frühstück. German texts.

const _title = 'Haferflocken aus dem Plan entfernen?';
const _row = 'Aus Plan entfernen';
const _sentence = 'Wir löschen den geplanten Eintrag.';
const _planId = 'plan-hafer';

/// An accept service whose meal is gone, so eating the plan fails.
class _MealGoneService implements InventoryPlanAcceptService {
  const new();

  @override
  Future<InventoryPlanAcceptResult> accept(
    CalorieEntry plan, {
    required List<InventoryItem> items,
    required List<PreparedMeal> meals,
  }) async => throw const PlanSourceGoneException('The meal is gone.');

  @override
  Future<void> undo(CalorieEntry entry, CalorieEntry plan) async {}
}

class _PlanHarness extends DiaryAcceptanceHarness {
  new() : super(now: DateTime(2026, 11, 18, 9));

  @override
  List<Override> overrides() => [
    ...super.overrides(),
    inventoryPlanAcceptServiceProvider.overrideWithValue(
      const _MealGoneService(),
    ),
    inventoryQuickEatInventoryProvider.overrideWith(
      (ref) async => const InventoryQuickEatInventoryData(items: [], meals: []),
    ),
  ];

  /// "Haferflocken" planned for Frühstück [daysAhead] days from today.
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
      ),
    );
  }
}

/// Opens the diary on tomorrow, taps the plan and its "Aus Plan entfernen".
Future<_PlanHarness> _fromDetails(WidgetTester tester) async {
  final account = _PlanHarness()..planOats(daysAhead: 1);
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

        expectQuestion(tester, title: _title, row: _row, sentence: _sentence);
        expect(account.plans.plans, hasLength(1), reason: 'not deleted yet');
        expect(find.text('Plan gelöscht'), findsNothing);
      });

      testWidgets('D1: the row removes the plan, "Rückgängig" brings it back', (
        tester,
      ) async {
        final account = await open(tester);

        await tapQuestionRow(tester);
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
