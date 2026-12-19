import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/preferences/app_preferences.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/core/theme/app_theme.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_demo_data.dart';
import 'package:yamt/features/calories/application/calorie_weekly_checkin_plan_provider.dart';
import 'package:yamt/features/calories/data/calorie_settings_repository.dart';
import 'package:yamt/features/calories/domain/calorie_goal_settings.dart';
import 'package:yamt/features/calories/domain/diary_day_status.dart';
import 'package:yamt/features/calories/domain/macro_goal_settings.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_balance_metrics.dart';
import 'package:yamt/features/diary/presentation/models/diary_budget_card_data.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_budget_card/diary_budget_card.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_weekly_checkin_sheet/diary_weekly_checkin_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

import '../../../helpers/app_font_test_utils.dart';
import '../../../helpers/fake_accelerometer.dart';
import '../../../helpers/memory_app_preferences.dart';
import '../../../helpers/plain_words_layout.dart';
import '../../calories/support/fake_calories_repositories.dart';

final _day = DateTime(2026, 4, 27);

const _metrics = DiaryDailyBalanceMetrics(
  bufferAdjustmentKcal: 0,
  realEatenKcal: 1000,
  eatenKcal: 1000,
  realDayLeftKcal: 1000,
  dayLeftKcal: 1000,
  targetKcal: 2000,
);

/// Grams left: protein 128 g, carbs 165 g, fat 111 g.
final _data = DiaryBudgetCardData(
  day: _day,
  status: DiaryDayStatus.today,
  metrics: _metrics,
  isPauseDay: false,
  macros: const [
    (kind: DiaryBudgetMacroKind.protein, eaten: 22, planned: 0, target: 150),
    (kind: DiaryBudgetMacroKind.carbs, eaten: 135, planned: 0, target: 300),
    (kind: DiaryBudgetMacroKind.fat, eaten: 9, planned: 0, target: 120),
  ],
);

/// Pumps the card on a phone [phoneWidth] dp wide; the page gives the card
/// 16 dp of air on each side.
Future<void> _pump(
  WidgetTester tester, {
  required double phoneWidth,
  required double scale,
}) async {
  FakeAccelerometer();
  usePhone360(tester, scale);
  tester.view.physicalSize = Size(phoneWidth * 3, 800 * 3);
  final settings = FakeCalorieSettingsRepository(
    initialSettings: CalorieGoalSettings.single(
      dailyKcalGoal: 2000,
      calculatorProfile: null,
      effectiveDate: DateTime(2026),
    ),
  );
  addTearDown(settings.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appPreferencesProvider.overrideWithValue(MemoryAppPreferences()),
        clockProvider.overrideWithValue(
          () => _day.add(const Duration(hours: 12)),
        ),
        calorieSettingsRepositoryProvider.overrideWithValue(settings),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DiaryBudgetCard(
              data: _data,
              showDetails: false,
              showEaten: false,
              today: _day,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(loadAppFonts);

  for (final width in [360.0, 411.0]) {
    for (final scale in plainWordsTextScales) {
      testWidgets('K57: "Kohlenh." is whole beside "165 g" at '
          '${width.round()} dp and text size $scale', (tester) async {
        await _pump(tester, phoneWidth: width, scale: scale);

        final label = find.text('Kohlenh.');
        expect(label, findsOneWidget);
        final paragraph = tester.renderObject<RenderParagraph>(label);
        expect(paragraph.didExceedMaxLines, isFalse, reason: 'cut off by "…"');
        // The word is drawn without a cut: its painted line is as wide as
        // the word set free.
        final free = TextPainter(
          text: paragraph.text,
          textDirection: TextDirection.ltr,
          textScaler: paragraph.textScaler,
        )..layout();
        expect(
          paragraph.size.width,
          greaterThanOrEqualTo(free.width - 0.5),
          reason: 'the label box is narrower than the word',
        );
        expect(paragraph.size.height, lessThan(free.height * 1.5));
        expect(find.text('165 g'), findsOneWidget);
        expect(find.text('Eiweiß'), findsOneWidget);
        expect(find.text('Fett'), findsOneWidget);
        final labelRect = tester.getRect(label);
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        expect(labelRect.right, lessThanOrEqualTo(screen.width));
        expect(tester.takeException(), isNull, reason: 'no overflow');
      });
    }
  }

  testWidgets('K58: the 7-day review step is titled "Abschnitt geschafft"', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        calorieWeeklyCheckInPlanProvider.overrideWith(
          (ref) async => calorieWeeklyCheckInDemoPlan(
            today: DateTime(2026, 4, 20),
            macroSettings: const MacroGoalSettings(),
            profile: null,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showDiaryWeeklyCheckInSheet(
                  context,
                  checkInData: calorieWeeklyCheckInDemoData(
                    today: DateTime(2026, 4, 20),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Abschnitt geschafft'), findsOneWidget);
  });
}
