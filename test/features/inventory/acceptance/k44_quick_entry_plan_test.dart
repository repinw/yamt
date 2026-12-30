import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/diary/presentation/controllers/'
    'diary_quick_entry_controller.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_quick_entry_label.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../../diary/support/diary_quick_entry_test_support.dart';
import 'acceptance_harness.dart';
import 'plan_days_support.dart';

// Source: K38 (row quick entry) and K44 in lib/features/inventory/CRITERIA.md
// (#942). Today is 2026-12-12, the top reads "Heute · Abendessen".
void main() {
  late FakeCalorieLogRepository diary;
  late FakePlannedEntryRepository plans;

  setUp(() {
    diary = FakeCalorieLogRepository();
    plans = FakePlannedEntryRepository();
  });
  tearDown(() => diary.dispose());

  Future<void> openPage(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: quickEntryOverrides(
          diary,
          plans: plans,
          clock: () => planToday12,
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
                    initialLoggedAt: planToday12,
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
  }

  VoidCallback? onPressed(WidgetTester tester, Finder finder) =>
      tester.widget<ButtonStyleButton>(finder).onPressed;

  testWidgets('K44: only "Planen", no arrow beside it', (tester) async {
    await openPage(tester);

    expect(planPart, findsOneWidget);
    expect(
      find.descendant(of: planPart, matching: find.text('Planen')),
      findsOneWidget,
    );
    expect(planArrow, findsNothing);
  });

  testWidgets('K44: empty calories: neither button can be tapped', (
    tester,
  ) async {
    await openPage(tester);

    expect(
      onPressed(tester, find.byKey(DiaryQuickEntryPage.confirmKey)),
      isNull,
      reason: '"Ins Tagebuch"',
    );
    expect(onPressed(tester, planPart), isNull, reason: '"Planen"');
  });

  testWidgets('K44: 350 kcal: both buttons can be tapped', (tester) async {
    await openPage(tester);

    await tester.enterText(
      find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
      '350',
    );
    await settle(tester);

    expect(
      onPressed(tester, find.byKey(DiaryQuickEntryPage.confirmKey)),
      isNotNull,
    );
    expect(onPressed(tester, planPart), isNotNull);
  });

  testWidgets('K44: 350 kcal and "Planen" saves a plan at once', (
    tester,
  ) async {
    await openPage(tester);
    await tester.enterText(
      find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
      '350',
    );
    await settle(tester);

    await tester.tap(planPart);
    await settle(tester);

    expect(planSheetTitle, findsNothing);
    expect(plans.plans, hasLength(1));
    final plan = plans.plans.single;
    expect(plan.totalKcal.round(), 350);
    expect(plan.isWithoutMeal, isTrue, reason: 'diary GP3');
    expect(
      [plan.loggedAt.year, plan.loggedAt.month, plan.loggedAt.day],
      [2026, 12, 12],
    );
  });
}
