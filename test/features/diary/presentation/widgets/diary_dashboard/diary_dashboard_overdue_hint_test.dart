// The overdue plans tile replaces the hint line of the food list, also when
// it lies on a stack (#1061).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/data/planned_entry_repository.dart';
import 'package:yamt/features/calories/domain/calorie_goal_history_entry.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/quick_calorie_entry.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_layout.dart';
import 'package:yamt/features/diary/domain/diary_dashboard_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/diary_dashboard_tile.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_dashboard/tiles/diary_card_tiles.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_overdue_plans_hint.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../../../helpers/memory_app_preferences.dart';
import '../../../../calories/support/fake_calories_repositories.dart';
import '../../../../calories/support/fake_planned_entry_repository.dart';
import 'diary_dashboard_harness.dart';

class _MockUser extends Mock implements User;

final _now = DateTime(2026, 10, 31, 12);
final _today = DateTime(2026, 10, 31);
final _tuesday = DateTime(2026, 10, 27);

Future<void> _pump(WidgetTester tester, DiaryDashboardLayout layout) async {
  final settings = FakeCalorieSettingsRepository(
    initialSettings: const CalorieGoalSettings.empty().copyWith(
      goalHistory: [
        CalorieGoalHistoryEntry(
          dailyKcalGoal: 2000,
          calculatorProfile: null,
          effectiveDate: DateTime(2026, 9),
          changedAt: DateTime(2026, 9),
        ),
      ],
    ),
  );
  addTearDown(settings.dispose);
  final plans = FakePlannedEntryRepository(
    plans: [
      buildQuickCalorieEntry(
        id: 'pasta',
        userId: 'user-1',
        name: 'Pasta',
        mealType: MealType.dinner,
        loggedAt: _tuesday.add(const Duration(hours: 19)),
        now: _tuesday,
        kcal: 700,
      ),
    ],
  );
  final user = _MockUser();
  when(() => user.uid).thenReturn('anna');
  final preferences = MemoryAppPreferences(
    initialStrings: {'diary_dashboard_layout_v1:anna': layoutJson(layout)},
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => _now),
        appPreferencesProvider.overrideWithValue(preferences),
        authStateChangesProvider.overrideWithValue(AsyncData(user)),
        calorieSettingsRepositoryProvider.overrideWithValue(settings),
        plannedEntryRepositoryProvider.overrideWithValue(plans),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: diaryEntriesTile.builder(
              DiaryTileArgs(
                day: _today,
                size: DiaryTileSize.wide,
                mode: DiaryTileModes.card,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

DiaryDashboardLayout _layout({required List<String> stackedOnKcal}) =>
    layoutOf([
      DiaryTilePlacement.of(diaryEntriesTileSpec),
      stackOf(DiaryTileIds.kcal, stackedOnKcal),
    ]);

void main() {
  testWidgets('without an overdue tile the food list shows the hint', (
    tester,
  ) async {
    await _pump(tester, _layout(stackedOnKcal: const []));

    expect(find.byKey(DiaryOverduePlansHint.lineKey), findsOneWidget);
  });

  testWidgets('an overdue tile lying on a stack takes the hint off the food '
      'list', (tester) async {
    await _pump(tester, _layout(stackedOnKcal: const [DiaryTileIds.overdue]));

    expect(find.byKey(DiaryOverduePlansHint.lineKey), findsNothing);
  });
}
