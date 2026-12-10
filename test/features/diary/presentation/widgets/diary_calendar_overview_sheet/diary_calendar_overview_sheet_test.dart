import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/l10n/app_localizations_delegates.dart';
import 'package:yamt/core/theme/food_label_colors.dart';
import 'package:yamt/features/calories/application/diary_plan_days_provider.dart';
import 'package:yamt/features/calories/presentation/widgets/diary_calendar_day_cell.dart';
import 'package:yamt/features/diary/domain/diary_calendar_bounds.dart';
import 'package:yamt/features/diary/presentation/widgets/'
    'diary_calendar_overview_sheet/diary_calendar_overview_sheet.dart';
import 'package:yamt/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('de');
  });

  final today = DateTime(2026, 4, 27);
  final bounds = DiaryCalendarBounds.resolve(
    today: today,
    planStartDay: DateTime(2026, 3, 10),
  );

  Future<({Future<DateTime?> selection})> openSheet(
    WidgetTester tester, {
    DateTime? selectedDay,
    Set<DateTime> planDays = const {},
  }) async {
    late Future<DateTime?> result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          diaryPlanDaysProvider(
            bounds.earliestDay,
            bounds.latestDay,
          ).overrideWith((ref) async => planDays),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () {
                  result = showDiaryCalendarOverviewSheet(
                    context: context,
                    selectedDay: selectedDay ?? today,
                    today: today,
                    bounds: bounds,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return (selection: result);
  }

  testWidgets('opens on the selected month and returns a tapped day', (
    tester,
  ) async {
    final result = (await openSheet(tester)).selection;

    expect(find.text('April 2026'), findsOneWidget);

    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();

    expect(await result, DateTime(2026, 4, 15));
  });

  testWidgets('month arrows move within the plan range', (tester) async {
    await openSheet(tester);

    await tester.tap(find.byKey(DiaryCalendarOverviewKeys.previousMonth));
    await tester.pumpAndSettle();
    expect(find.text('März 2026'), findsOneWidget);

    final previousButton = tester.widget<IconButton>(
      find.byKey(DiaryCalendarOverviewKeys.previousMonth),
    );
    expect(previousButton.onPressed, isNull);

    await tester.tap(find.byKey(DiaryCalendarOverviewKeys.nextMonth));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DiaryCalendarOverviewKeys.nextMonth));
    await tester.pumpAndSettle();
    expect(find.text('Mai 2026'), findsOneWidget);

    final nextButton = tester.widget<IconButton>(
      find.byKey(DiaryCalendarOverviewKeys.nextMonth),
    );
    expect(nextButton.onPressed, isNull);
  });

  testWidgets('days outside the range are not selectable', (tester) async {
    final result = (await openSheet(tester)).selection;

    await tester.tap(find.byKey(DiaryCalendarOverviewKeys.previousMonth));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();

    expect(find.text('März 2026'), findsOneWidget);

    await tester.drag(
      find.byKey(DiaryCalendarOverviewKeys.pageView),
      const Offset(-400, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('April 2026'), findsOneWidget);

    await tester.tap(find.byKey(DiaryCalendarOverviewKeys.today));
    await tester.pumpAndSettle();
    expect(await result, today);
  });

  testWidgets('dots mark open plans in the plan color, overdue in error', (
    tester,
  ) async {
    final overdue = DateTime(2026, 4, 20);
    final upcoming = DateTime(2026, 4, 29);
    await openSheet(tester, planDays: {overdue, upcoming});

    Color? dotColor(DateTime day) {
      final dot = find.descendant(
        of: find.byKey(DiaryCalendarDayCell.dotKey(day)),
        matching: find.byType(DecoratedBox),
      );
      if (dot.evaluate().isEmpty) {
        return null;
      }
      return (tester.widget<DecoratedBox>(dot).decoration as BoxDecoration)
          .color;
    }

    final context = tester.element(find.text('15'));
    expect(dotColor(overdue), Theme.of(context).colorScheme.error);
    expect(dotColor(upcoming), FoodLabelColors.of(context).plan);
    expect(dotColor(DateTime(2026, 4, 15)), isNull);
  });
}
