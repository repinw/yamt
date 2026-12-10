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
import '../support/diary_quick_entry_test_support.dart';

// Source: K25, K26 and K22 in lib/features/inventory/CRITERIA.md (#942), for
// the quick entry page of the diary. Today is Wednesday 2026-12-09, 12:30.
void main() {
  const arrow = Key('eat_page_plan_days_button');
  const planButton = Key('eat_page_plan_button');
  const confirm = Key('eat_plan_days_confirm');
  late FakeCalorieLogRepository calorieLog;
  late FakePlannedEntryRepository plans;

  setUp(() {
    calorieLog = FakeCalorieLogRepository();
    plans = FakePlannedEntryRepository();
  });
  tearDown(() => calorieLog.dispose());

  Future<void> openPage(WidgetTester tester, {DateTime? loggedAt}) async {
    final now = DateTime(2026, 12, 9, 12, 30);
    await tester.pumpWidget(
      ProviderScope(
        overrides: quickEntryOverrides(
          calorieLog,
          plans: plans,
          clock: () => now,
        ),
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open'),
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => DiaryQuickEntryPage(
                      initialLoggedAt: loggedAt ?? now,
                      initialMealType: MealType.lunch,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
  }

  Future<void> typeKcal(WidgetTester tester, String kcal) async {
    await tester.enterText(
      find.byKey(DiaryQuickEntryLabel.valueKey(DiaryQuickEntryValue.kcal)),
      kcal,
    );
    await tester.pump();
  }

  testWidgets('K25: the quick entry page has "Planen" and the arrow', (
    tester,
  ) async {
    await openPage(tester);

    expect(find.byKey(planButton), findsOneWidget);
    expect(find.byKey(arrow), findsOneWidget);
  });

  testWidgets('K26: a later day at the top: no "Planen" part, no arrow', (
    tester,
  ) async {
    await openPage(tester, loggedAt: DateTime(2026, 12, 11, 12, 30));

    expect(find.byKey(planButton), findsNothing);
    expect(find.byKey(arrow), findsNothing);
  });

  testWidgets('K22: every picked day gets one plan with kcal and meal', (
    tester,
  ) async {
    await openPage(tester);
    await typeKcal(tester, '650');
    await tester.tap(find.byKey(arrow));
    await tester.pumpAndSettle();
    for (final day in [10, 12, 14]) {
      final cell = find.byKey(Key('eat_plan_days_2026-12-$day'));
      expect(cell, findsOneWidget);
      await tester.ensureVisible(cell);
      await tester.tap(cell);
      await tester.pump();
    }
    await tester.tap(find.byKey(confirm));
    await tester.pumpAndSettle();

    expect(plans.plans, hasLength(3));
    expect({for (final plan in plans.plans) plan.loggedAt.day}, {10, 12, 14});
    for (final plan in plans.plans) {
      expect(plan.mealType, MealType.lunch);
      expect(plan.totalKcal, 650);
    }
    expect(calorieLog.entries, isEmpty);
  });
}
