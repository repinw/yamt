import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/metric_accent_colors.dart';
import 'package:yamt/features/calories/domain/calorie_week_balance.dart';
import 'package:yamt/features/diary/application/diary_burn_week_balance/diary_daily_budget_details_data.dart';
import 'package:yamt/features/diary/domain/diary_macro_targets.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_balance_card_keys.dart';
import 'package:yamt/features/diary/presentation/widgets/diary_burn_week_card/diary_daily_budget_details_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

/// The selected day of the run: what the run brings into it over the days
/// left.
WeekBalanceDay _runDay({
  required double balanceBefore,
  required int daysLeft,
}) => WeekBalanceDay(
  date: DateTime(2026, 4, 15),
  goalKcal: 2000,
  eatenKcal: 0,
  hasEntries: false,
  isPauseDay: false,
  balanceBeforeKcal: balanceBefore,
  daysLeft: daysLeft,
  carryoverKcal: 0,
);

/// A finished day of the run.
WeekBalanceDay _finishedDay({
  required DateTime date,
  required double goalKcal,
  required double eatenKcal,
  required bool isPauseDay,
}) => WeekBalanceDay(
  date: date,
  goalKcal: goalKcal,
  eatenKcal: eatenKcal,
  hasEntries: true,
  isPauseDay: isPauseDay,
  balanceBeforeKcal: 0,
  daysLeft: 1,
  carryoverKcal: 0,
);

void main() {
  Widget buildTestWidget(
    DiaryDailyBudgetDetailsData data, {
    double? plannedKcal,
    Locale? locale,
  }) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        extensions: [
          MetricAccentColors.fromColorScheme(
            ColorScheme.fromSeed(seedColor: Colors.teal),
          ),
        ],
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) {
            final numberFormat = NumberFormat.decimalPattern(
              locale?.toLanguageTag() ?? 'en',
            );
            return Center(
              child: ElevatedButton(
                onPressed: () => showDiaryDailyBudgetDetailsSheet(
                  context: context,
                  data: data,
                  numberFormat: numberFormat,
                  plannedKcal: plannedKcal,
                ),
                child: const Text('Open Sheet'),
              ),
            );
          },
        ),
      ),
    );
  }

  group('DiaryDailyBudgetDetailsSheet', () {
    testWidgets('counts the open plans when "Nach Plan" is on', (tester) async {
      final data = DiaryDailyBudgetDetailsData(
        selectedDay: DateTime(2026, 4, 15),
        baseGoalKcal: 2000,
        carryoverKcal: 0,
        targetKcal: 2000,
        eatenKcal: 1000,
        dayLeftKcal: 1000,
        isPauseDay: false,
        runDay: _runDay(balanceBefore: 0, daysLeft: 7),
        previousDays: const [],
        carryoverMacroDelta: const DiaryMacroTargets(
          carbs: 0,
          protein: 0,
          fat: 0,
        ),
      );

      await tester.pumpWidget(buildTestWidget(data, plannedKcal: 600));
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(DiaryBalanceCardKeys.dailyBudgetPlannedRow),
        findsOneWidget,
      );
      expect(find.text('Open plans'), findsOneWidget);
      expect(find.text('-600 kcal'), findsOneWidget);
      // The same words and number as the card's "Left after plan".
      final left = find.byKey(DiaryBalanceCardKeys.dailyBudgetLeftRow);
      expect(
        find.descendant(of: left, matching: find.text('Left after plan')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: left, matching: find.text('400 kcal')),
        findsOneWidget,
      );

      // Without "Nach Plan" the sheet stays at what was eaten.
      Navigator.of(
        tester.element(
          find.byKey(DiaryBalanceCardKeys.dailyBudgetDetailsSheet),
        ),
      ).pop();
      await tester.pumpAndSettle();
      await tester.pumpWidget(buildTestWidget(data));
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(DiaryBalanceCardKeys.dailyBudgetPlannedRow),
        findsNothing,
      );
      expect(
        find.descendant(
          of: find.byKey(DiaryBalanceCardKeys.dailyBudgetLeftRow),
          matching: find.text('1,000 kcal'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('renders all calculation rows and previous days breakdown', (
      tester,
    ) async {
      final monday = DateTime(2026, 4, 13);
      final tuesday = DateTime(2026, 4, 14);
      final wednesday = DateTime(2026, 4, 15);

      final data = DiaryDailyBudgetDetailsData(
        selectedDay: wednesday,
        baseGoalKcal: 2000,
        carryoverKcal: 150,
        targetKcal: 2350,
        eatenKcal: 650,
        dayLeftKcal: 1700,
        isPauseDay: false,
        runDay: _runDay(balanceBefore: 300, daysLeft: 2),
        previousDays: [
          _finishedDay(
            date: monday,
            goalKcal: 2000,
            eatenKcal: 1850,
            isPauseDay: false,
          ),
          _finishedDay(
            date: tuesday,
            goalKcal: 2000,
            eatenKcal: 1850,
            isPauseDay: false,
          ),
        ],
        carryoverMacroDelta: const DiaryMacroTargets(
          carbs: 37.5,
          protein: 0,
          fat: 0,
        ),
        carriesOver: true,
      );

      await tester.pumpWidget(buildTestWidget(data));
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(DiaryBalanceCardKeys.dailyBudgetDetailsSheet),
        findsOneWidget,
      );
      // Protein never moves with the carryover, so it is not shown.
      expect(find.text('Macro impact: Carbs +38 g · Fat ±0 g'), findsOneWidget);
      expect(find.text('Daily budget details'), findsOneWidget);
      expect(find.text("Day's calculation"), findsOneWidget);

      // Rows in calculation card
      expect(find.text('Base daily goal'), findsOneWidget);
      expect(find.text('2,000 kcal'), findsOneWidget);
      expect(find.text('Base daily goal (without activity)'), findsNothing);
      expect(find.text('Expected activity'), findsNothing);
      expect(find.text('Extra activity / workouts'), findsNothing);
      expect(find.text('Evened out from previous days'), findsOneWidget);
      expect(find.text('+150 kcal'), findsOneWidget);
      expect(find.text('Effective daily goal'), findsOneWidget);
      expect(find.text('2,350 kcal'), findsOneWidget);
      expect(find.text('Food eaten so far'), findsOneWidget);
      expect(find.text('-650 kcal'), findsOneWidget);
      expect(find.text('Left'), findsOneWidget);
      expect(find.text('1,700 kcal'), findsOneWidget);

      // Carryover origin section
      expect(find.text('How it evens out'), findsOneWidget);
      expect(find.text('Total previous-day balance'), findsOneWidget);
      expect(find.text('+300 kcal'), findsOneWidget);
      expect(
        find.text('+300 kcal spread across 2 remaining days = +150 kcal / day'),
        findsOneWidget,
      );

      // Close button
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(
        find.byKey(DiaryBalanceCardKeys.dailyBudgetDetailsSheet),
        findsNothing,
      );
    });

    testWidgets('renders empty state when there are no previous days', (
      tester,
    ) async {
      final monday = DateTime(2026, 4, 13);

      final data = DiaryDailyBudgetDetailsData(
        selectedDay: monday,
        baseGoalKcal: 2000,
        carryoverKcal: 0,
        targetKcal: 2000,
        eatenKcal: 400,
        dayLeftKcal: 1600,
        isPauseDay: false,
        runDay: _runDay(balanceBefore: 0, daysLeft: 7),
        previousDays: const [],
        carryoverMacroDelta: const DiaryMacroTargets(
          carbs: 0,
          protein: 0,
          fat: 0,
        ),
        carriesOver: true,
      );

      await tester.pumpWidget(buildTestWidget(data));
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(DiaryBalanceCardKeys.dailyBudgetDetailsSheet),
        findsOneWidget,
      );
      expect(
        find.text(
          'This is the first day of your active run. '
          'There is nothing to even out yet.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('K34: without the carryover the sheet has no section about '
        'the previous days', (tester) async {
      DiaryDailyBudgetDetailsData dataWith({required bool carriesOver}) =>
          DiaryDailyBudgetDetailsData(
            selectedDay: DateTime(2026, 4, 15),
            baseGoalKcal: 2000,
            carryoverKcal: 0,
            targetKcal: 2000,
            eatenKcal: 650,
            dayLeftKcal: 1350,
            isPauseDay: false,
            runDay: _runDay(balanceBefore: 300, daysLeft: 5),
            previousDays: [
              _finishedDay(
                date: DateTime(2026, 4, 13),
                goalKcal: 2000,
                eatenKcal: 1700,
                isPauseDay: false,
              ),
            ],
            carryoverMacroDelta: const DiaryMacroTargets(
              carbs: 0,
              protein: 0,
              fat: 0,
            ),
            carriesOver: carriesOver,
          );

      await tester.pumpWidget(
        buildTestWidget(
          dataWith(carriesOver: false),
          locale: const Locale('de'),
        ),
      );
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(DiaryBalanceCardKeys.dailyBudgetDetailsSheet),
        findsOneWidget,
      );
      expect(find.text('Ausgleich aus den Vortagen'), findsNothing);

      Navigator.of(
        tester.element(
          find.byKey(DiaryBalanceCardKeys.dailyBudgetDetailsSheet),
        ),
      ).pop();
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        buildTestWidget(
          dataWith(carriesOver: true),
          locale: const Locale('de'),
        ),
      );
      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Ausgleich aus den Vortagen'), findsOneWidget);
    });

    testWidgets(
      'renders calorie cycling breakdown when cycling adjustment is present',
      (tester) async {
        final monday = DateTime(2026, 4, 13);

        final data = DiaryDailyBudgetDetailsData(
          selectedDay: monday,
          unadjustedBaseGoalKcal: 2553,
          cyclingAdjustmentKcal: -150,
          baseGoalKcal: 2403,
          carryoverKcal: -126,
          targetKcal: 2277,
          eatenKcal: 1155,
          dayLeftKcal: 1122,
          isPauseDay: false,
          runDay: _runDay(balanceBefore: -126, daysLeft: 6),
          previousDays: const [],
          carryoverMacroDelta: const DiaryMacroTargets(
            carbs: 0,
            protein: 0,
            fat: 0,
          ),
        );

        await tester.pumpWidget(buildTestWidget(data));
        await tester.tap(find.text('Open Sheet'));
        await tester.pumpAndSettle();

        expect(find.text('Base goal (weekly average)'), findsOneWidget);
        expect(find.text('2,553 kcal'), findsOneWidget);
        expect(find.text('Normal day adjustment'), findsOneWidget);
        expect(find.text('-150 kcal'), findsOneWidget);
        expect(find.text('Base daily goal'), findsOneWidget);
        expect(find.text('2,403 kcal'), findsOneWidget);
        expect(find.text('Evened out from previous days'), findsOneWidget);
        expect(find.text('-126 kcal'), findsOneWidget);
        expect(find.text('Effective daily goal'), findsOneWidget);
        expect(find.text('2,277 kcal'), findsOneWidget);
      },
    );
  });
}
