import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_when_menu.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../diary/support/diary_quick_entry_test_support.dart';
import 'acceptance_harness.dart';
import 'k57_k58_support.dart';
import 'plan_days_support.dart';

// Source: K58 in lib/features/inventory/CRITERIA.md (#1062), decided by the
// user: the top row also keeps its height when "Planen" goes away because a
// later day is picked (the confirm button plans then). Text size 2.0 on
// 360 dp, where "Planen" wraps under the pill.

/// Picks the 14th of the month, a later day than the "today" of the pages.
Future<void> _pickLaterDay(WidgetTester tester) async {
  await tester.tap(whenPill);
  await settle(tester);
  await tester.tap(find.byKey(EatWhenMenu.pickDayKey));
  await settle(tester);
  await tester.tap(find.text('14'));
  await tester.tap(find.text('OK'));
  await settle(tester);
}

/// "Planen" wraps under the pill before the pick, is gone after it, and the
/// content under the top row stays where it was.
Future<void> _expectContentStays(WidgetTester tester) async {
  expect(planPart, findsOneWidget, reason: 'Plan shows on today');
  expect(
    tester.getTopLeft(planPart).dy,
    greaterThanOrEqualTo(tester.getBottomLeft(whenPill).dy - 0.5),
    reason: 'precondition: Plan wrapped under the pill',
  );
  final content = find.byType(SingleChildScrollView).first;
  final before = tester.getTopLeft(content).dy;

  await _pickLaterDay(tester);

  expect(planPart, findsNothing, reason: 'on a later day Plan is gone');
  expect(
    tester.getTopLeft(content).dy,
    closeTo(before, 0.5),
    reason: 'the content under the top row keeps its y position',
  );
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('K58: Vorrat eat page: picking a later day does not move the '
      'content below the top row', (tester) async {
    await openVorratEatPage(tester, 2);

    await _expectContentStays(tester);
  });

  testWidgets('K58: cooked meal eat page: picking a later day does not move '
      'the content below the top row', (tester) async {
    useScreen(tester, 2);
    final meal = preparedMealTestData(
      name: 'Linsencurry',
      totalPortions: 4,
      remainingPortions: 4,
    );
    await pumpVorrat(
      tester,
      items: [haferflocken()],
      openItemId: 'hafer-1',
      now: k57Now,
      preparedMeals: [meal],
      openMealId: meal.id,
    );
    await openMealEatPage(tester);

    await _expectContentStays(tester);
  });

  testWidgets('K58: quick entry page: picking a later day does not move the '
      'content below the top row', (tester) async {
    useScreen(tester, 2);
    final diary = FakeCalorieLogRepository();
    final plans = FakePlannedEntryRepository();
    addTearDown(diary.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: quickEntryOverrides(
          diary,
          plans: plans,
          clock: () => k57Now,
        ),
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => DiaryQuickEntryPage(
                    initialLoggedAt: k57Now,
                    initialMealType: MealType.dinner,
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);

    await _expectContentStays(tester);
  });
}
