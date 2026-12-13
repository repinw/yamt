import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/features/diary/presentation/diary_quick_entry_page.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../calories/support/fake_calories_repositories.dart';
import '../../calories/support/fake_planned_entry_repository.dart';
import '../support/diary_quick_entry_test_support.dart';

// Source: K26 in lib/features/inventory/CRITERIA.md (#942), for
// the quick entry page of the diary. Today is Wednesday 2026-12-09, 12:30.
void main() {
  const arrow = Key('eat_page_plan_days_button');
  const planButton = Key('eat_page_plan_button');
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

  testWidgets('K26: a later day at the top: no "Planen" part, no arrow', (
    tester,
  ) async {
    await openPage(tester, loggedAt: DateTime(2026, 12, 11, 12, 30));

    expect(find.byKey(planButton), findsNothing);
    expect(find.byKey(arrow), findsNothing);
  });
}
